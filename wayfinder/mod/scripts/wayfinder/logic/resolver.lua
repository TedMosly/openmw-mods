-- Objective resolver (pure Lua 5.1).
-- (group, engine stages, inventory checker, live-position lookup) -> ordered list of resolved objectives.
local Text = require('scripts.wayfinder.logic.text')
local I18n = require('scripts.wayfinder.logic.i18n')

local Factions = require('scripts.wayfinder.logic.factions')

local Resolver = {}
Resolver.__index = Resolver

local MAX_CANDIDATES = 48
-- an exterior actor this close to the player is in a loaded cell (cells are 8192 units, the active grid is 3x3)
local LOADED_RADIUS = 6000

function Resolver.new(data)
  return setmetatable({ data = data, goneFrom = {} }, Resolver)
end

--- Pick the stage entry for an engine stage: exact, else the highest defined stage below it.
local function pickStage(q, stage)
  if not q or not q.stages then
    return nil
  end
  local s = q.stages[stage]
  if s then
    return s, stage
  end
  local best
  for k in pairs(q.stages) do
    if type(k) == 'number' and k <= stage and (not best or k > best) then
      best = k
    end
  end
  if best then
    return q.stages[best], best
  end
  return nil
end
Resolver.pickStage = pickStage

local compare = require('scripts.wayfinder.logic.journalgate')

function Resolver:displayName(id)
  return (self.data and self.data:name(id)) or Text.humanize(id)
end

local function addSearchLocations(self, ctx, tid, c, scanned, out)
  -- where the actor is now: asked to the global search (player.lua sends the request, ctx.found answers)
  local f = ctx.found and ctx.found(tid)
  -- the answer points at the place the player is in, yet the live scan doesn't see the actor: the answer is out
  -- of date. In an exterior only the cells around the player are loaded, so that holds only when it is close.
  local inThere = scanned and f and f.space == ctx.space
  if inThere and type(f.space) == 'string' and f.space:sub(1, 1) == '@' then
    local fr = ctx.from
    inThere = fr and f.x and ((f.x - fr.x) ^ 2 + (f.y - fr.y) ^ 2) < LOADED_RADIUS * LOADED_RADIUS or false
  end
  if f and f.space and not f.disabled and not f.dead and not inThere then
    out[#out + 1] = { space = f.space, x = f.x, y = f.y, z = f.z, id = tid, found = true }
  else
    if f and f.dead then
      c.foundState = 'dead'
    elseif f and f.disabled then
      c.foundState = 'away'
    end
    if not f or inThere then
      self.wantSearch = self.wantSearch or {}
      self.wantSearch[tid] = true
    end
    for _, sp in ipairs(self.altPlaces and self.altPlaces[tid] or {}) do
      if sp ~= c.space then
        out[#out + 1] = { space = sp, space_only = true, id = tid, alt = true }
      end
    end
  end
end

-- an exterior spot this close is in the loaded cells, so an actor that should stand there would have been seen
local HOLDER_SEEN = 2000

-- whether the place where a holder should stand was covered by the last scan of loaded actors
local function holderSpotSeen(ctx, c)
  local from = ctx.from
  if not from or ctx.liveSpace ~= ctx.space or from.space ~= c.space then
    return false
  end
  if type(c.space) == 'string' and c.space:sub(1, 1) ~= '@' then
    return true
  end
  if not (c.x and from.x) then
    return false
  end
  local dx, dy = c.x - from.x, c.y - from.y
  return dx * dx + dy * dy <= HOLDER_SEEN * HOLDER_SEEN
end

-- an item carried by an actor: their live position(s) replace the data spot (returns true then); when that spot is
-- loaded and they are not there (a disabled copy of the NPC, like Bereditte Jastal's outdoor one), the spot is
-- stale (second result) so the item's other places come first
local function holderCandidates(ctx, c, tid, out)
  local hl = ctx.live(c.holder)
  if hl and #hl > 0 then
    for _, p in ipairs(hl) do
      out[#out + 1] = {
        space = p.space or ctx.space,
        x = p.x,
        y = p.y,
        z = p.z,
        id = tid,
        holder = c.holder,
        ref = p.ref,
        live = true,
      }
    end
    return true, false
  end
  return false, (ctx.scannedActor and ctx.scannedActor(c.holder) and holderSpotSeen(ctx, c)) or false
end

local function limitCandidates(ctx, out, stale)
  -- Apply the same preference before capping both direct and derived targets.
  if stale then
    local fresh = {}
    for _, target in ipairs(out) do
      if not target.stale then
        fresh[#fresh + 1] = target
      end
    end
    if #fresh > 0 then
      out = fresh
    end
  end
  if #out > MAX_CANDIDATES then
    local from = ctx.from
    if from then
      local function d2(c)
        if c.space ~= from.space or not c.x then
          return 1e18
        end
        local dx, dy = c.x - from.x, c.y - from.y
        return dx * dx + dy * dy
      end
      table.sort(out, function(a, b)
        return d2(a) < d2(b)
      end)
    end
    for i = #out, MAX_CANDIDATES + 1, -1 do
      out[i] = nil
    end
  end
  return out, stale
end

-- A single actor seen in the current scan supersedes a placement in a
-- different cell. Do not collapse shared records, loose items or containers.
local function seenUniqueActor(ctx, data, id, locs, live)
  if not (ctx.live and ctx.liveSpace == ctx.space and ctx.scannedActor and id) then
    return false
  end
  live = live or ctx.live(id)
  if
    not (
      live
      and #live == 1
      and not live[1].corpse
      and (live[1].space or ctx.space) == ctx.space
      and ctx.scannedActor(id)
    )
  then
    return false
  end
  locs = locs or (data and data:locations(id))
  return locs and #locs == 1 and not locs[1][5] and not locs[1].space_only
end

local function appendLiveTargets(out, live, ctx, tid)
  if live and #live > 0 then
    for _, p in ipairs(live) do
      out[#out + 1] = {
        space = p.space or ctx.space,
        x = p.x,
        y = p.y,
        z = p.z,
        id = tid,
        ref = p.ref,
        live = true,
        corpse = p.corpse,
      }
    end
  end
end

--- Build candidate world targets for a list of base record ids.
function Resolver:candidates(ids, ctx, placement)
  local out, stale = {}, false
  local data = self.data
  for _, tid in ipairs(ids) do
    local locs = placement and { placement } or (data and data:locations(tid))
    local live = ctx.live and ctx.live(tid) or nil
    local scanned = ctx.live and ctx.liveSpace == ctx.space and ctx.scannedActor and ctx.scannedActor(tid)
    appendLiveTargets(out, live, ctx, tid)
    local relocated = not placement and scanned and live and seenUniqueActor(ctx, data, tid, locs, live)
    for _, l in ipairs(locs or {}) do
      local c = { space = l[1], x = l[2], y = l[3], z = l[4], id = tid, holder = l[5] or nil }
      if l.space_only then
        c.space_only = true
      end
      local skip = false
      if live and #live > 0 and c.space == ctx.space then
        local key = tid .. '|' .. tostring(c.space)
        if self.goneFrom[key] then
          self.goneFrom[key] = nil
          if ctx.returned then
            ctx.returned(tid)
          end
        end
        skip = true -- replaced by the live position(s)
      elseif relocated then
        skip = true
      elseif c.holder and ctx.live and (c.space == ctx.space or seenUniqueActor(ctx, data, c.holder)) then
        local liveHolder, absent = holderCandidates(ctx, c, tid, out)
        skip = liveHolder
        if absent then
          c.stale, stale = true, true
        end
      end
      if not skip then
        local gk = tid .. '|' .. tostring(c.space)
        if
          scanned
          and not c.holder
          and c.space == ctx.space
          and type(c.space) == 'string'
          and c.space:sub(1, 1) ~= '@'
        then
          self.goneFrom[gk] = true
        end
        if live and #live > 0 and self.goneFrom[gk] then
          skip = true -- seen elsewhere, never route back to an empty room
        elseif ctx.live and self.goneFrom[gk] then
          c.stale, stale = true, true
          addSearchLocations(self, ctx, tid, c, scanned, out)
        end
        if not skip then
          out[#out + 1] = c
        end
      end
    end
  end
  return limitCandidates(ctx, out, stale)
end

local function idList(req)
  if req.ids and #req.ids > 0 then
    return req.ids
  end
  return { req.id }
end

--- "any of: A, B, C ..." display text for alternative item ids.
function Resolver:altNames(ids, maxShown)
  maxShown = maxShown or 3
  local names = {}
  for i, id in ipairs(ids) do
    if i > maxShown then
      names[#names + 1] = '...'
      break
    end
    names[#names + 1] = self:displayName(id)
  end
  return table.concat(names, ', ')
end

local function contains(list, v)
  for _, x in ipairs(list or {}) do
    if x == v then
      return true
    end
  end
  return false
end

-- At exactly BM_CursedCaptain 30 the two journals overlap. Never suggest
-- collecting the reward while Geilir's curse is still in effect.
-- INFO 11203143882288523240, 1690423295912415616, 20888149043190219153,
-- 22813145269358705 and the separate failure greeting 3216815506253812603.
function Resolver.captainStage(seer, reported, deaths)
  local geilir = 'geilir the mumbling'
  local o = { action = 'talk', targets = { geilir }, stepKey = 'curse' }
  if reported > 0 then
    o.action, o.targets, o.hintKey = 'note', {}, 'wf_curse_over'
  elseif deaths > 0 then
    o.targets, o.hintKey = { 'thormoor gray-wave' }, 'wf_curse_report'
  elseif seer < 30 then
    o.hintKey = 'wf_curse_help'
  elseif seer < 40 then
    o.action, o.hintKey, o.stepKey = 'bring', 'wf_curse_skull', 'oddfrid'
    o.requires = { { type = 'item', id = 'misc_skull_oddfrid', count = 1 } }
  else
    o.hintKey = 'wf_curse_lift'
  end
  return { objectives = { o } }
end

local function stageFor(self, group, ctx, id, customId, customSteps, startFound)
  local stage, _started, finished
  if ctx.stageOf and not group.unstarted then
    stage, _started, finished = ctx.stageOf(id)
  end
  stage = stage or 0
  local q = self.data and self.data:quest(id)
  local st, usedStage
  if customId then
    st, usedStage = { objectives = customSteps }, stage
  elseif group.unstarted then
    -- a quest nobody started: its `start` objectives (the first id that has any), not a stage
    local s = (not startFound) and q and q.start or nil
    if s and s.objectives and #s.objectives > 0 then
      st, usedStage, startFound = s, 'start', true
    end
  else
    st, usedStage = pickStage(q, stage)
    if id == 'bm_cursedcaptain' and stage == 30 and ctx.stageOf and st and not group.mainland then
      st = Resolver.captainStage(
        ctx.stageOf('bm_sadseer') or 0,
        ctx.stageOf('bm_cursedcaptain_a') or 0,
        ctx.dead and ctx.dead('geilir the mumbling') or 0
      )
    end
    -- The hostile reply is stored under 5, but the engine index stays at 10.
    -- Keep the main delivery separate from the unresolved optional bargain.
    if id == 'tr_m1_fw_mg07a' and stage == 10 and ctx.absolonHostile and q and q.stages and q.stages[5] then
      st, usedStage = q.stages[5], 5
    end
    -- The Passwall script moves the player without setting the journal to 20.
    -- Resolve the cavern objective while keeping the actual engine index.
    if
      id == 'tr_m7_ns_mg_arch03'
      and stage == 10
      and q
      and q.stages
      and q.stages[20]
      and (
        ctx.space == 'the space gone missing, outer caverns'
        or ctx.space == 'the space gone missing, inner caverns'
      )
    then
      st, usedStage = q.stages[20], 20
    end
  end
  -- a finished id keeps its objectives unless the whole group is finished (vote-style groups span several ids)
  local skip = group.finished and (finished or (st and st.finished))
  return stage, st, usedStage, startFound, skip
end

function Resolver.excluded(obj, objs, dead)
  local parent = obj.prereq_of and objs[obj.prereq_of]
  local report = obj.reportDeath or (parent and parent.reportDeath)
  return obj.inactive or (parent and parent.inactive) or (report and (not dead or (dead(report) or 0) < 1))
end

local function checkConditions(group, ctx, step, obj, items, seenItem)
  local id, stage, objs = step.id, step.stage, step.objs
  local relam, relamDoor, locked = step.relam, step.relamDoor, step.locked
  -- A failed outcome is a possible script transition, never a fallback route.
  -- Keep its original array index for manual progress and prerequisite keys.
  local blocked = (group.mainland and obj.failure) or Resolver.excluded(obj, objs, ctx.dead) or false
  -- Either death can happen first. Only the second updates the journal.
  local keepTarget = id == 'tr_m3_tt_ruinouskeep'
    and stage == 60
    and obj.action == 'kill'
    and obj.targets
    and obj.targets[1]
  if keepTarget and ctx.dead and (ctx.dead(keepTarget) or 0) > 0 then
    blocked = true
  end
  if relam then
    local doorStep = obj.targets and obj.targets[1] == relamDoor
    if doorStep ~= (locked == true) then
      blocked = true
    end
  end
  local item = obj.if_item or obj.unless_item
  if item then
    if not seenItem[item] then
      seenItem[item] = true
      items[#items + 1] = item
    end
    local held = ctx.count and (ctx.count(item) or 0) > 0
    if (obj.if_item and not held) or (obj.unless_item and held) then
      blocked = true
    end
    if obj.delivered_to and ctx.delivered and ctx.delivered(obj.delivered_to, item) then
      blocked = true
    end
  end
  if group.mainland and obj.prereq_of and objs[obj.prereq_of] and objs[obj.prereq_of].failure then
    blocked = true
  end
  return blocked, keepTarget
end

local function checkItems(ctx, req, items, seenItem, done, missing)
  local ids = idList(req)
  for _, iid in ipairs(ids) do
    if not seenItem[iid] then
      seenItem[iid] = true
      items[#items + 1] = iid
    end
  end
  local need, have = req.count or 1, nil
  if ctx.count then
    have = 0
    for _, iid in ipairs(ids) do
      have = math.max(have, ctx.count(iid) or 0)
    end
  end
  if have ~= nil and have < need and not done then
    missing[#missing + 1] = { kind = 'item', req = req, ids = ids, have = have, need = need }
  end
end

-- Source index stays fixed when other requirements are satisfied or hidden.
local function requirementKey(key, index)
  return key .. ':req:' .. tostring(index)
end

local function checkGold(ctx, req, items, seenItem, done, missing)
  if not seenItem.gold_001 then
    seenItem.gold_001 = true
    items[#items + 1] = 'gold_001'
  end
  local need = req.count or 1
  local have = ctx.gold and ctx.gold() or nil
  if have ~= nil and have < need and not done then
    missing[#missing + 1] = { kind = 'gold', req = req, have = have, need = need }
  end
end

local function checkRequirements(ctx, id, reqs, items, seenItem, legacyDone, key)
  local blocked = false
  local missing = {}
  local lockReq, journalOther = nil, false
  local overrides
  for index, req in ipairs(reqs) do
    local before = #missing
    local mk = requirementKey(key, index)
    local done = legacyDone or (ctx.manual and ctx.manual(mk))
    if done and not legacyDone and req.type ~= 'journal' then
      overrides = overrides or {}
      overrides[#overrides + 1] = { key = mk, req = req }
    end
    if req.type == 'item' then
      checkItems(ctx, req, items, seenItem, done, missing)
    elseif req.type == 'dead' then
      local need = req.count or 1
      local have = req.confirmed and need or (ctx.dead and ctx.dead(req.id) or 0)
      if have < need and not done then
        missing[#missing + 1] = { kind = 'dead', req = req, have = have, need = need }
      end
    elseif req.type == 'gold' then
      checkGold(ctx, req, items, seenItem, done, missing)
    elseif req.type == 'journal' and ctx.stageOf then
      local cur = ctx.stageOf(req.id)
      if not compare(req.op or '>=', cur or 0, req.value or 0) then
        blocked = true
        local op, val = req.op or '>=', req.value or 0
        local needsProgress = op == '>=' or op == '>' or ((op == '==' or op == '=') and (cur or 0) < val)
        if req.id ~= id and needsProgress and not lockReq then
          lockReq = req
        else
          journalOther = true
        end
      end
    end
    if #missing > before then
      missing[#missing].markKey = mk
    end
  end
  return blocked, missing, lockReq, journalOther, overrides
end

local function hidePrerequisite(ctx, id, usedStage, objs, obj, blocked)
  -- explicit prerequisite objective: hide once the matching requirement of its parent is met
  local hide = false
  if obj.prereq_of and objs[obj.prereq_of] and not blocked then
    local parent = objs[obj.prereq_of]
    local matched, unmet = false, false
    local pkey = id .. ':' .. tostring(usedStage) .. ':' .. (parent.stepKey or obj.prereq_of)
    for index, req in ipairs(parent.requires or {}) do
      local rids = (req.type == 'item') and idList(req) or { req.id }
      local hit = false
      for _, t in ipairs(obj.targets or {}) do
        if contains(rids, t) then
          hit = true
        end
      end
      if hit and (req.type == 'dead' or req.type == 'item') then
        matched = true
        local need = req.count or 1
        local have
        if req.type == 'dead' then
          have = ctx.dead and ctx.dead(req.id) or 0
        else
          have = 0
          for _, iid in ipairs(rids) do
            have = math.max(have, ctx.count and ctx.count(iid) or 0)
          end
        end
        if have < need and not (ctx.manual and ctx.manual(requirementKey(pkey, index))) then
          unmet = true
        end
      end
    end
    if matched and (not unmet or (ctx.manual and ctx.manual(pkey))) then
      hide = true
    end
  end
  return hide
end

-- An escort leads to the destination while the companion keeps up with the player; when they are not seen close by
-- (left behind, or still waiting at the start) the step points back at them.
local ESCORT_NEAR = 2048
local function escortDestination(self, obj)
  if obj.space and obj.pos then
    return { space = obj.space, x = obj.pos[1], y = obj.pos[2], z = obj.pos[3], id = obj.space }
  end
  local to = obj.escortTo
  if type(to) == 'table' and to.cell then
    -- a cell to enter: lead there, like a place to look for someone
    return { space = to.cell, space_only = true, id = to.cell }
  end
  local l = type(to) == 'string' and self.data and (self.data:locations(to) or {})[1]
  if l then
    return { space = l[1], x = l[2], y = l[3], z = l[4], id = to }
  end
end

local function escortTargets(self, ctx, obj, targets)
  local dest = escortDestination(self, obj)
  if not dest then
    return targets
  end
  local from = ctx.from
  for _, t in ipairs(targets) do
    local near = t.live
      and from
      and t.space == from.space
      and from.x
      and t.x
      and (t.x - from.x) ^ 2 + (t.y - from.y) ^ 2 <= ESCORT_NEAR ^ 2
    if near then
      return { dest }
    end
  end
  return targets
end

-- Only dialogue and hand-ins with one recipient have this placement contract.
-- An escort's position is its destination, never the companion's location.
function Resolver.stageLocation(data, id, n, obj)
  if (obj.action ~= 'talk' and obj.action ~= 'bring') or #(obj.targets or {}) ~= 1 then
    return
  end
  if obj.space and obj.pos and obj.pos[1] and obj.pos[2] then
    return { obj.space, obj.pos[1], obj.pos[2], obj.pos[3] }
  end
  if id == 'ms_crimsonplague' and n == 80 and obj.targets[1] == 'shunari eye-fly' then
    local places = data and data.load and data:load('actor_places')
    local cell = places and places[obj.targets[1]] and places[obj.targets[1]][1]
    if cell then
      return { [1] = cell, space_only = true }
    end
  end
end

local function targetsFor(self, ctx, group, obj, entry, tr)
  local id = entry.quest
  local targets, anyStale
  -- The rumor is restricted to this cell, not to the first actor in its list.
  -- A former resident found elsewhere cannot supply this Thirsk-specific INFO.
  if group.unstarted and id == 'bm_wolfgiver' and obj.src == 'info:2337936691289623607' then
    local start = self.data:starts()[group.id]
    local room = start and start.space
    if room then
      if ctx.space ~= room then
        return { { id = room, space = room, space_only = true } }, false
      end
      local present = {}
      for _, npc in ipairs(obj.targets or {}) do
        for _, p in ipairs((ctx.live and ctx.live(npc)) or {}) do
          if not p.corpse and (not p.space or p.space == room) then
            present[#present + 1] = { id = npc, space = room, x = p.x, y = p.y, z = p.z, live = true }
          end
        end
      end
      return present, false
    end
  end
  if obj.livingOnly then
    local ids = {}
    for _, tid in ipairs(obj.targets) do
      if not ctx.dead or (ctx.dead(tid) or 0) < 1 then
        ids[#ids + 1] = tid
      end
    end
    return self:candidates(ids, ctx)
  end
  if obj.action == 'goto' and obj.space then
    local p = obj.pos
    if p then
      targets = { { space = obj.space, x = p[1], y = p[2], z = p[3], id = obj.space } }
    else
      targets = { { space = obj.space, space_only = true, id = obj.space } }
    end
  else
    local placement = not group.mainland and Resolver.stageLocation(self.data, id, entry.stageUsed, obj)
    targets, anyStale = self:candidates(obj.targets or {}, ctx, placement)
    if placement then
      -- A live sighting or a verified relocation outranks an authored position.
      for _, t in ipairs(targets) do
        if (t.live and not t.corpse) or t.found then
          targets, anyStale = { t }, not t.live
          break
        end
      end
      if anyStale and not (targets[1] and targets[1].found) then
        -- Do not point to the entrance of the very room we have just searched.
        targets = {}
      end
    end
    -- A known stage-specific move supersedes the original placement.
    -- Prefer the actor's live position once it is visible.
    -- Once the appointment expires, the original Great Hall placement
    -- is valid again. Never change the cached objective itself.
    local inHall = id == 'tr_m1_fw_outoforder'
      and ctx.atBeacon == false
      and obj.targets
      and obj.targets[1] == 'tr_m1_senillos_tulnus'
    if inHall then
      entry.hint = tr('tr_beacon_hall')
    elseif obj.action == 'escort' and ((obj.space and obj.pos) or obj.escortTo) and not group.mainland then
      targets = escortTargets(self, ctx, obj, targets)
    elseif group.mainland and obj.space and obj.pos and #(obj.targets or {}) == 1 then
      anyStale = false -- the stage override supersedes the original placement
      local observed = {}
      for _, t in ipairs(targets) do
        -- The Hlan Oek couple moves when the next stop loads. A live
        -- actor at the previous stop must not pull the route backwards.
        local atStop = id ~= 'tr_m7_ho_guide'
          or (t.space == obj.space and (t.x - obj.pos[1]) ^ 2 + (t.y - obj.pos[2]) ^ 2 <= 1024 ^ 2)
        if t.live and atStop then
          observed[#observed + 1] = t
        end
      end
      targets = #observed > 0 and observed
        or {
          { space = obj.space, x = obj.pos[1], y = obj.pos[2], z = obj.pos[3], id = obj.targets[1] },
        }
    end
  end
  return targets, anyStale
end

local function describeStaleTarget(self, obj, entry, targets, tr)
  -- keep looking for the actor itself: the replacement place may be only a cell, not a person
  entry.liveIds = obj.targets
  local foundAt, fstate
  for _, t in ipairs(targets) do
    if t.found then
      foundAt = t.space
      break
    end
  end
  if not foundAt then
    for _, t in ipairs(targets) do
      if t.foundState then
        fstate = t.foundState
        break
      end
    end
  end
  local note
  if fstate == 'dead' then
    note = tr('hint_actor_dead')
  elseif fstate == 'away' then
    note = tr('hint_actor_away')
  elseif foundAt then
    local w = self.data and self.data.world and self.data:world()
    local sp = w and w.spaces and w.spaces[foundAt]
    local place = foundAt == '@ext' and tr('place_outdoors') or (sp and sp.name) or foundAt
    note = tr('hint_actor_found', { place = place })
  else
    note = tr('hint_actor_moved')
  end
  entry.hint = ((entry.hint or ''):gsub('%.$', '')) .. ' ' .. note .. '.'
end

local function addProgress(self, ctx, objs, obj, entry, tr)
  local id, usedStage = entry.quest, entry.stageUsed
  if obj.prereq_of and #(obj.targets or {}) > 0 and (obj.action == 'kill' or obj.action == 'get') then
    -- explicit prerequisite: attach n/N progress from the parent's requirement
    local parent = objs[obj.prereq_of]
    for index, req in ipairs(parent and parent.requires or {}) do
      local rids = (req.type == 'item') and idList(req) or { req.id }
      if (req.type == 'dead' or req.type == 'item') and contains(rids, obj.targets[1]) then
        local need = req.count or 1
        local have = 0
        if req.type == 'dead' then
          have = ctx.dead and ctx.dead(req.id) or 0
        else
          for _, iid in ipairs(rids) do
            have = math.max(have, ctx.count and ctx.count(iid) or 0)
          end
        end
        entry.progress = { have = have, need = need }
        entry.sub = req.type
        entry.deadId = (req.type == 'dead') and req.id or nil
        entry.parentKey = id .. ':' .. tostring(usedStage) .. ':' .. (parent.stepKey or obj.prereq_of)
        entry.markKey = requirementKey(entry.parentKey, index)
        -- progress comes from the structured requirement, never from parsing the (localised) hint text
        if need > 1 then
          local nm = self:displayName(obj.targets[1])
          if req.type == 'dead' then
            entry.hint = tr('hint_kill_progress', { name = nm, have = have, need = need })
          else
            entry.hint = tr('hint_get_progress', { item = nm, have = have, need = need })
          end
        end
      end
    end
  end
end

local function coveredByPrerequisite(m, objs, i)
  local covered = false
  if m.kind == 'dead' or m.kind == 'item' then
    for _, o2 in ipairs(objs) do
      if o2.prereq_of == i and (o2.action == 'kill' or o2.action == 'get') then
        local ids2 = (m.kind == 'item') and m.ids or { m.req.id }
        for _, t in ipairs(o2.targets or {}) do
          if contains(ids2, t) then
            covered = true
          end
        end
      end
    end
  end
  return covered
end

local function appendObjectives(self, ctx, objs, obj, entry, missing, stageList, tr)
  local id, stage, usedStage = entry.quest, entry.stage, entry.stageUsed
  local i, key = entry.idx, entry.key
  local first = (obj.targets or {})[1]
  entry.targetName = first and self:displayName(first) or nil
  if id == 'bm_wolfgiver' and obj.src == 'info:2337936691289623607' then
    entry.targetName = nil
  end
  local waits = false
  for _, m in ipairs(missing) do
    local covered = coveredByPrerequisite(m, objs, i)
    if m.kind ~= 'gold' then
      waits = true
    end
    if not covered then
      local d = {
        quest = id,
        stage = stage,
        stageUsed = usedStage,
        rank = entry.rank,
        derived = true,
        idx = i,
        parentKey = key,
        markKey = m.markKey,
        requires = {},
        any = false,
        confidence = entry.confidence,
        progress = { have = m.have, need = m.need },
      }
      if m.kind == 'item' then
        local many = #m.ids > 1
        local nm = many and tr('hint_anyof', { list = self:altNames(m.ids) }) or self:displayName(m.ids[1])
        d.action, d.item, d.sub = 'get', m.ids[1], 'item'
        local label = m.need > 1 and (nm .. ' (' .. m.have .. '/' .. m.need .. ')') or nm
        d.hint = entry.targetName and tr('hint_get_for', { item = label, name = entry.targetName })
          or tr('hint_get', { item = label })
        d.targetName = nm
        -- Dropped quest items may have no static placement at all.
        d.scanIds = m.ids
        d.targets = self:candidates(m.ids, ctx)
        if id == 'bm_wolfgiver' and d.item == 'ingred_belladonna_01' and #d.targets == 0 then
          d.targets = ctx.berryTargets and ctx.berryTargets(ctx.from) or {}
          local site = d.targets[1] and d.targets[1].berrySite
          d.hint = tr(
            site == 'plant' and 'hint_wf_plant' or site == 'area' and 'hint_wf_barrow' or 'hint_wf_berries'
          )
        end
        -- The ritual script creates the heart on this actor's death.
        -- A loose copy, if seen, still takes precedence.
        if id == 'bm_wolfgiver' and stage == 90 and d.item == 'ingred_innocent_heart' and #d.targets == 0 then
          local victim = 'wolfgiver_f_nord'
          d.targets = self:candidates({ victim }, ctx)
          for _, t in ipairs(d.targets) do
            t.id, t.holder = d.item, victim
          end
          d.hint = tr('hint_wf_ritual_heart')
        end
        d.key = key .. ':get:' .. tostring(m.ids[1])
      elseif m.kind == 'dead' then
        local nm = self:displayName(m.req.id)
        d.action, d.deadId, d.sub = 'kill', m.req.id, 'dead'
        d.hint = m.need > 1 and tr('hint_kill_progress', { name = nm, have = m.have, need = m.need })
          or tr('hint_kill', { name = nm })
        d.targetName = nm
        local moved
        d.scanIds = { m.req.id }
        d.targets, moved = self:candidates(d.scanIds, ctx)
        if moved then
          d.liveIds = { m.req.id }
        end
        d.key = key .. ':dead:' .. tostring(m.req.id)
      else
        d.action, d.sub, d.gold = 'note', 'gold', true
        d.hint = tr('hint_gold', { need = m.need, have = m.have })
        d.targets = {}
        d.key = key .. ':gold'
      end
      stageList[#stageList + 1] = d
    end
  end
  entry.waiting = waits or nil
  stageList[#stageList + 1] = entry
end

local function appendStage(list, stageList)
  -- move explicit prerequisite objectives in front of their parent
  local out = {}
  local byParent = {}
  for _, e in ipairs(stageList) do
    if e.prereqOf and not e.derived then
      byParent[e.prereqOf] = byParent[e.prereqOf] or {}
      table.insert(byParent[e.prereqOf], e)
    end
  end
  for _, e in ipairs(stageList) do
    if not (e.prereqOf and not e.derived) then
      if not e.derived and byParent[e.idx] then
        for _, pre in ipairs(byParent[e.idx]) do
          out[#out + 1] = pre
        end
        byParent[e.idx] = nil
      end
      out[#out + 1] = e
    end
  end
  -- A prerequisite of a filtered-out branch has no independent meaning.
  -- Leave its locked note to appendLocked instead of routing to a kill.
  for _, e in ipairs(out) do
    list[#list + 1] = e
  end
end

local function appendLocked(self, group, list, shownHints, lockedSteps, tr)
  -- Locked steps go last (never ahead of a step that is available now) and have no marker.
  local seenLocked = {}
  for _, l in ipairs(lockedSteps) do
    if not shownHints[l.hint] and not seenLocked[l.hint] then
      seenLocked[l.hint] = true
      local gid = self.data and self.data:groupOf(l.req.id)
      local info = gid and self.data:groupInfo(gid)
      local title = info and info.name
      -- the blocking quest is part of this group: its own steps are already in the list, the note would repeat them
      if gid and gid == group.id then
        title = nil
      end
      if title and title ~= '' then
        local step = l.hint:gsub('%.$', '')
        list[#list + 1] = {
          quest = l.quest,
          stage = l.stage,
          stageUsed = l.stageUsed,
          rank = 1000 + l.idx,
          idx = l.idx,
          action = 'note',
          hint = tr('hint_locked_after', { quest = title, step = step }),
          confidence = 0,
          requires = {},
          any = false,
          targets = {},
          locked = true,
          key = l.key .. ':locked',
        }
      end
    end
  end
end

-- A corpse can be a loot source, but never a dialogue partner. Keep status
-- separate from placement candidates (the stale position may be filtered out).
local function actorStatus(self, ctx, obj, entry, tr)
  if not ctx.live or #(obj.targets or {}) ~= 1 then
    return false
  end
  if obj.action ~= 'talk' and obj.action ~= 'bring' and obj.action ~= 'escort' then
    return false
  end
  local id = obj.targets[1]
  for _, p in ipairs(ctx.live(id) or {}) do
    if not p.corpse then
      return false
    end
  end
  local answer = ctx.found and ctx.found(id)
  local dead = (answer and answer.dead) or (ctx.observedDead and ctx.observedDead(id))
  local away = answer and answer.disabled
  if not dead and not away and ctx.corpseSeen and ctx.corpseSeen(id) then
    local locs = self.data and self.data:locations(id)
    -- Avoid declaring a generic actor dead because one copy has died.
    if locs and #locs == 1 and not locs[1][5] and not (answer and answer.space) then
      dead = true
    end
  end
  if not (dead or away) then
    return false
  end
  entry.actorState = dead and 'dead' or 'away'
  entry.hint = self:displayName(id) .. ' ' .. tr(dead and 'hint_actor_dead' or 'hint_actor_away') .. '.'
  return true
end

local function resolveEntry(self, ctx, group, objs, obj, entry, keepTarget, missing, stageList, tr)
  local targets, anyStale = targetsFor(self, ctx, group, obj, entry, tr)
  -- Journal history says which topics were discussed. A new topic may already be selectable.
  if obj.action == 'talk' and obj.topic and ctx.topicDiscussed and type(obj.src) == 'string' then
    local infoId = obj.src:match('^info:(.+)$')
    if infoId and ctx.topicDiscussed(infoId, obj.topic) == false then
      entry.topicUndiscussed = true
      entry.hint = ((entry.hint or ''):gsub('%.$', '')) .. ' ' .. tr('hint_topic_undiscussed') .. '.'
    end
  end
  if obj.disposition then
    entry.disposition = obj.disposition
    entry.hint = ((entry.hint or ''):gsub('%.$', ''))
      .. ' '
      .. tr('hint_disposition', { need = obj.disposition })
      .. '.'
  end
  if keepTarget then
    entry.deadId = keepTarget
  end
  if actorStatus(self, ctx, obj, entry, tr) then
    targets, missing = {}, {}
  elseif anyStale then
    describeStaleTarget(self, obj, entry, targets, tr)
  end
  if
    obj.action == 'kill'
    or obj.action == 'talk'
    or obj.action == 'bring'
    or obj.action == 'escort'
    or obj.action == 'get'
    or obj.action == 'activate'
    or obj.livingOnly
  then
    -- Scan source IDs even when the data has no corresponding placement.
    entry.scanIds = obj.targets
  end
  if
    entry.quest == 'mt_writnavil'
    and (entry.stageUsed == 75 or entry.stageUsed == 85)
    and obj.action == 'kill'
    and obj.space
    and ctx.live
  then
    local alive = {}
    for _, t in ipairs(targets) do
      if t.live and not t.corpse then
        alive[#alive + 1] = t
      end
    end
    if #alive > 0 then
      targets = alive
    elseif ctx.space == obj.space then
      targets = {}
    else
      -- Both brothers share a search area, not a reference or a spawn point.
      targets = { { id = obj.space, space = obj.space, space_only = true } }
    end
  end
  entry.targets = targets
  -- A script can spawn a quest actor with no placement in the ESM.
  -- Retain its record ID for the nearby scan until it comes into range.
  if group.mainland and #targets == 0 and (obj.action == 'kill' or obj.action == 'talk') then
    entry.liveIds = obj.targets
  end
  addProgress(self, ctx, objs, obj, entry, tr)
  appendObjectives(self, ctx, objs, obj, entry, missing, stageList, tr)
end

-- The same step often comes from several game sources (two dialogue lines, a line and a script) and reached the
-- journal twice, the copy listed under "other options". Keep the first of entries with the same action, text
-- and targets; entries with the same text but other targets (three different stalagmites) stay.
local function targetKey(t)
  local ref = t.ref or (tostring(t.x) .. ',' .. tostring(t.y) .. ',' .. tostring(t.z))
  return tostring(t.id)
    .. '@'
    .. tostring(t.space)
    .. '/'
    .. tostring(t.holder or '')
    .. '/'
    .. tostring(ref)
    .. (t.live and ':live' or t.space_only and ':area' or ':placed')
    .. (t.corpse and ':body' or '')
end

local function uniqueSteps(list)
  local main, keys, dropped, out = {}, {}, {}, {}
  for _, e in ipairs(list) do
    local ids = {}
    for _, t in ipairs(e.targets or {}) do
      ids[#ids + 1] = targetKey(t)
    end
    table.sort(ids)
    local k = table.concat({ e.action or '', e.hint or '', table.concat(ids, ',') }, '|')
    keys[e] = k
    if not e.derived and not e.prereqOf then
      local prev = main[k]
      if not prev then
        main[k] = e
      elseif (prev.waiting or prev.locked) and not (e.waiting or e.locked) then
        dropped[prev.key], main[k] = true, e
      else
        dropped[e.key] = true
      end
    end
  end
  -- Filter discarded dialogue variants before deduplicating prerequisites.
  -- A discarded variant cannot consume a shared prerequisite or leave an
  -- unrelated target on the compass. Keep the earliest actionable copy.
  local seen = {}
  for _, e in ipairs(list) do
    local k = keys[e]
    if not dropped[e.parentKey] and not dropped[e.key] and not seen[k] then
      seen[k] = true
      out[#out + 1] = e
    end
  end
  return out
end

local function markAlternatives(list)
  -- Prerequisites precede their parent. A blocked primary is not consent
  -- to switch to a different branch (including that branch's prerequisites).
  -- Keep the alternatives visible and their source targets available for scans.
  local primarySeen, holdBranch = false, false
  for _, step in ipairs(list) do
    if holdBranch then
      step.alternativeOnly = true
    elseif not primarySeen and not step.derived and not step.prereqOf then
      primarySeen = true
      holdBranch = step.waiting or step.actorState ~= nil
    end
  end
end

local function appendUndos(self, ctx, overrides, manualUndos, tr)
  manualUndos = manualUndos or {}
  for _, mark in ipairs(overrides) do
    local req = mark.req
    local label
    if req.type == 'item' then
      local ids = idList(req)
      label = #ids > 1 and self:altNames(ids) or self:displayName(ids[1])
    elseif req.type == 'dead' then
      label = self:displayName(req.id)
    else
      label = tr('hint_gold', { need = req.count or 1, have = ctx.gold and ctx.gold() or 0 })
    end
    manualUndos[#manualUndos + 1] = { key = mark.key, hint = label, markedDone = true, action = 'note' }
  end
  return manualUndos
end

local function checkDeposit(deposit, obj, missing, preBlocked)
  if deposit and obj.action == 'goto' then
    if deposit.glass_dagger_enamor and deposit.bk_enamor then
      preBlocked = true
    else
      for j = #missing, 1, -1 do
        local m = missing[j]
        if m.kind == 'item' and deposit[m.req.id] then
          table.remove(missing, j)
        end
      end
    end
  end
  return preBlocked
end

local function showLock(blocked, preBlocked, lockReq, journalOther, group, obj)
  return blocked
    and not preBlocked
    and lockReq
    and not journalOther
    and not group.unstarted
    and type(obj.hint) == 'string'
    and obj.hint ~= ''
end

local function makeEntry(id, stage, usedStage, i, obj, reqs, key, done, tr)
  local entry = {
    quest = id,
    stage = stage,
    stageUsed = usedStage,
    rank = obj.rank or i,
    action = obj.action or 'note',
    idx = i,
    hint = obj.hintKey and tr(obj.hintKey) or obj.hint or '',
    confidence = obj.confidence or 0,
    topic = obj.topic or nil,
    livingOnly = obj.livingOnly,
    choice = obj.choice or nil,
    any = obj.any and true or false,
    requires = reqs,
    prereqOf = obj.prereq_of or nil,
    key = key,
    markedDone = done and #reqs > 0 or nil,
  }
  if obj.corpseTarget or (id == 'bm_wolfgiver' and stage == 100 and obj.action == 'activate') then
    entry.corpseTarget = true
  end
  return entry
end

--- Resolve objectives of a group.
-- ctx = { space=, from={space,x,y,z}, stageOf=function(id)->stage,started,finished, count=function(itemId)->n,
--         dead=function(recordId)->kills, gold=function()->n, manual=function(objectiveKey)->bool,
--         live=function(recordId)->array of {space?,x,y,z} | nil }
-- Prerequisites (unmet item / dead / gold requires) become `derived` entries listed BEFORE their objective, which is
-- flagged `waiting` (gold never waits: it has no marker, only a note). Explicit prerequisite objectives (`prereq_of`)
-- are moved before their parent, hidden once their requirement is met, and not duplicated by derived entries.
-- @return array of objectives, set of relevant item ids (array)
function Resolver:resolve(group, ctx)
  local list, items, seenItem = {}, {}, {}
  local tr = ctx.tr or I18n.get
  if not group then
    return list, items
  end
  local startFound, observe = false, nil
  -- Steps hidden only because another quest must progress first: listed at the end as "After <quest>: <step>"
  -- so the player knows why the step is not available (see lockedNote below).
  local lockedSteps, shownHints = {}, {}
  local manualUndos
  local customId, customSteps = Factions.resolve(self.data, group, ctx, tr)
  for _, id in ipairs(customId and { customId } or group.started or {}) do
    local stage, st, usedStage, skip
    stage, st, usedStage, startFound, skip = stageFor(self, group, ctx, id, customId, customSteps, startFound)
    if st and not skip then
      local objs = st.objectives or {}
      if id == 'bm_cursedcaptain' and stage == 30 then
        observe = observe or {}
        observe['geilir the mumbling'] = true
      end
      -- At index 10 a missing item may already be in Salyn's chest.
      -- Only positive evidence of BOTH items enables the return trip.
      local deposit = id == 'tg_ss_enamor' and stage == 10 and ctx.enamorDeposit and ctx.enamorDeposit()
      -- The jail door unlocks a greeting without changing the journal index.
      local relamDoor = 'tr_m3_relam_door_jail_01'
      local relam = id == 'tr_m3_tt_ruinouskeep' and stage == 50
      local locked = relam and ctx.isLocked and ctx.isLocked(relamDoor)
      local stageList = {}
      local step =
        { id = id, stage = stage, objs = objs, relam = relam, relamDoor = relamDoor, locked = locked }
      for i, obj in ipairs(objs) do
        local preBlocked, keepTarget = checkConditions(group, ctx, step, obj, items, seenItem)
        if obj.reportDeath then
          observe = observe or {}
          observe[obj.reportDeath] = true
        end
        local reqs = obj.requires or {}
        local key = id .. ':' .. tostring(usedStage) .. ':' .. (obj.stepKey or i)
        local done = ctx.manual and ctx.manual(key) or false
        local failed, missing, lockReq, journalOther, overrides =
          checkRequirements(ctx, id, reqs, items, seenItem, done, key)
        -- Undo must remain accessible even if a journal condition hides the parent.
        if overrides then
          manualUndos = appendUndos(self, ctx, overrides, manualUndos, tr)
        end
        preBlocked = checkDeposit(deposit, obj, missing, preBlocked)
        local blocked = preBlocked or failed
        local hide = hidePrerequisite(ctx, id, usedStage, objs, obj, blocked)
        if showLock(blocked, preBlocked, lockReq, journalOther, group, obj) then
          lockedSteps[#lockedSteps + 1] = {
            quest = id,
            stage = stage,
            stageUsed = usedStage,
            idx = i,
            req = lockReq,
            hint = obj.hint,
            action = obj.action,
            key = key,
          }
        end
        if not blocked and not hide then
          if type(obj.hint) == 'string' then
            shownHints[obj.hint] = true
          end
          local entry = makeEntry(id, stage, usedStage, i, obj, reqs, key, done, tr)
          resolveEntry(self, ctx, group, objs, obj, entry, keepTarget, missing, stageList, tr)
        end
      end
      appendStage(list, stageList)
    end
  end
  appendLocked(self, group, list, shownHints, lockedSteps, tr)
  list = uniqueSteps(list)
  list.observe = observe
  list.manualUndos = manualUndos -- UI only, never routed or counted as objectives
  markAlternatives(list)
  return list, items
end

--- Actor ids whose body is still the place to reach once they die: the target of a "go to" step (the Ristaag's
--- hunt kills Sattir the Bold where he walked to, far from his placement) and anyone carrying a wanted item (the
--- second Glowing Key is looted from Tharsten Heart-Fang's body in Hircine's Hunt).
function Resolver.corpseTargets(list, out)
  out = out or {}
  for _, o in ipairs(list or {}) do
    for _, t in ipairs(o.targets or {}) do
      if t.id and ((o.action == 'goto' and not o.livingOnly) or o.corpseTarget) then
        out[t.id] = true
      end
      if t.holder then
        out[t.holder] = true
      end
    end
  end
  return out
end

--- Stable signature of a resolved list (used to detect changes that need a new route).
function Resolver.signature(list)
  local parts = {}
  for i, o in ipairs(list) do
    -- Invalidate a cached empty route when a scripted actor appears, without
    -- recalculating the route every time the actor moves.
    local key = o.liveIds and #o.liveIds > 0 and (o.key .. ':unplaced') or o.key
    if o.alternativeOnly then
      key = key .. ':alternative'
    end
    if o.actorState then
      key = key .. ':' .. o.actorState
    end
    if o.waiting then
      key = key .. ':waiting'
    end
    -- A later candidate can be the cheapest route. Track the whole set,
    -- using live reference ids so a moving actor does not churn the cache.
    for _, target in ipairs(o.targets or {}) do
      key = key .. ':' .. targetKey(target)
      if target.berrySite then
        key = key .. ':' .. target.berrySite .. ':' .. target.x .. ',' .. target.y .. ',' .. target.z
      end
      if target.found or target.stale or target.alt then
        key = key
          .. ':'
          .. (target.found and 'found' or target.stale and 'stale' or 'alt')
          .. ':'
          .. target.space
      end
    end
    parts[i] = key
  end
  return table.concat(parts, '|')
end

return Resolver
