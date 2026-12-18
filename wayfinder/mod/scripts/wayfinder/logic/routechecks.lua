-- Door availability persists across visits. Path results are local to the current
-- interior and must be confirmed while the navmesh is being built.
local Compass = require('scripts.wayfinder.logic.compass')
local Checks = {}
Checks.__index = Checks

-- providerPresent(wp): whether the NPC offering a travel service is there (true/false; nil when unknown). A
-- boatman the game has not enabled yet (Raven Rock before the colony grows) is skipped like a missing door.
-- doorDest(node): the door a door node leads to ({ node, kind, space, x, y, z }; nil when unknown), so a later
-- door of the route can be checked at its outside end while that end is loaded.
function Checks.new(doorPresent, walkable, providerPresent, doorDest)
  return setmetatable({
    doors = {},
    doorPresent = doorPresent,
    walkable = walkable,
    providerPresent = providerPresent,
    doorDest = doorDest,
  }, Checks)
end

function Checks:present(wp)
  if wp.kind == 'travel' then
    return self.providerPresent and self.providerPresent(wp)
  end
  return self.doorPresent(wp)
end

local function checksPresence(self, wp)
  return wp.kind == 'door' or (wp.kind == 'travel' and wp.ref ~= nil and self.providerPresent ~= nil)
end

local function near(wp, from)
  return wp.space == from.space
    and (from.space ~= '@ext' or Compass.dist2d(wp.x, wp.y, from.x, from.y) <= 3000)
end

-- Take a snapshot for both the active route and side queries. Pending routes
-- keep their settings even when a subsequent check changes the blocked set.
function Checks:settings(space, cfg)
  if self.space ~= space then
    self.space, self.gaveUp = space, false
    self.missing, self.partial, self.checked, self.unreachable = {}, {}, {}, {}
  end
  local blocked = {}
  for id in pairs(self.doors) do
    blocked[id] = true
  end
  for id in pairs(self.unreachable) do
    blocked[id] = true
  end
  return {
    allow_travel = cfg.allowTravel,
    allow_teleport = cfg.allowTeleport,
    blocked = next(blocked) and blocked or nil,
  }
end

function Checks.partialReachable(wp, path)
  local last = path and path[#path]
  if last and last.z and wp.z then
    return Compass.dist3d(last, wp) < 400
  end
end

local function confirmed(times, id, now, delay)
  if not times[id] then
    times[id] = now
  end
  return now - times[id] >= delay
end

-- exterior doors this close are in loaded cells (the active grid reaches a whole cell around the player)
local LOOKAHEAD = 6000

-- A later door of the route, inside a building, that leads out to an exterior door close by: when that outside
-- door is not there (the Factor's Estate has an exit for each of its three sites, and only the built one is
-- enabled), the route must not use it. Checked from outside, before the player walks in.
local function lookahead(self, route, from, now)
  if not self.doorDest or from.space ~= '@ext' or not (route and route.steps) then
    return
  end
  for _, s in ipairs(route.steps) do
    if s.kind == 'door' and s.node and s.space ~= '@ext' and not self.doors[s.node] then
      local d = self.doorDest(s.node)
      if d and d.space == '@ext' and d.x and Compass.dist2d(d.x, d.y, from.x, from.y) <= LOOKAHEAD then
        local key = 'exit:' .. s.node
        if self.doorPresent(d) == false then
          if confirmed(self.missing, key, now, 2) then
            self.missing[key], self.doors[s.node] = nil, d
            return 'missing exit ' .. s.node
          end
        else
          self.missing[key] = nil
        end
      end
    end
  end
end

-- Return a reason only when navigation needs a fresh route.
function Checks:observe(primary, from, now)
  local healed = false
  for id, door in pairs(self.doors) do
    if near(door, from) and self:present(door) then
      self.doors[id], healed = nil, true
    end
  end
  if healed then
    return 'door available again'
  end
  if not primary and next(self.unreachable) then
    self.unreachable, self.gaveUp = {}, true
    return 'no alternative to the partial path'
  end
  local exit = lookahead(self, primary and primary.route, from, now)
  if exit then
    return exit
  end
  local wp = primary and primary.wp
  if not wp or wp.final or not wp.node or not near(wp, from) then
    return
  end
  local id = wp.node
  if checksPresence(self, wp) and not self.doors[id] then
    if self:present(wp) ~= false then
      self.missing[id] = nil
    elseif confirmed(self.missing, id, now, 2) then
      self.missing[id], self.doors[id] = nil, wp
      return 'missing ' .. wp.kind .. ' ' .. id
    end
  end
  if self.gaveUp or from.space == '@ext' or self.checked[id] then
    return
  end
  local reachable = self.walkable(wp)
  if reachable then
    self.checked[id], self.partial[id] = true, nil
  elseif reachable == false and confirmed(self.partial, id, now, 3) then
    self.checked[id], self.unreachable[id] = true, true
    return 'unreachable waypoint ' .. id
  end
end

return Checks
