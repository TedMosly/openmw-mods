local H = dofile('tests/helper.lua')
local Nav = require('scripts.wayfinder.logic.nav')

local obj = {
  key = 'k1',
  targets = {
    { space = '@ext', x = 1000, y = 0, z = 0, id = 'a' },
    { space = '@ext', x = 100, y = 0, z = 0, id = 'b' },
  },
}
local far = { key = 'k2', targets = { { space = 'interior', x = 0, y = 0, z = 0, id = 'c' } } }

-- fallback (no world): straight line to nearest in-space target, nil otherwise
local nav = Nav.new({})
H.eq(nav.real, false, 'fallback in use')
local from = { space = '@ext', x = 0, y = 0, z = 0 }
H.eq(nav:update(from, { sig = 's1', objectives = { obj } }), true, 'first update computes')
H.eq(nav.primary.route.target.id, 'b', 'nearest target')
H.eq(nav.primary.wp.final, true, 'final waypoint')
H.eq(nav:update(from, { sig = 's1', objectives = { obj } }), false, 'same signature: no recompute')
H.eq(
  nav:update({ space = '@ext', x = 100, y = 0, z = 0 }, { sig = 's1', objectives = { obj } }),
  false,
  'small move: no recompute'
)
H.eq(
  nav:update({ space = '@ext', x = 500, y = 0, z = 0 }, { sig = 's1', objectives = { obj } }),
  true,
  'big exterior move recomputes'
)
H.eq(
  nav:update({ space = 'interior', x = 500, y = 0, z = 0 }, { sig = 's1', objectives = { obj } }),
  true,
  'space change recomputes'
)
H.eq(nav.primary, nil, 'no route to other space in fallback')
H.eq(
  nav:update({ space = 'interior', x = 600, y = 0, z = 0 }, { sig = 's1', objectives = { obj } }),
  false,
  'interior: movement alone never recomputes'
)

-- falls through to the next objective when the first has no route
nav:update(from, { sig = 's2', objectives = { far, obj } })
H.eq(nav.primary.objective.key, 'k1', 'second objective used')

-- fake real router: multi-step routes, secondary routes, describe
local calls = 0
local FakeRouter = {}
FakeRouter.__index = FakeRouter
function FakeRouter.new(world)
  return setmetatable({ w = world }, FakeRouter)
end
function FakeRouter:route(f, targets, _opts)
  calls = calls + 1
  local t = targets[1]
  if t.space == f.space then
    return { cost = 1, target = t, steps = { { kind = 'walk', space = f.space, x = t.x, y = t.y, z = t.z } } }
  end
  return {
    cost = 5,
    target = t,
    steps = {
      { kind = 'door', space = f.space, x = 10, y = 10, z = 0, label = 'Door A', to_space = t.space },
      { kind = 'walk', space = t.space, x = t.x, y = t.y, z = t.z },
    },
  }
end
function FakeRouter.describe(r)
  return { 'go through ' .. r.steps[1].label }
end
local world = { space_nodes = { interior = { 1 } }, node_x = { 5 }, node_y = { 6 }, node_z = { 7 } }
local nav2 = Nav.new({ world = world, router = FakeRouter })
H.eq(nav2.real, true, 'real router adopted')
nav2:update(from, {
  sig = 'x',
  objectives = { far },
  secondary = { { group = 'g2', objectives = { obj } } },
  settings = { allow_travel = true },
})
H.eq(nav2.primary.wp.kind, 'door', 'door waypoint')
H.eq(nav2.primary.wp.final, false, 'door is not final')
H.eq(nav2.primary.wp.label, 'Door A', 'label')
H.eq(nav2:describe()[1], 'go through Door A', 'describe via router')
H.eq(#nav2.secondary, 0, 'secondary lazy')
nav2:step()
H.eq(#nav2.secondary, 1, 'secondary computed on step')
H.eq(nav2.secondary[1].group, 'g2', 'secondary group')
H.eq(nav2:step(), false, 'nothing pending')
-- space_only goto target substituted from world nodes
local nav3 = Nav.new({ world = world, router = FakeRouter })
nav3:update(from, {
  sig = 'y',
  objectives = { { key = 'g', targets = { { space = 'interior', space_only = true, id = 'interior' } } } },
})
H.eq(nav3.primary.route.target.x, 5, 'space_only substituted')
-- router that throws -> no crash
local Bad = {
  new = function()
    return {
      route = function()
        error('boom')
      end,
    }
  end,
  describe = function()
    error('x')
  end,
}
local nav4 = Nav.new({ world = world, router = Bad, log = function() end })
nav4:update(from, { sig = 'z', objectives = { obj } })
H.eq(nav4.primary, nil, 'router error tolerated')
H.eq(#nav4:describe({ steps = { { kind = 'walk' } } }), 1, 'describe fallback')
-- relaxed retry: route only exists with travel/teleport allowed
local Gate = {}
Gate.__index = Gate
function Gate.new()
  return setmetatable({}, Gate)
end
function Gate:route(f, targets, opts)
  if not (opts.allow_travel and opts.allow_teleport) then
    return nil
  end
  return {
    cost = 3,
    target = targets[1],
    steps = { { kind = 'teleport', space = f.space, x = 1, y = 1, z = 0, label = 'Almsivi' } },
  }
end
function Gate.describe()
  return { 'x' }
end
local nav5 = Nav.new({ world = world, router = Gate })
nav5:update(
  from,
  { sig = 'r', objectives = { obj }, settings = { allow_travel = true, allow_teleport = false } }
)
H.ok(nav5.primary, 'relaxed retry finds a route')
H.eq(nav5.primary.route.relaxed, true, 'route flagged relaxed')
local _o5, r5 = nav5:routeFor(from, { obj }, { allow_travel = true, allow_teleport = true })
H.eq(r5.relaxed, nil, 'not relaxed when settings allow it')
local nav6 = Nav.new({ world = world, router = Bad, log = function() end })
H.eq(nav6:routeFor(from, { obj }, {}), nil, 'no route even when relaxed')
H.done('test_nav')
