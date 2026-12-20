-- Quest discovery helpers (pure Lua 5.1): progress counts, "where is this quest", "here" filter, place buckets.
-- Needs the generated places.lua + starts.lua (docs/DATA_CONTRACT.md); `enabled()` is false without them and
-- every method then degrades to an empty result.
local Places = require('scripts.wayfinder.logic.places')
local Resolver = require('scripts.wayfinder.logic.resolver')
local U = require('scripts.wayfinder.logic.utf8x')

local Discover = {}
Discover.__index = Discover

local MAX_OBJECTIVES, MAX_TARGETS, MAX_LOCATIONS = 6, 3, 4

function Discover.new(opts)
  local self = setmetatable({}, Discover)
  self.data = opts.data
  self.state = opts.state
  self.places = opts.places or Places.new(opts.data)
  self.cache, self.cacheRev = {}, -1
  return self
end

function Discover:enabled()
  return self.places:enabled() and self.state:startsMap() ~= nil
end

--- { total, done, started (in progress), notStarted } over the groups of starts.lua.
function Discover:summary()
  local st = self.state
  local r = { total = 0, done = 0, started = 0, notStarted = 0 }
  for gid in pairs(st:startsMap() or {}) do
    r.total = r.total + 1
    local g = st.groups[gid]
    if not g then
      r.notStarted = r.notStarted + 1
    elseif g.finished then
      r.done = r.done + 1
    else
      r.started = r.started + 1
    end
  end
  return r
end

-- Each quest belongs to its primary starting region even when the objective moves elsewhere.
function Discover:regionProgress(region)
  local done, total = 0, 0
  if not region then
    return done, total
  end
  for id, start in pairs(self.state:startsMap() or {}) do
    if self.places:regionOf(start.area) == region then
      total = total + 1
      local group = self.state.groups[id]
      if group and group.finished then
        done = done + 1
      end
    end
  end
  return done, total
end

local cmp = require('scripts.wayfinder.logic.journalgate')

local function journalBlocked(st, obj)
  for _, req in ipairs(obj.requires or {}) do
    if req.type == 'journal' and not cmp(req.op or '>=', st:stageOf(req.id) or 0, req.value or 0) then
      return true
    end
  end
  return false
end

--- Areas of the CURRENT objectives of an active group: { primary = areaKey|nil, list = {keys}, set = {key=true} }.
-- Cheap and static: stage objectives -> their first target ids -> first locations (no live scan). Cached per state revision.
function Discover:currentAreas(g)
  if self.cacheRev ~= self.state.rev then
    self.cache, self.cacheRev = {}, self.state.rev
  end
  local c = self.cache[g.id]
  if c then
    return c
  end
  c = { list = {}, set = {} }
  self.cache[g.id] = c
  local P, data, st = self.places, self.data, self.state
  local function add(key)
    if key and not c.set[key] then
      c.set[key] = true
      c.list[#c.list + 1] = key
      if not c.primary then
        c.primary = key
      end
    end
  end
  for _, id in ipairs(g.started or {}) do
    local stage, _, fin = st:stageOf(id)
    local q = data:quest(id)
    local s, usedStage = Resolver.pickStage(q, stage)
    if s and not fin and not s.finished then
      if id == 'bm_cursedcaptain' and stage == 30 and not g.mainland then
        s = Resolver.captainStage(
          st:stageOf('bm_sadseer') or 0,
          st:stageOf('bm_cursedcaptain_a') or 0,
          st.killCount and st:killCount('geilir the mumbling') or 0
        )
      end
      for i, obj in ipairs(s.objectives or {}) do
        if i > MAX_OBJECTIVES then
          break
        end
        local blocked = Resolver.excluded(obj, s.objectives, function(actor)
          return st.killCount and st:killCount(actor) or 0
        end)
        local parent = obj.prereq_of and s.objectives[obj.prereq_of]
        blocked = blocked or journalBlocked(st, obj) or (parent and journalBlocked(st, parent))
        if not blocked then
          local loc = not g.mainland and Resolver.stageLocation(data, id, usedStage, obj)
          if loc then
            add(P:areaOf(loc[1], loc[2], loc[3]))
          elseif obj.action == 'goto' and obj.space then
            local p = obj.pos
            add(P:areaOf(obj.space, p and p[1], p and p[2]))
          else
            for ti, tid in ipairs(obj.targets or {}) do
              if ti > MAX_TARGETS then
                break
              end
              for li, l in ipairs(data:locations(tid) or {}) do
                if li > MAX_LOCATIONS then
                  break
                end
                add(P:areaOf(l[1], l[2], l[3]))
              end
            end
          end
        end
      end
    end
  end
  return c
end

--- Area a group is listed under: unstarted -> its start area; active -> area of the current objective, else start area.
-- `here` (area key) wins when the group is relevant to that area.
function Discover:placeOf(g, here)
  if here and self:isHere(g, here) then
    return here
  end
  local info = self.state:startsMap()
  local s = info and info[g.id]
  if g.unstarted then
    return s and s.area or nil
  end
  if not g.finished then
    local a = self:currentAreas(g).primary
    if a then
      return a
    end
  end
  return s and s.area or nil
end

--- Is this group relevant to the area? unstarted: any of its start areas; active: a current objective target is there.
function Discover:isHere(g, area)
  if not area then
    return false
  end
  local info = self.state:startsMap()
  local s = info and info[g.id]
  if g.unstarted then
    for _, a in ipairs(s and s.areas or {}) do
      if a == area then
        return true
      end
    end
    return s ~= nil and s.area == area
  end
  if not g.finished then
    if self:currentAreas(g).set[area] then
      return true
    end
    return false
  end
  return s ~= nil and s.area == area
end

--- Unstarted groups relevant to an area ({ availableOnly }).
function Discover:hereUnstarted(area, availableOnly)
  local out = {}
  if not area then
    return out
  end
  for _, g in ipairs(self.state:unstartedGroups()) do
    if (not availableOnly or g.status == 'available') and self:isHere(g, area) then
      out[#out + 1] = g
    end
  end
  return out
end

local function sortItems(items)
  table.sort(items, function(a, b)
    local fa, fb = a.finished and 1 or 0, b.finished and 1 or 0
    if fa ~= fb then
      return fa < fb
    end
    local ka, kb = a.status == 'locked' and 1 or 0, b.status == 'locked' and 1 or 0
    if ka ~= kb then
      return ka < kb
    end
    local la, lb = U.lowerMemo(a.name or ''), U.lowerMemo(b.name or '')
    if la ~= lb then
      return la < lb
    end
    return a.id < b.id
  end)
end

--- Counts of a list of groups: active (started, unfinished), avail (unstarted, available), locked (unstarted, locked), done.
function Discover.counts(items)
  local c = { active = 0, avail = 0, locked = 0, done = 0 }
  for _, g in ipairs(items) do
    if g.unstarted then
      if g.status == 'locked' then
        c.locked = c.locked + 1
      else
        c.avail = c.avail + 1
      end
    elseif g.finished then
      c.done = c.done + 1
    else
      c.active = c.active + 1
    end
  end
  return c
end

--- Bucket groups by place: array of regions { key, name|nil, areas = { {key,name,items,notDone,total} }, notDone, total }.
-- Regions follow Places:groups() order (by name, region-less after, unknown last); areas: settlements, then wilderness.
function Discover:byPlace(items, here)
  local P = self.places
  local regions, regOf = {}, {}
  for _, g in ipairs(items) do
    local ak = self:placeOf(g, here)
    if ak and not P:area(ak) then
      ak = nil
    end
    local rk = P:bucketOf(ak)
    local r = regOf[rk]
    if not r then
      r = {
        key = rk,
        name = (rk ~= Places.OTHER and rk ~= Places.UNKNOWN) and P:regionName(rk) or nil,
        areaMap = {},
        areas = {},
        notDone = 0,
        total = 0,
      }
      regOf[rk] = r
      regions[#regions + 1] = r
    end
    local akey = ak or Places.UNKNOWN
    local a = r.areaMap[akey]
    if not a then
      a = { key = akey, name = ak and P:areaName(ak) or nil, items = {}, notDone = 0, total = 0 }
      r.areaMap[akey] = a
      r.areas[#r.areas + 1] = a
    end
    a.items[#a.items + 1] = g
    a.total, r.total = a.total + 1, r.total + 1
    if not g.finished then
      a.notDone, r.notDone = a.notDone + 1, r.notDone + 1
    end
  end
  local function rank(k)
    if k == Places.UNKNOWN then
      return 2
    elseif k == Places.OTHER then
      return 1
    end
    return 0
  end
  table.sort(regions, function(a, b)
    local ra, rb = rank(a.key), rank(b.key)
    if ra ~= rb then
      return ra < rb
    end
    local la, lb = U.lowerMemo(a.name or a.key), U.lowerMemo(b.name or b.key)
    if la ~= lb then
      return la < lb
    end
    return a.key < b.key
  end)
  for _, r in ipairs(regions) do
    table.sort(r.areas, function(a, b)
      return P:areaLess(a.key, b.key)
    end)
    r.counts = { active = 0, avail = 0, locked = 0, done = 0 }
    for _, a in ipairs(r.areas) do
      sortItems(a.items)
      a.counts = Discover.counts(a.items)
      for k, v in pairs(a.counts) do
        r.counts[k] = r.counts[k] + v
      end
    end
  end
  return regions
end

return Discover
