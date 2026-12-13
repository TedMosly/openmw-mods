local H = dofile('tests/helper.lua')
local PM = require('scripts.wayfinder.logic.pathmode')
local Dots = require('scripts.wayfinder.logic.dots')

-- spell mode: off until cast, fades in, stays on while active, fades out after expiry
local pm = PM.new({ fadeIn = 0.5, fadeOut = 1 })
local a, want, edge = pm:update(0.1, 'spell', false)
H.eq(a, 0, 'idle alpha')
H.eq(want, false, 'idle want')
H.eq(edge, nil, 'no edge')
H.eq(pm:state(), 'off', 'state off')
a, want, edge = pm:update(0.1, 'spell', true)
H.eq(edge, 'cast', 'cast edge')
H.eq(want, true, 'want on cast')
H.near(a, 0.2, 1e-9, 'fade in step')
H.eq(pm:state(), 'fadingIn', 'fadingIn')
a, want, edge = pm:update(0.1, 'spell', true)
H.eq(edge, nil, 'edge only once')
for _ = 1, 10 do
  a = pm:update(0.1, 'spell', true)
end
H.eq(a, 1, 'full alpha')
H.eq(pm:state(), 'on', 'on')
a, want, edge = pm:update(0.5, 'spell', false)
H.eq(edge, 'expired', 'expired edge')
H.near(a, 0.5, 1e-9, 'fading out')
H.eq(pm:state(), 'fadingOut', 'fadingOut')
for _ = 1, 10 do
  a = pm:update(0.2, 'spell', false)
end
H.eq(a, 0, 'faded')
H.eq(pm:state(), 'off', 'off again')
-- recast during fade-out resumes
pm:update(0.1, 'spell', true)
pm:update(0.3, 'spell', true)
a = pm:update(0.5, 'spell', false)
H.ok(a > 0 and a < 1, 'partial alpha when expiring mid fade-in')
-- always / off modes ignore the spell
local p2 = PM.new()
a, want = p2:update(1, 'always', false)
H.eq(want, true, 'always wants path')
H.ok(a > 0, 'always fades in')
local p3 = PM.new()
a, want, edge = p3:update(1, 'off', true)
H.eq(want, false, 'off never wants')
H.eq(a, 0, 'off alpha 0')
H.eq(edge, nil, 'off no message edge')
-- switching modes while spell active
local p4 = PM.new()
p4:update(1, 'spell', true)
a, want = p4:update(0.1, 'off', true)
H.eq(want, false, 'switch to off stops path')

-- dots: perspective
H.eq(Dots.perspective(50), nil, 'too close hidden')
H.eq(Dots.perspective(Dots.MAX_DIST + 1), nil, 'too far hidden')
local s1, al1 = Dots.perspective(200)
local s2, al2 = Dots.perspective(1500)
H.ok(s1 > s2, 'near bigger')
H.ok(al1 > al2, 'near brighter')
H.eq(al1, 1, 'near full alpha')
local _, alEdge = Dots.perspective(Dots.MIN_DIST + 10)
H.ok(alEdge < 1, 'fades in very close')
local sFar, aFar = Dots.perspective(2399)
H.ok(sFar >= 4 and aFar > 0 and aFar < 0.3, 'far dim but visible')
-- monotonic
local prev = 99
for d = 400, 2400, 100 do
  local _, al = Dots.perspective(d)
  H.ok(al <= prev, 'alpha monotonic ' .. d)
  prev = al
end
-- flow: bounded, periodic, moves towards the target (higher index)
for i = 1, 30 do
  local f = Dots.flow(i, 1.3)
  H.ok(f >= 0.3 - 1e-9 and f <= 1 + 1e-9, 'flow bounds')
end
H.near(Dots.flow(3, 0), Dots.flow(3, 1 / 0.7), 1e-9, 'flow periodic in time')
H.near(Dots.flow(3, 0), Dots.flow(10, 0), 1e-9, 'flow periodic in index')
local t0, t1 = 0.05, 0.25
local function peakPos(t)
  return (t * 0.7) * 7
end -- continuous peak position in dots
H.ok(peakPos(t1) > peakPos(t0), 'peak advances with time')
H.near(Dots.flow(peakPos(t1), t1), 1, 1e-9, 'continuous peak is brightest')
H.done('test_pathmode')
