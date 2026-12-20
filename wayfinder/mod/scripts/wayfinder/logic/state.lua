-- Tracked quest state (pure Lua 5.1).
--
-- Source of truth is the engine (types.Player.quests). The player script feeds a plain table
-- `{ [questId] = { stage = n, started = bool, finished = bool } }` into `resync`.
--
-- Group rule (documented choice):
--   * a group is ACTIVE if at least one of its journal ids is started and the group is not finished;
--   * a group is FINISHED when its most recently advanced started id is finished
--     ("most recently advanced" = highest advance sequence number; the sequence is seeded from the order of the
--     player's journal entries on load and then incremented whenever a stage change is observed).
--   * groups flagged `hidden` in quests_index (unnamed ids) or hidden by the user are not listed.
-- Persisted: selected group, tracked and hidden flags. Everything else is rebuilt from the engine.
local Text = require('scripts.wayfinder.logic.text')
local U = require('scripts.wayfinder.logic.utf8x')

local compare = require('scripts.wayfinder.logic.journalgate')
local State = {}
State.__index = State

function State.new(opts)
  opts = opts or {}
  local self = setmetatable({}, State)
  self.data = opts.data
  self.showBlocked = opts.showBlocked
  self.journalTitle = opts.journalTitle
  self.autoSwitch = opts.autoSwitch or function()
    return true
  end
  self.known = {} -- id -> { stage, started, finished }
  self.seq = {} -- id -> advance sequence
  self.counter = 0
  self.groups = {} -- gid -> group
  self.selected = nil
  self.tracked = {}
  self.hiddenByUser = {}
  self.kills = {} -- recordId -> kills observed (persisted)
  self.deadRefs = {} -- object id -> true; dedups Died events and corpse sightings (persisted)
  self.observedDead = {} -- verified NPC sightings, separate from historical kill counts
  self.manual = {} -- objective or requirement key -> true: requirements marked done by the player (persisted)
  self.synced = false
  self.rev = 0 -- bumped whenever anything nav/ui relevant changes
  return self
end

local function bump(self)
  self.rev = self.rev + 1
end

--- Seed recency from journal order (array of quest ids, oldest first).
function State:seed(order)
  for _, id in ipairs(order or {}) do
    if id then
      id = id:lower()
      self.counter = self.counter + 1
      self.seq[id] = self.counter
    end
  end
end

function State:_groupInfo(gid)
  return self.data and self.data:groupInfo(gid) or nil
end

local function indexedName(self, info)
  if not info then
    return nil
  end
  if info.mainland and self.journalTitle and not info.hidden then
    return self.journalTitle(info.ids[1]) or info.name
  end
  -- Translated data (Italian): the installed game's own quest title wins when it is translated (differs from English).
  if info.name_en and self.journalTitle and not info.hidden then
    local ok, t = pcall(self.journalTitle, info.ids[1])
    if ok and type(t) == 'string' and t:find('%S') and t ~= info.name_en then
      return t
    end
  end
  return info.name
end

function State:_rebuild()
  local groups = {}
  for id, q in pairs(self.known) do
    if q.started then
      local gid = (self.data and self.data:groupOf(id)) or id
      local g = groups[gid]
      if not g then
        local info = self:_groupInfo(gid)
        local name = indexedName(self, info)
        local journalOnly = not info and self.journalTitle ~= nil
        if journalOnly then
          name = self.journalTitle(id)
        end
        local unnamed = journalOnly and (not name or not name:find('%S'))
        if not name or name == '' then
          name = Text.humanize(gid)
        end
        g = {
          id = gid,
          name = name,
          mainland = info and info.mainland,
          started = {},
          journalOnly = journalOnly,
          hidden = unnamed or (info and info.hidden) or false,
          unobtainable = info and info.unobtainable or false,
        }
        groups[gid] = g
      end
      g.started[#g.started + 1] = id
    end
  end
  for gid, g in pairs(groups) do
    local seq = self.seq
    table.sort(g.started, function(a, b)
      local sa, sb = seq[a] or 0, seq[b] or 0
      if sa ~= sb then
        return sa > sb
      end
      return a < b
    end)
    g.last = g.started[1]
    g.recency = seq[g.last] or 0
    -- Isobel's berry hand-in has its own QSTF flag. It advances recency
    -- but only the main journal decides whether the rite is finished.
    local progress = self.known[g.last]
    if g.last == 'bm_wolfgiver_a' and self.known.bm_wolfgiver and self.known.bm_wolfgiver.started then
      progress = self.known.bm_wolfgiver
    end
    g.finished = progress.finished and true or false
    g.stage = progress.stage
    if g.finished then
      self.tracked[gid] = nil
    end
    if self.hiddenByUser[gid] then
      g.hidden = true
    end
  end
  self.groups = groups
end

--- Feed the engine's quest table. Returns changed(bool), changedIds(array).
function State:resync(quests)
  local changed, ids = false, {}
  local sorted, present = {}, {}
  for id in pairs(quests) do
    present[id:lower()] = true
    sorted[#sorted + 1] = id
  end
  table.sort(sorted)
  for _, id in ipairs(sorted) do
    local q = quests[id]
    local lid = id:lower()
    local old = self.known[lid]
    local started = q.started and true or false
    local finished = q.finished and true or false
    local stage = q.stage or 0
    if not old or old.stage ~= stage or old.started ~= started or old.finished ~= finished then
      if started and (not old or old.stage ~= stage or not old.started) then
        -- Keep the initial sequence seeded from journal order.
        if old or not self.seq[lid] then
          self.counter = self.counter + 1
          self.seq[lid] = self.counter
        end
      end
      self.known[lid] = { stage = stage, started = started, finished = finished }
      changed = true
      ids[#ids + 1] = lid
    end
  end
  -- quests that vanished (e.g. console reset)
  for id in pairs(self.known) do
    if not present[id] then
      self.seq[id] = nil
      self.known[id] = nil
      changed = true
    end
  end
  if changed or not self.synced then
    local wasStarted = self.selected and self.groups[self.selected]
    self:_rebuild()
    -- A removed journal entry must not silently turn into a selected offer.
    if wasStarted and not self.groups[self.selected] then
      self.selected = nil
    end
    self.synced = true
    -- Recheck the selection against the new journal, not cached start gates.
    bump(self)
    self:_fixSelection()
  end
  return changed, ids
end

--- Record an observed death. `objId` (unique per actor reference) dedups the Died event and corpse sightings.
-- @return true when it was new
function State:noteDeath(recordId, objId)
  recordId = recordId and recordId:lower()
  if not recordId then
    return false
  end
  if objId then
    local k = recordId .. '#' .. tostring(objId)
    if self.deadRefs[k] then
      return false
    end
    self.deadRefs[k] = true
  end
  self.kills[recordId] = (self.kills[recordId] or 0) + 1
  -- Invalidate both availability and current-area caches on new evidence.
  bump(self)
  return true
end

function State:killCount(recordId)
  return recordId and self.kills[recordId:lower()] or 0
end

function State:setManual(key, v)
  self.manual[key] = v and true or nil
  bump(self)
end
function State:isManual(key)
  return self.manual[key] and true or false
end

function State:isActive(g)
  return g and not g.unstarted and not g.finished and not g.hidden
end

function State:_sortedGroups(pred)
  local list = {}
  for _, g in pairs(self.groups) do
    if pred(g) then
      list[#list + 1] = g
    end
  end
  table.sort(list, function(a, b)
    if a.recency ~= b.recency then
      return a.recency > b.recency
    end
    local la, lb = U.lowerMemo(a.name or ''), U.lowerMemo(b.name or '')
    if la ~= lb then
      return la < lb
    end
    return a.id < b.id
  end)
  return list
end

function State:activeGroups()
  return self:_sortedGroups(function(g)
    return not g.finished and not g.hidden
  end)
end

function State:finishedGroups()
  return self:_sortedGroups(function(g)
    return g.finished and not g.hidden
  end)
end

--- Groups the user hid (not those hidden by the index), started ones only.
function State:hiddenGroups()
  return self:_sortedGroups(function(g)
    return self.hiddenByUser[g.id] and true or false
  end)
end

--- Started group, else the pseudo-group of an unstarted quest (see unstartedGroups).
function State:group(gid)
  if not gid then
    return nil
  end
  return self.groups[gid] or self:unstartedGroup(gid)
end

-- ------------------------------------------------------------------ quests nobody started yet (starts.lua)
--- gid -> start info from the generated starts.lua, or nil when the data has none.
function State:startsMap()
  return self.data and self.data.starts and self.data:starts() or nil
end

local function gateName(self, id)
  local gid = self.data and self.data:groupOf(id)
  local info = gid and self:_groupInfo(gid)
  local n = indexedName(self, info)
  if not n or n == '' then
    n = Text.humanize(id)
  end
  return n
end

--- Values of mwscript globals read in game ({ name = number }). Returns true when something changed.
function State:setGlobals(values, replace)
  if type(values) ~= 'table' then
    return false
  end
  -- The player requests a complete snapshot. Other callers can still send deltas.
  local old, fresh, changed = self.globals or {}, {}, false
  for k, v in pairs(values) do
    if type(k) == 'string' and type(v) == 'number' then
      fresh[k] = v
      if old[k] ~= v then
        changed = true
      end
    end
  end
  for k in pairs(old) do
    if fresh[k] == nil then
      if replace then
        changed = true
      else
        fresh[k] = old[k]
      end
    end
  end
  self.globals = fresh
  if changed then
    bump(self)
    if self.selected and not self.groups[self.selected] then
      self:_fixSelection()
    end
  end
  return changed
end

--- Factions the player belongs to (list of ids), and optionally their ranks ({[id] = rank from 0}) and the
--- factions they are expelled from (list of ids; getFactions still lists those). Returns true when the set, a
--- rank or an expulsion changed.
function State:setFactions(list, ranks, expelled)
  if type(list) ~= 'table' then
    return false
  end
  local set, rk, ex = {}, {}, {}
  for _, f in ipairs(type(expelled) == 'table' and expelled or {}) do
    if type(f) == 'string' then
      ex[f:lower()] = true
    end
  end
  for _, f in ipairs(list) do
    if type(f) == 'string' then
      set[f:lower()] = true
    end
  end
  for f, r in pairs(type(ranks) == 'table' and ranks or {}) do
    if type(f) == 'string' and type(r) == 'number' and set[f:lower()] then
      rk[f:lower()] = r
    end
  end
  local old, changed = self.factions or {}, self.factions == nil
  for k in pairs(set) do
    if not old[k] then
      changed = true
    end
  end
  for k in pairs(old) do
    if not set[k] then
      changed = true
    end
  end
  local oldR = self.factionRanks or {}
  for k, v in pairs(rk) do
    if oldR[k] ~= v then
      changed = true
    end
  end
  for k in pairs(oldR) do
    if rk[k] == nil then
      changed = true
    end
  end
  local oldE = self.factionExpelled or {}
  for k in pairs(ex) do
    if not oldE[k] then
      changed = true
    end
  end
  for k in pairs(oldE) do
    if not ex[k] then
      changed = true
    end
  end
  if changed then
    self.factions = set
    self.factionRanks = rk
    self.factionExpelled = ex
    bump(self)
    if self.selected and not self.groups[self.selected] then
      self:_fixSelection()
    end
  end
  return changed
end

--- Names of the mwscript globals some start entry depends on.
function State:globalNames()
  local seen, out = {}, {}
  for _, s in pairs(self:startsMap() or {}) do
    for _, r in ipairs(type(s) == 'table' and s.requireGlobals or {}) do
      if type(r.global) == 'string' and not seen[r.global] then
        seen[r.global] = true
        out[#out + 1] = r.global
      end
    end
  end
  table.sort(out)
  return out
end

-- Keep every indexed start in the journal. Distinguish an unmet condition
-- from choices that exclude a branch in the current playthrough.
local function branchLocks(self, s, locked, showBlocked)
  local conflict = {}
  if not (s.unlessFaction and self.factions and self.factions[s.unlessFaction]) then
    for _, f in ipairs(s.excludeIfFaction or {}) do
      if self.factions and self.factions[f] then
        local name = (self.factionName and self.factionName(f)) or Text.humanize(f)
        locked[#locked + 1] = { id = 'rival:' .. f, kind = 'rival', name = name }
        conflict.faction = true
      end
    end
  end
  for _, r in ipairs(s.requireGlobals or {}) do
    local v = self.globals and self.globals[r.global]
    if
      (v == nil and (showBlocked or r.strict)) or (v ~= nil and not compare(r.op or '>=', v, r.value or 0))
    then
      locked[#locked + 1] = {
        id = 'global:' .. r.global,
        kind = 'global',
        name = r.global,
        current = v,
        need = r.value,
        op = r.op,
      }
    end
  end
  for _, x in ipairs(s.excludedBy or {}) do
    local id = type(x) == 'table' and x.id or x
    local have = id and self:stageOf(id) or 0
    if have > 0 and (type(x) ~= 'table' or compare(x.op or '>=', have, x.value or 0)) then
      locked[#locked + 1] = {
        id = 'choice:' .. id,
        kind = 'choice',
        name = gateName(self, id),
        source = id,
        current = have,
      }
      conflict[id] = true
    end
  end
  return conflict
end

--- Faction, expulsion and rank locks of a start entry; appended to `locked`, names remembered in `seen`.
local function factionLocks(self, s, locked, seen)
  -- the starting dialogue needs a faction the player is not in (only once factions were read)
  local fac = s.requireFaction
  if fac and self.factions and not self.factions[fac] then
    local n = (self.factionName and self.factionName(fac)) or Text.humanize(fac)
    seen[n] = true
    locked[#locked + 1] = { id = 'faction:' .. fac, kind = 'faction', name = n }
  elseif
    fac
    and self.factions
    and self.factions[fac]
    and self.factionExpelled
    and self.factionExpelled[fac]
  then
    -- still listed among the player's factions, but expelled: the starting dialogue refuses them
    local base = (self.factionName and self.factionName(fac)) or Text.humanize(fac)
    local n = (self.expelledName and self.expelledName(fac, base)) or (base .. ' (expelled)')
    seen[n] = true
    locked[#locked + 1] = { id = 'expelled:' .. fac, kind = 'expelled', name = n }
  end
  -- a member below the rank the starting dialogue asks for (only once that rank was read)
  local need = s.requireRank
  local have = fac
    and need
    and self.factions
    and self.factions[fac]
    and self.factionRanks
    and self.factionRanks[fac]
  if have and have < need then
    local n = (self.factionRankName and self.factionRankName(fac, need))
      or ((self.factionName and self.factionName(fac)) or Text.humanize(fac)) .. ' ' .. (need + 1)
    seen[n] = true
    locked[#locked + 1] =
      { id = 'rank:' .. fac .. ':' .. need, kind = 'rank', name = n, current = have + 1, need = need + 1 }
  end
end

--- Why a start cannot be taken yet: list of { id, name }, empty when nothing blocks it.
local function startLocks(self, s, showBlocked)
  local locked, seen = {}, {}
  local conflict = branchLocks(self, s, locked, showBlocked)
  if not showBlocked and #locked > 0 then
    return nil
  end
  if not conflict.faction then
    factionLocks(self, s, locked, seen)
  end
  for _, gate in ipairs(s.gates or {}) do
    if
      not conflict[gate.id] and not compare(gate.op or '>=', self:stageOf(gate.id) or 0, gate.value or 0)
    then
      local n = gateName(self, gate.id)
      if not seen[n] then
        seen[n] = true
        locked[#locked + 1] = {
          id = gate.id,
          name = n,
          kind = 'journal',
          current = self:stageOf(gate.id) or 0,
          need = gate.value,
          op = gate.op or '>=',
        }
      end
    end
  end
  -- gatesAny: one of these journal conditions is enough (the starting scripts accept either predecessor)
  if s.gatesAny and #s.gatesAny > 0 then
    local names, met = {}, false
    for _, gate in ipairs(s.gatesAny) do
      if compare(gate.op or '>=', self:stageOf(gate.id) or 0, gate.value or 0) then
        met = true
        break
      end
      names[#names + 1] = gateName(self, gate.id)
    end
    local n = table.concat(names, ' / ')
    if not met and not seen[n] then
      seen[n] = true
      locked[#locked + 1] = { id = s.gatesAny[1].id, kind = 'oneOf', name = n }
    end
  end
  if s.reportDeath and self:killCount(s.reportDeath) < 1 then
    locked[#locked + 1] = {
      id = 'report:' .. s.reportDeath,
      kind = 'report',
      name = self.data:name(s.reportDeath) or Text.humanize(s.reportDeath),
    }
  end
  return locked
end

-- for every group of starts.lua with no started id. Sorted by name; rebuilt when the state revision changes.
function State:unstartedGroups()
  local show = self.showBlocked and self.showBlocked() or false
  if self._unst and self._unstRev == self.rev and self._showBlocked == show then
    return self._unst
  end
  local list, map = {}, {}
  local starts = self:startsMap()
  for gid, s in pairs(starts or {}) do
    local locked = not self.groups[gid] and startLocks(self, s, show)
    if locked then
      local info = self:_groupInfo(gid)
      local name = indexedName(self, info)
      if not name or name == '' then
        name = Text.humanize(gid)
      end
      local ids = {}
      for _, id in ipairs(info and info.ids or { gid }) do
        ids[#ids + 1] = id
      end
      local g = {
        id = gid,
        name = name,
        mainland = info and info.mainland,
        started = ids,
        unstarted = true,
        hidden = false,
        finished = false,
        unobtainable = false,
        recency = 0,
        status = #locked > 0 and 'locked' or 'available',
        locked = locked,
      }
      list[#list + 1] = g
      map[gid] = g
    end
  end
  table.sort(list, function(a, b)
    local la, lb = U.lowerMemo(a.name or ''), U.lowerMemo(b.name or '')
    if la ~= lb then
      return la < lb
    end
    return a.id < b.id
  end)
  self._showBlocked = show
  self._unst, self._unstMap, self._unstRev = list, map, self.rev
  return list
end

function State:unstartedGroup(gid)
  self:unstartedGroups()
  return self._unstMap[gid]
end

function State:selectedGroup()
  local g = self.selected and self.groups[self.selected]
  if g and not g.journalOnly and self:isActive(g) then
    return g
  end
  if self.selected and not g then
    local u = self:unstartedGroup(self.selected)
    if u and u.status == 'available' then
      return u
    end
  end
  return nil
end

function State:_fixSelection()
  if not self.synced then
    return
  end
  if self:selectedGroup() then
    return
  end
  local prev = self.selected
  self.selected = nil
  if self.autoSwitch() then
    for _, g in ipairs(self:activeGroups()) do
      if not g.journalOnly and not g.unobtainable then
        self.selected = g.id
        break
      end
    end
  end
  if prev ~= self.selected then
    bump(self)
  end
end

function State:canSelect(g)
  return g
    and not g.hidden
    and not g.journalOnly
    and not g.finished
    and (self:isActive(g) or (g.unstarted and g.status == 'available'))
end

function State:canTrack(g)
  return self:isActive(g) and (not g.journalOnly or self.tracked[g.id])
end

function State:select(gid)
  local g = self.groups[gid]
  if not g then
    local u = self:unstartedGroup(gid)
    if u and u.status == 'available' then
      g = u
    end
  end
  if not self:canSelect(g) then
    return false
  end
  if self.selected ~= gid then
    self.selected = gid
    bump(self)
  end
  return true
end

--- Select the next/previous active group; returns the newly selected group or nil.
function State:cycle(dir)
  local list = {}
  for _, g in ipairs(self:activeGroups()) do
    if not g.journalOnly and not g.unobtainable then
      list[#list + 1] = g
    end
  end
  if #list == 0 then
    return nil
  end
  local idx = 0
  for i, g in ipairs(list) do
    if g.id == self.selected then
      idx = i
      break
    end
  end
  local n
  if idx == 0 then
    n = (dir >= 0) and 1 or #list
  else
    n = ((idx - 1 + (dir >= 0 and 1 or -1)) % #list) + 1
  end
  self.selected = list[n].id
  bump(self)
  return list[n]
end

function State:isTracked(gid)
  return self.tracked[gid] and true or false
end

function State:toggleTracked(gid)
  if not self:canTrack(self.groups[gid]) then
    return false
  end
  if self.tracked[gid] then
    self.tracked[gid] = nil
  else
    self.tracked[gid] = true
  end
  bump(self)
  return self.tracked[gid] and true or false
end

function State:setHidden(gid, v)
  self.hiddenByUser[gid] = v and true or nil
  self:_rebuild()
  self:_fixSelection()
  bump(self)
end

--- Groups shown as additional (secondary) markers: tracked, active, not the selected one.
function State:trackedGroups()
  local out = {}
  for _, g in ipairs(self:activeGroups()) do
    if not g.journalOnly and self.tracked[g.id] and g.id ~= self.selected then
      out[#out + 1] = g
    end
  end
  return out
end

function State:stageOf(id)
  local q = self.known[id]
  return q and q.stage or 0, q and q.started or false, q and q.finished or false
end

function State:save()
  local tracked, hidden = {}, {}
  for k in pairs(self.tracked) do
    tracked[#tracked + 1] = k
  end
  for k in pairs(self.hiddenByUser) do
    hidden[#hidden + 1] = k
  end
  table.sort(tracked)
  table.sort(hidden)
  local manual, refs, observed, kills = {}, {}, {}, {}
  for id, n in pairs(self.kills) do
    kills[id] = n
  end
  for k in pairs(self.observedDead) do
    observed[#observed + 1] = k
  end
  table.sort(observed)
  for k in pairs(self.manual) do
    manual[#manual + 1] = k
  end
  for k in pairs(self.deadRefs) do
    refs[#refs + 1] = k
  end
  table.sort(manual)
  table.sort(refs)
  return {
    selected = self.selected,
    tracked = tracked,
    hidden = hidden,
    kills = kills,
    manual = manual,
    deadRefs = refs,
    observedDead = observed,
  }
end

function State:load(t)
  if type(t) ~= 'table' then
    t = {}
  end
  -- Always revalidate persisted selection even when the journal did not change.
  self.synced = false
  self.known, self.seq, self.groups, self.counter = {}, {}, {}, 0
  self.factions, self.factionRanks, self.globals, self.factionExpelled = nil, nil, nil, nil
  self._unst, self._unstRev, self._unstMap = nil, nil, nil
  self.observedDead = {}
  for _, k in ipairs(type(t.observedDead) == 'table' and t.observedDead or {}) do
    if type(k) == 'string' then
      self.observedDead[k] = true
    end
  end
  self.selected = type(t.selected) == 'string' and t.selected or nil
  self.tracked, self.hiddenByUser = {}, {}
  for _, k in ipairs(type(t.tracked) == 'table' and t.tracked or {}) do
    self.tracked[k] = true
  end
  for _, k in ipairs(type(t.hidden) == 'table' and t.hidden or {}) do
    self.hiddenByUser[k] = true
  end
  self.kills, self.deadRefs, self.manual = {}, {}, {}
  for k, n in pairs(type(t.kills) == 'table' and t.kills or {}) do
    if type(k) == 'string' and type(n) == 'number' then
      self.kills[k] = n
    end
  end
  if type(t.deadRefs) == 'table' then
    for _, k in ipairs(t.deadRefs) do
      self.deadRefs[k] = true
    end
  end
  if type(t.manual) == 'table' then
    for _, k in ipairs(t.manual) do
      self.manual[k] = true
    end
  end
  bump(self)
end

return State
