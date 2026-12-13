local H = dofile('tests/helper.lua')
local M = require('scripts.wayfinder.logic.measure')
H.eq(M.lines('', 200, 16), 1, 'empty = one line')
H.eq(M.lines('hello world', 400, 16), 1, 'short fits')
local per = math.floor(200 / (M.CHAR_W * 16))
H.eq(M.lines(string.rep('a', per), 200, 16), 1, 'exactly one line')
H.eq(M.lines(string.rep('a', per + 1), 200, 16), 2, 'overflow by one char wraps')
H.eq(M.lines('a\nb\nc', 400, 16), 3, 'explicit newlines')
H.eq(M.lines('word ' .. string.rep('b', per - 2), 200, 16), 2, 'word does not fit -> wraps whole word')
H.eq(M.lines(string.rep('x', per * 3), 200, 16), 3, 'long word hard-wrapped')
-- monotonic in text length and anti-monotonic in width
local prev = 0
for n = 10, 600, 25 do
  local l = M.lines(string.rep('word ', n), 300, 16)
  H.ok(l >= prev, 'monotonic text')
  prev = l
end
H.ok(
  M.lines(string.rep('word ', 100), 200, 16) >= M.lines(string.rep('word ', 100), 400, 16),
  'narrower is taller'
)
H.eq(M.height('a\nb', 400, 16), 2 * math.ceil(M.LINE_H * 16), 'height')
local t, cut = M.truncate('short', 400, 16)
H.eq(t, 'short', 'no trunc')
H.eq(cut, false, 'not cut')
t, cut = M.truncate(string.rep('n', 100), 100, 16)
H.eq(cut, true, 'cut')
H.eq(t:sub(-2), '..', 'ellipsis')
H.ok(#t <= math.floor(100 / (M.CHAR_W * 16)), 'fits')
H.done('test_measure')
