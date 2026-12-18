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

-- the Factor's Estate has an exit for each of its three sites and only the built one is enabled: from outside,
-- a route through the house to another site's exit is dropped before the player walks in
do
  local world = require(H.dataPrefix .. 'world')
  local Router = require('scripts.wayfinder.logic.router')
  local locations = require(H.dataPrefix .. 'locations')
  -- the estate is found by its door, not by its cell name, which every language spells differently
  local door
  for node, ref in pairs(world.node_ref or {}) do
    if ref == 'ex_colony_door05c_4' then
      door = node
    end
  end
  local inside = door and world.edges[door] and world.edges[door][1]
  local estateSpace = inside and world.node_space[inside]
  local estate = estateSpace and world.space_nodes and world.space_nodes[estateSpace]
  local l = locations.get('svenja snow-song')
  H.ok(estate and l and l[1], "the Factor's Estate and Svenja are in the data")
  if estate and l and l[1] then
    local router = Router.new(world)
    local target = { space = l[1][1], x = l[1][2], y = l[1][3], z = l[1][4], id = 'svenja snow-song' }
    -- built at the third site (door node of ex_colony_door05c_4); the other two outside doors are disabled
    local built
    for _, n in ipairs(estate) do
      local e = world.edges[n]
      if e and world.node_ref[e[1]] == 'ex_colony_door05c_4' then
        built = e[1]
      end
    end
    local function doorDest(node)
      local e = world.edges[node]
      local to = e and e[1]
      return to
        and {
          node = to,
          kind = 'door',
          space = world.node_space[to],
          x = world.node_x[to],
          y = world.node_y[to],
        }
    end
    local function estateDoor(w)
      if w.space ~= '@ext' then
        return true
      end
      local ref = world.node_ref[w.node] or ''
      return not ref:find('^ex_colony_door05') or w.node == built
    end
    local ec = Checks.new(estateDoor, function()
      return true
    end, nil, doorDest)
    local outside =
      { space = '@ext', x = world.node_x[built] + 300, y = world.node_y[built], z = world.node_z[built] }
    local function viaEstate(route)
      for _, s in ipairs(route and route.steps or {}) do
        if s.space == estateSpace then
          return true
        end
      end
      return false
    end
    local route = router:route(outside, { target }, { allow_travel = false, allow_teleport = false })
    H.ok(viaEstate(route), 'the graph alone goes through the house to another exit')
    local now = 0
    for _ = 1, 4 do
      local s = ec:settings('@ext', cfg)
      route = router:route(
        outside,
        { target },
        { allow_travel = false, allow_teleport = false, blocked = s.blocked }
      )
      if not viaEstate(route) then
        break
      end
      ec:observe(
        { route = route, wp = { node = route.steps[1].node, kind = 'door', space = '@ext', x = 0, y = 0 } },
        outside,
        now
      )
      now = now + 2
      ec:observe(
        { route = route, wp = { node = route.steps[1].node, kind = 'door', space = '@ext', x = 0, y = 0 } },
        outside,
        now
      )
      now = now + 1
    end
    H.ok(not viaEstate(route), 'exits of sites not built are skipped from outside')
  end
end

H.done('test_routechecks')
