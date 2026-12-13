local H = dofile('tests/helper.lua')
local S = require('scripts.wayfinder.logic.scroll')

H.eq(S.clamp(5, 0, 3), 3, 'clamp hi')
H.eq(S.clamp(-1, 0, 3), 0, 'clamp lo')
H.eq(S.maxOffset(1000, 300), 700, 'maxOffset')
H.eq(S.maxOffset(100, 300), 0, 'maxOffset fits')
H.eq(S.clampOffset(900, 1000, 300), 700, 'clampOffset')
H.eq(S.clampOffset(-5, 1000, 300), 0, 'clampOffset lo')
H.eq(S.needsBar(300, 300, 0), false, 'fits exactly')
H.eq(S.needsBar(310, 300, 20), false, 'within slack hides bar')
H.eq(S.needsBar(400, 300, 20), true, 'needs bar')

-- thumb geometry
local t = S.thumb(1000, 250, 0, 200, 18)
H.near(t.h, 50, 1e-9, 'thumb proportional')
H.near(t.y, 0, 1e-9, 'thumb top')
H.near(t.travel, 150, 1e-9, 'travel')
t = S.thumb(1000, 250, 750, 200, 18)
H.near(t.y, 150, 1e-9, 'thumb bottom')
t = S.thumb(1000, 250, 375, 200, 18)
H.near(t.y, 75, 1e-9, 'thumb mid')
t = S.thumb(100000, 250, 0, 200, 18)
H.near(t.h, 18, 1e-9, 'min thumb')
t = S.thumb(100, 250, 0, 200, 18)
H.near(t.h, 200, 1e-9, 'no scroll: thumb fills track')
H.near(t.travel, 0, 1e-9, 'no travel')
H.near(S.offsetFromThumb(75, 1000, 250, 200, 18), 375, 1e-9, 'offsetFromThumb mid')
H.near(S.offsetFromThumb(-20, 1000, 250, 200, 18), 0, 1e-9, 'offsetFromThumb clamps lo')
H.near(S.offsetFromThumb(999, 1000, 250, 200, 18), 750, 1e-9, 'offsetFromThumb clamps hi')
for _, off in ipairs({ 0, 100, 333, 750 }) do
  local th = S.thumb(1000, 250, off, 200, 18)
  H.near(S.offsetFromThumb(th.y, 1000, 250, 200, 18), off, 1e-6, 'thumb roundtrip ' .. off)
end
H.eq(S.trackClick(5, 20, 30), -1, 'click above')
H.eq(S.trackClick(60, 20, 30), 1, 'click below')
H.eq(S.trackClick(30, 20, 30), 0, 'click on thumb')

-- uniform rows
local heights = {}
for i = 1, 100 do
  heights[i] = 20
end
local tops, total = S.layout(heights)
H.eq(total, 2000, 'total')
H.eq(tops[1], 0, 'top1')
H.eq(tops[11], 200, 'top11')
local f, l = S.visibleRange(tops, heights, 0, 100, 0)
H.eq(f, 1, 'uniform first')
H.eq(l, 5, 'uniform last (rows 1..5 cover 0..100)')
f, l = S.visibleRange(tops, heights, 50, 100, 0)
H.eq(f, 3, 'partial first')
H.eq(l, 8, 'partial last')
f, l = S.visibleRange(tops, heights, 50, 100, 40)
H.eq(f, 1, 'buffer first')
H.eq(l, 10, 'buffer last')
f, l = S.visibleRange(tops, heights, 1900, 100, 0)
H.eq(f, 96, 'bottom first')
H.eq(l, 100, 'bottom last')
f, l = S.visibleRange(tops, heights, 5000, 100, 0)
H.ok(f > l, 'past end empty')
f, l = S.visibleRange({}, {}, 0, 100, 0)
H.ok(f > l, 'no rows empty')

-- variable blocks
local hv = { 10, 100, 30, 200, 50 }
local tv, totv = S.layout(hv)
H.eq(totv, 390, 'var total')
H.eq(tv[4], 140, 'var top4')
f, l = S.visibleRange(tv, hv, 0, 5, 0)
H.eq(f, 1, 'var first')
H.eq(l, 1, 'var last small view')
f, l = S.visibleRange(tv, hv, 10, 100, 0)
H.eq(f, 2, 'var starts at block 2')
H.eq(l, 2, 'var only block 2 (110 exclusive)')
f, l = S.visibleRange(tv, hv, 105, 40, 0)
H.eq(f, 2, 'var overlap first')
H.eq(l, 4, 'var overlap last')
f, l = S.visibleRange(tv, hv, 300, 200, 0)
H.eq(f, 4, 'var tail first')
H.eq(l, 5, 'var tail last')
-- every offset: visible range must cover all intersecting blocks and nothing else (brute force)
for off = 0, 380, 7 do
  local bf, bl = nil, nil
  for i = 1, #hv do
    if tv[i] < off + 60 and tv[i] + hv[i] > off then
      bf = bf or i
      bl = i
    end
  end
  local vf, vl = S.visibleRange(tv, hv, off, 60, 0)
  H.eq(vf, bf, 'bruteforce first @' .. off)
  H.eq(vl, bl, 'bruteforce last @' .. off)
end

-- ensure visible
H.eq(S.ensureVisible(0, 100, 150, 20, 0), 70, 'scroll down to row')
H.eq(S.ensureVisible(200, 100, 150, 20, 0), 150, 'scroll up to row')
H.eq(S.ensureVisible(100, 100, 120, 20, 0), 100, 'already visible')
H.eq(S.ensureVisible(0, 100, 10, 20, 15), 0, 'margin clamps at 0')
H.eq(S.ensureVisible(50, 100, 140, 20, 10), 70, 'margin below')

-- animation
local cur, done = 0, false
for _ = 1, 60 do
  cur, done = S.animate(cur, 100, 1 / 60, 0.05)
  if done then
    break
  end
end
H.eq(done, true, 'animation settles')
H.eq(cur, 100, 'reaches target')
local c1 = S.animate(0, 100, 0.016, 0.05)
H.ok(c1 > 0 and c1 < 100, 'partial step')
local c2 = S.animate(0, 100, 0.1, 0.05)
H.ok(c2 > c1, 'longer dt moves more')
H.eq(select(2, S.animate(100, 100.2, 0.01, 0.05)), true, 'snaps when close')
-- wheel
H.eq(S.wheelTarget(100, 1, 40, 1000, 300), 60, 'wheel up')
H.eq(S.wheelTarget(100, -1, 40, 1000, 300), 140, 'wheel down')
H.eq(S.wheelTarget(10, 1, 40, 1000, 300), 0, 'wheel clamps top')
H.eq(S.wheelTarget(690, -1, 40, 1000, 300), 700, 'wheel clamps bottom')
H.done('test_scroll')
