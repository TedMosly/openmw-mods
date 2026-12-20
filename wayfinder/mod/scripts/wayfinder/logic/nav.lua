-- Navigation adapter over logic/router.lua (pure Lua 5.1).
-- Uses the real router when it can be loaded together with data/world.lua, otherwise a trivial fallback
-- (straight line to the nearest target in the same space, nothing otherwise).
-- Routes are recomputed only on: space change, objective/selection/settings change (signature), or the player moving
-- more than `moveThreshold` units in the exterior. Never per frame.
---@class WayfinderNav
---@field world? table
---@field real boolean
---@field router table
---@field RouterModule table
---@field moveThreshold number
---@field names? table<string, string>
---@field describeFn? fun(route: table): string[]
---@field lastFrom? table
---@field sig? string
---@field rev integer
---@field secondary table[]
---@field pending table[]
---@field primary? {objective: table, route: table, wp: table?}
---@field log fun(message: string)
local Nav = {}
Nav.__index = Nav

local function dist(ax, ay, az, bx, by, bz)
  local dx, dy, dz = bx - ax, by - ay, (bz or 0) - (az or 0)
  return math.sqrt(dx * dx + dy * dy + dz * dz)
end

--- Fallback router with the same interface as the real one.
local Fallback = {}
Fallback.__index = Fallback
function Fallback.new()
  return setmetatable({}, Fallback)
end
function Fallback:route(from, targets)
  local best, bd
  for _, t in ipairs(targets or {}) do
    if t.space == from.space and t.x then
      local d = dist(from.x, from.y, from.z, t.x, t.y, t.z)
      if not bd or d < bd then
        best, bd = t, d
      end
    end
  end
  if not best then
    return nil
  end
  return {
    cost = bd,
    target = best,
    steps = { { kind = 'walk', space = best.space, x = best.x, y = best.y, z = best.z, label = best.id } },
  }
end
function Fallback.describe(route)
  if not route then
    return {}
  end
  return { 'Head to the destination.' }
end

--- opts: world (table|nil), router (module|nil, injected for tests), log (function), moveThreshold
---@return WayfinderNav
function Nav.new(opts)
  opts = opts or {}
  local self = setmetatable({}, Nav)
  self.log = opts.log or function(_message) end
  self.world = opts.world
  self.moveThreshold = opts.moveThreshold or 300
  self.real = false
  self.RouterModule = Fallback
  local RM = opts.router
  if RM == nil and self.world then
    local ok, mod = pcall(require, 'scripts.wayfinder.logic.router')
    if ok and type(mod) == 'table' and mod.new then
      RM = mod
    elseif not ok then
      self.log('router unavailable: ' .. tostring(mod))
    end
  end
  if RM and self.world then
    local ok, r = pcall(RM.new, self.world)
    if ok and r then
      self.router, self.RouterModule, self.real = r, RM, true
    else
      self.log('Router.new failed: ' .. tostring(r))
    end
  end
  if not self.router then
    self.router = Fallback.new()
  end
  self.sig, self.lastFrom = nil, nil
  self.primary = nil -- { objective=, route=, wp= }
  self.secondary = {} -- array of { group=, objective=, route=, wp= }
  self.pending = {}
  self.rev = 0
  return self
end

local function prepTargets(self, obj)
  local out = {}
  for _, t in ipairs(obj.targets or {}) do
    if t.space_only then
      local w = self.world
      local ns = w and w.space_nodes and w.space_nodes[t.space]
      local n = ns and ns[1]
      if n then
        out[#out + 1] = { space = t.space, x = w.node_x[n], y = w.node_y[n], z = w.node_z[n], id = t.id }
      end
    else
      out[#out + 1] = t
    end
  end
  return out
end

local function safeRoute(self, from, obj, settings, hasItem)
  local targets = prepTargets(self, obj)
  if #targets == 0 then
    return nil
  end
  local opts = {
    allow_travel = settings.allow_travel and true or false,
    allow_teleport = settings.allow_teleport and true or false,
    blocked = settings.blocked,
    has_item = hasItem or function()
      return false
    end,
    max_expansions = settings.max_expansions or 60000,
  }
  local ok, r = pcall(self.router.route, self.router, from, targets, opts)
  if not ok then
    self.log('router error: ' .. tostring(r))
    return nil
  end
  return r
end

--- First waypoint of a route that lies in the player's current space.
function Nav.waypointOf(route, space)
  if not route or not route.steps then
    return nil
  end
  local n = #route.steps
  for i, s in ipairs(route.steps) do
    if s.space == space and s.x then
      local last = (i == n)
      return {
        space = s.space,
        x = s.x,
        y = s.y,
        z = s.z,
        kind = s.kind,
        label = s.label,
        node = s.node,
        ref = s.ref, -- the door or service NPC record, checked against the game near the waypoint
        final = last and (s.kind == 'walk' or s.kind == nil),
        index = i,
        steps = n,
      }
    end
  end
  return nil
end

local function firstRouted(self, from, list, settings, hasItem, maxTries)
  local tries = 0
  for _, obj in ipairs(list) do
    if not obj.waiting and not obj.alternativeOnly and obj.targets and #obj.targets > 0 then
      tries = tries + 1
      local r = safeRoute(self, from, obj, settings, hasItem)
      if r then
        return obj, r
      end
      if tries >= maxTries then
        break
      end
    end
  end
  return nil
end

--- Best route for an objective list with the given settings; when nothing is reachable and the settings forbid
-- travel or teleport, retry once with both allowed and flag the route `relaxed`. Does not touch navigation state.
-- @return objective, route (or nil)
function Nav:routeFor(from, objectives, settings, hasItem, maxTries)
  settings = settings or {}
  local obj, route = firstRouted(self, from, objectives, settings, hasItem, maxTries or 4)
  if obj then
    return obj, route
  end
  if not (settings.allow_travel and settings.allow_teleport) then
    local relaxed = {}
    for k, v in pairs(settings) do
      relaxed[k] = v
    end
    relaxed.allow_travel, relaxed.allow_teleport = true, true
    obj, route = firstRouted(self, from, objectives, relaxed, hasItem, maxTries or 4)
    if obj then
      route.relaxed = true
      return obj, route
    end
  end
  return nil
end

--- ctx = { sig=string, objectives=array, secondary={ {group=, objectives=}, ... }, settings={allow_travel,allow_teleport}, hasItem=fn }
-- @return true when the primary route was recomputed
function Nav:update(from, ctx)
  local moved = false
  if self.lastFrom and from.space == '@ext' and self.lastFrom.space == '@ext' then
    moved = dist(from.x, from.y, 0, self.lastFrom.x, self.lastFrom.y, 0) > self.moveThreshold
  end
  local sig = table.concat({ from.space or '?', ctx.sig or '' }, '#')
  if sig == self.sig and not moved and not ctx.force then
    return false
  end
  self.sig = sig
  self.lastFrom = { space = from.space, x = from.x, y = from.y, z = from.z }
  local settings = ctx.settings or {}
  local obj, route = self:routeFor(from, ctx.objectives or {}, settings, ctx.hasItem)
  if obj and route then
    self.primary = { objective = obj, route = route, wp = Nav.waypointOf(route, from.space) }
  else
    self.primary = nil
  end
  self.secondary, self.pending = {}, {}
  for _i, spec in ipairs(ctx.secondary or {}) do
    self.pending[#self.pending + 1] = {
      group = spec.group,
      objectives = spec.objectives,
      from = self.lastFrom,
      settings = settings,
      hasItem = ctx.hasItem,
    }
  end
  self.rev = self.rev + 1
  return true
end

--- Compute at most one pending secondary route; call from a throttled tick.
function Nav:step()
  local p = table.remove(self.pending, 1)
  if not p then
    return false
  end
  local obj, route = self:routeFor(p.from, p.objectives, p.settings, p.hasItem)
  if obj then
    self.secondary[#self.secondary + 1] =
      { group = p.group, objective = obj, route = route, wp = Nav.waypointOf(route, p.from.space) }
  end
  self.rev = self.rev + 1
  return true
end

function Nav:describe(route)
  route = route or (self.primary and self.primary.route)
  if not route then
    return {}
  end
  if self.describeFn then
    local ok2, l2 = pcall(self.describeFn, route)
    if ok2 and type(l2) == 'table' then
      return l2
    end
  end
  local ok, lines = pcall(self.RouterModule.describe, route, self.names)
  if ok and type(lines) == 'table' then
    return lines
  end
  local out = {}
  for _, s in ipairs(route.steps or {}) do
    out[#out + 1] = (s.label and (s.kind .. ': ' .. s.label)) or s.kind
  end
  return out
end

return Nav
