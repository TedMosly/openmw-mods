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
H.done('test_routechecks')
