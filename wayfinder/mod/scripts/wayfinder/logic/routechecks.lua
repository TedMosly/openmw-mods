-- Door availability persists across visits. Path results are local to the current
-- interior and must be confirmed while the navmesh is being built.
local Compass = require('scripts.wayfinder.logic.compass')
local Checks = {}
Checks.__index = Checks

-- providerPresent(wp): whether the NPC offering a travel service is there (true/false; nil when unknown). A
-- boatman the game has not enabled yet (Raven Rock before the colony grows) is skipped like a missing door.
function Checks.new(doorPresent, walkable, providerPresent)
  return setmetatable(
    { doors = {}, doorPresent = doorPresent, walkable = walkable, providerPresent = providerPresent },
    Checks
  )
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
