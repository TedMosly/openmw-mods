local H = dofile('tests/helper.lua')
local W = require('scripts.wayfinder.logic.winlayout')
local g = W.clampGeometry(nil, 1920, 1080)
H.eq(g.x, math.floor((1920 - g.w) / 2), 'centred x')
H.ok(g.w >= 640 and g.h >= 420, 'min size')
g = W.clampGeometry({ x = 5000, y = -50, w = 3000, h = 100 }, 1294, 1376)
H.eq(g.w, 1294, 'w clamped to layer')
H.eq(g.h, 420, 'h raised to min')
H.eq(g.x, 0, 'x clamped')
H.eq(g.y, 0, 'y clamped')
g = W.clampGeometry({ x = 900, y = 1000, w = 700, h = 500 }, 1294, 1376)
H.eq(g.x, 594, 'x keeps window inside')
H.eq(g.y, 876, 'y keeps window inside')
g = W.clampGeometry({ x = 10, y = 10, w = 800, h = 600 }, 500, 400)
H.ok(g.w <= 500 and g.h <= 400, 'tiny layer wins over min size')
for _, sz in ipairs({ { 640, 420 }, { 899, 700 }, { 900, 500 }, { 1294, 1376 }, { 1920, 1080 } }) do
  local w, h = sz[1], sz[2]
  local r = W.compute(w, h)
  H.eq(r.stacked, w < 900, 'stacked ' .. w)
  for _, k in ipairs({ 'title', 'tool', 'list', 'doc', 'foot' }) do
    local a = r[k]
    H.ok(
      a.x >= 0 and a.y >= 0 and a.x + a.w <= w and a.y + a.h <= h and a.w > 0 and a.h > 0,
      k .. ' inside ' .. w .. 'x' .. h
    )
  end
  local l, d = r.list, r.doc
  H.ok(l.x + l.w <= d.x or l.y + l.h <= d.y, 'list/doc do not overlap ' .. w)
  H.ok(d.y + d.h <= r.foot.y, 'doc above footer')
  H.ok(d.h >= 100 and l.h >= 100 or not r.stacked, 'usable panes')
end
H.done('test_winlayout')
