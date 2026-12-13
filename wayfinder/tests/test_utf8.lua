local H = dofile('tests/helper.lua')
local U = require('scripts.wayfinder.logic.utf8x')
local M = require('scripts.wayfinder.logic.measure')
H.eq(U.len('Привет'), 6, 'len cyrillic')
H.eq(U.len('abc'), 3, 'len ascii')
H.eq(U.len('Ёж ok'), 5, 'len mixed')
H.eq(U.sub('Привет', 2, 4), 'рив', 'sub')
H.eq(U.sub('Привет', -3), 'вет', 'negative')
H.eq(U.sub('abc', 5), '', 'out of range')
H.eq(U.lower('ПРИВЕТ Ёж ABC'), 'привет ёж abc', 'lower')
H.eq(U.upper('привет ёж abc'), 'ПРИВЕТ ЁЖ ABC', 'upper')
H.eq(U.lower('Éclair'), 'éclair', 'latin-1 lower')
H.eq(U.upper('Éclair ёж abc'), 'ÉCLAIR ЁЖ ABC', 'mixed alphabet upper')
H.eq(U.lower('ÉCLAIR ЁЖ ABC'), 'éclair ёж abc', 'mixed alphabet lower')
H.ok(U.contains('Силт-страйдер: Вивек', 'ВИВЕК'), 'case-insensitive search')
H.ok(not U.contains('Вивек', 'сейда'), 'no false positive')
H.ok(U.hasCyrillic('да'), 'hasCyrillic')
H.ok(not U.hasCyrillic('yes'), 'no cyrillic in ascii')
H.eq(U.encode(U.codepoint('ж')), 'ж', 'roundtrip')
-- truncation must never split a character
for w = 20, 200, 7 do
  local t, _cut =
    M.truncate('Фаргот просит вернуть ему кольцо исцеления', w, 16)
  H.eq(U.len(t) > 0, true, 'non-empty')
  H.eq(select(2, t:gsub('[\128-\191]', '')), #t - U.len(t), 'valid UTF-8 after truncation w=' .. w)
  H.ok(not t:find('[\192-\255]$'), 'no dangling lead byte')
end
local t, cut = M.truncate('Привет, мир', 40, 16)
H.eq(cut, true, 'cyrillic cut')
H.eq(t:sub(-2), '..', 'ellipsis')
-- Cyrillic is estimated wider than Latin, wrapping keeps whole words
H.ok(M.width('привет', 16) > M.width('hello!', 16), 'cyrillic wider')
H.ok(
  M.lines(string.rep('слово ', 40), 300, 16) > M.lines(string.rep('word ', 40), 300, 16),
  'cyrillic wraps earlier'
)
H.done('test_utf8')
