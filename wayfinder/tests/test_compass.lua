local H = dofile('tests/helper.lua')
local C = require('scripts.wayfinder.logic.compass')
local P = require('scripts.wayfinder.logic.path')
local T = require('scripts.wayfinder.logic.text')
local pi = math.pi

H.near(C.norm(3 * pi), pi, 1e-9, 'norm 3pi')
H.near(C.norm(-3 * pi / 2), pi / 2, 1e-9, 'norm -3pi/2')
H.near(C.bearing(0, 0, 0, 10), 0, 1e-9, 'north')
H.near(C.bearing(0, 0, 10, 0), pi / 2, 1e-9, 'east')
H.near(C.bearing(0, 0, 0, -10), pi, 1e-9, 'south')
H.near(C.bearing(0, 0, -10, 0), -pi / 2, 1e-9, 'west')
H.near(C.yawOfVector(1, 0), pi / 2, 1e-9, 'yaw east')

-- placement
local x, off, a = C.place(0, pi, 600)
H.near(x, 300, 1e-9, 'center')
H.eq(off, false, 'center not off')
H.eq(a, 1, 'alpha 1')
x = C.place(pi / 4, pi, 600)
H.near(x, 450, 1e-9, 'quarter right')
x = C.place(-pi / 2, pi, 600)
H.near(x, 0, 1e-9, 'left edge exactly')
x, off, a = C.place(2, pi, 600)
H.near(x, 600, 1e-9, 'pinned right')
H.eq(off, true, 'offscreen')
H.ok(a < 1, 'reduced alpha')
x, off = C.place(-2.5, pi, 600)
H.near(x, 0, 1e-9, 'pinned left')
H.eq(off, true, 'offscreen L')
-- behind: rel = pi pins to the right (positive)
x = C.place(pi, pi, 600)
H.near(x, 600, 1e-9, 'behind pinned')

-- ticks: facing north, 180 span, 15 deg step -> -90..90 inclusive = 13 ticks
local t = C.ticks(0, pi, 600, 15)
H.eq(#t, 13, 'tick count N')
local foundN
for _, k in ipairs(t) do
  if k.label == 'N' then
    foundN = k
  end
end
H.near(foundN.x, 300, 1e-9, 'N at centre')
t = C.ticks(pi / 2, pi, 600, 15) -- facing east
local labels = {}
for _, k in ipairs(t) do
  if k.label then
    labels[k.label] = k.x
  end
end
H.near(labels.E, 300, 1e-6, 'E at centre when facing east')
H.near(labels.N, 0, 1e-6, 'N at left edge when facing east')
H.near(labels.S, 600, 1e-6, 'S at right edge when facing east')
H.ok(labels.NE ~= nil, 'NE visible facing east')

-- vertical
H.eq(C.vertical(300, 100), 'up', 'up')
H.eq(C.vertical(-300, 100), 'down', 'down')
H.eq(C.vertical(100, 100), nil, 'small dz')
H.eq(C.vertical(300, 5000), nil, 'high but far')

-- distance
H.eq(C.formatDistance(700, 'meters'), '10 m', 'meters')
H.eq(C.formatDistance(70000, 'meters'), '1.0 km', 'km')
H.eq(C.formatDistance(70, 'feet'), '3 ft', 'feet')
H.eq(C.formatDistance(350, 'units'), '350 u', 'units')
H.eq(C.formatDistance(-5, 'meters'), '0 m', 'neg')
H.near(C.edgeFade(0, 600), 0, 1e-9, 'fade edge')
H.near(C.edgeFade(300, 600), 1, 1e-9, 'fade centre')

-- path resampling
local pts = { { x = 0, y = 0, z = 0 }, { x = 1000, y = 0, z = 0 }, { x = 1000, y = 1000, z = 0 } }
local d = P.resample(pts, 150, 30, 100)
H.eq(#d, 13, 'dots count')
H.near(d[1].x, 100, 1e-9, 'first dot offset')
H.near(d[7].x, 1000, 1e-6, 'corner dot')
H.near(d[8].y, 150, 1e-6, 'after corner')
H.eq(#P.resample(pts, 10, 5, 0), 5, 'max dots')
H.eq(#P.resample({ pts[1] }, 10, 5), 0, 'single point')

-- text
H.eq(
  T.stripMarkup('Speak to @Caius Cosades# in @Balmora#.'),
  'Speak to Caius Cosades in Balmora.',
  'strip topics'
)
H.eq(T.stripMarkup('a@@b'), 'ab', 'stray at')
H.eq(T.stripMarkup(nil), '', 'nil')
H.eq(T.humanize('ms_fargothring'), 'Ms fargothring', 'humanize')
H.done('test_compass')
