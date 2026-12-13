-- Lazy, fault-tolerant loader for the generated data modules (see docs/DATA_CONTRACT.md).
-- Pure Lua 5.1. Every accessor tolerates missing modules / ids.
local Data = {}
Data.__index = Data

function Data.new(opts)
  opts = opts or {}
  local self = setmetatable({}, Data)
  self.prefix = opts.prefix or 'scripts.wayfinder.data.en.'
  self.live = opts.live            -- function(id) -> live engine name (used when preferLive)
  self.preferLive = opts.preferLive
  self.require = opts.require or require
  -- Optional: modules missing from this locale are read from fallbackPrefix, then passed to translate(name, mod)
  -- (used by the Italian locale, which ships translations instead of a separate data build).
  self.fallbackPrefix = opts.fallbackPrefix
  self.translate = opts.translate
  self.cache = {}
  self.errors = {}
  return self
end

function Data:load(name)
  local c = self.cache[name]
  if c ~= nil then return c or nil end
  local ok, mod = pcall(self.require, self.prefix .. name)
  if (not ok or type(mod) ~= 'table') and self.fallbackPrefix then
    ok, mod = pcall(self.require, self.fallbackPrefix .. name)
    if ok and type(mod) == 'table' and self.translate then
      local okT, err = pcall(self.translate, name, mod)
      if not okT then self.errors[name .. ':translate'] = tostring(err) end
    end
  end
  if ok and type(mod) == 'table' then
    self.cache[name] = mod
    return mod
  end
  self.cache[name] = false
  if not ok then self.errors[name] = tostring(mod) end
  return nil
end

function Data:index()
  return self:load('quests_index') or { groups = {}, quest_group = {} }
end

function Data:world() return self:load('world') end
--- Quest discovery modules (docs/DATA_CONTRACT.md); nil when the data was built without them.
function Data:places() return self:load('places') end
local startFixed = setmetatable({}, { __mode = 'k' })
--- starts.lua with the locale-independent corrections of data/start_fixes.lua merged in (once).
function Data:starts()
  local st = self:load('starts')
  -- remembered per table, outside it: a module table shared through require is fixed once, whoever loads it,
  -- and no extra key shows up when the entries are iterated
  if type(st) ~= 'table' or startFixed[st] then return st end
  startFixed[st] = true
  local ok, fixes = pcall(require, 'scripts.wayfinder.data.start_fixes')
  if not ok or type(fixes) ~= 'table' then return st end
  for gid, fx in pairs(fixes) do
    local e = st[gid]
    if type(e) == 'table' then
      local g = {}
      for _, x in ipairs(e.gates or {}) do g[#g + 1] = x end
      for _, x in ipairs(fx.gates or {}) do g[#g + 1] = x end
      e.gates = g
      if fx.requireGlobals then
        local r = {}
        for _, v in ipairs(e.requireGlobals or {}) do r[#r + 1] = v end
        for _, v in ipairs(fx.requireGlobals) do r[#r + 1] = v end
        e.requireGlobals = r
      end
      if fx.excludedBy then
        local x = {}
        for _, v in ipairs(e.excludedBy or {}) do x[#x + 1] = v end
        for _, v in ipairs(fx.excludedBy) do x[#x + 1] = v end
        e.excludedBy = x
      end
    end
  end
  return st
end

function Data:groupOf(questId)
  local idx = self:index()
  return idx.quest_group and idx.quest_group[questId]
end

function Data:groupInfo(gid)
  local idx = self:index()
  return idx.groups and idx.groups[gid]
end

function Data:groupCount()
  local n = 0
  for _ in pairs(self:index().groups or {}) do n = n + 1 end
  return n
end

--- Quest data for one journal id: { stages = {...}, start = {...} } or nil.
function Data:quest(questId)
  local gid = self:groupOf(questId)
  local info = gid and self:groupInfo(gid)
  local file = info and info.file or gid
  if not file then return nil end
  local mod = self:load('quests.' .. file)
  return mod and mod[questId] or nil
end

--- Where a base record id can be found: array of { space, x, y, z [, holder] } or nil.
function Data:locations(id)
  local L = self:load('locations')
  if not L then return nil end
  local g = rawget(L, 'get')
  if type(g) == 'function' then
    local ok, r = pcall(g, id)
    return ok and r or nil
  end
  return L[id]
end

function Data:name(id)
  if self.preferLive and self.live then
    local ok, lv = pcall(self.live, id)
    if ok and type(lv) == 'string' and lv ~= '' then return lv end
  end
  local N = self:load('names')
  return N and N[id] or nil
end

return Data
