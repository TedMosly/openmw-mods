local H = dofile('tests/helper.lua')
local Checks = require('scripts.wayfinder.logic.routechecks')
local present, reachable = false, nil
local c = Checks.new(function()
  return present
end, function()
  return reachable
end)
local cfg = { allowTravel = false, allowTeleport = true }
local from = { space = 'tower', x = 12, y = 34, z = 0 }
local wp = { node = 9, kind = 'door', space = 'tower', x = 12, y = 34, z = 1024 }
local primary = { wp = wp }
local function settings()
  return c:settings(from.space, cfg)
end
H.eq(settings().blocked, nil)
H.eq(c:observe(primary, from, 0), nil, 'first door check')
H.ok(c:observe(primary, from, 2), 'confirmed missing')
local preview = settings()
H.ok(preview.blocked[9], 'preview skips blocked door')
H.ok(not preview.allow_travel and preview.allow_teleport, 'preview respects preferences')
present = true
H.ok(c:observe(nil, from, 3), 'heals without route')
H.eq(settings().blocked, nil)
H.ok(preview.blocked[9], 'pending route keeps its snapshot')
H.eq(Checks.partialReachable(wp, {}), nil, 'empty path inconclusive')
H.eq(Checks.partialReachable(wp, { wp }), true, 'close to target')
reachable = Checks.partialReachable(wp, { from })
H.eq(reachable, false, 'directly below the target')
H.eq(c:observe(primary, from, 4), nil, 'await navmesh')
H.eq(c:observe(primary, from, 6), nil, 'wait full three seconds')
H.ok(c:observe(primary, from, 7), 'confirmed unreachable')
H.ok(settings().blocked[9])
H.ok(c:observe(nil, from, 8), 'no alternative, allow levitation')
H.eq(settings().blocked, nil)
c:settings('next', cfg)
settings()
c:observe(primary, from, 10)
c:observe(primary, from, 13)
H.ok(settings().blocked[9], 'retry on next visit')
H.eq(c:settings('next', cfg).blocked, nil, 'new space clears path evidence')
-- a travel service whose NPC is not there (a boatman not enabled yet) is skipped like a missing door
do
  local boatman = false
  local tc = Checks.new(function()
    return true
  end, function()
    return true
  end, function(w)
    return w.ref == 'veresa alver' and boatman
  end)
  local ext = { space = '@ext', x = 0, y = 0, z = 0 }
  local boat =
    { wp = { node = 42, kind = 'travel', ref = 'veresa alver', space = '@ext', x = 100, y = 0, z = 0 } }
  tc:settings('@ext', cfg)
  H.eq(tc:observe(boat, ext, 0), nil, 'first service check')
  H.ok(tc:observe(boat, ext, 2), 'confirmed missing boatman')
  H.ok(tc:settings('@ext', cfg).blocked[42], 'route skips the missing service')
  boatman = true
  H.ok(tc:observe(nil, ext, 3), 'boatman enabled: service usable again')
  H.eq(tc:settings('@ext', cfg).blocked, nil)
  local unknown = Checks.new(function()
    return true
  end, function()
    return true
  end)
  unknown:settings('@ext', cfg)
  unknown:observe(boat, ext, 0)
  H.eq(unknown:observe(boat, ext, 5), nil, 'no provider check: services are never blocked')
end

-- the waypoint taken from a route keeps the service NPC, so the check above can run in the game
do
  local Nav = require('scripts.wayfinder.logic.nav')
  local routeWp = Nav.waypointOf({
    steps = {
      { kind = 'travel', space = '@ext', x = 1, y = 2, z = 3, node = 7, ref = 'veresa alver' },
      { kind = 'walk', space = 'fort frostmoth', x = 0, y = 0, z = 0 },
    },
  }, '@ext')
  H.eq(routeWp and routeWp.ref, 'veresa alver', 'waypoint keeps the provider record')
  H.eq(routeWp and routeWp.kind, 'travel', 'waypoint keeps its kind')
end

H.done('test_routechecks')
