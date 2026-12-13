local H = dofile('tests/helper.lua')
local M = require('scripts.wayfinder.logic.measure')
local C = require('scripts.wayfinder.logic.caption')
local I = require('scripts.wayfinder.logic.i18n')
H.eq(C.fit('', '', '', 400, 16), '', 'no phantom text')
H.eq(C.fit('Balmora', 'Find Caius', '', 400, 16), 'Balmora: Find Caius', 'short')
H.eq(C.fit('', 'Wait\nfor   a day', '', 400, 16), 'Wait for a day', 'normalise breaks')
local trip = 'Échassier des marais vers Gnisis (Darvame Hléran)'
local hint = 'Parler à Capitaine Falx Carius - sujet "moral est bas"'
H.eq(C.fit(trip, hint, '', 540, 16), trip .. ': ' .. hint, 'complete French travel line')
local short = C.fit(trip, string.rep('Parler à Carius ', 5), '  [54 m]', 320, 16, 'travel')
H.ok(short:find('Gnisis', 1, true) and not short:find('(', 1, true), 'no partial provider')
for lang in pairs(I.tables) do
  I.configure(lang, lang)
  H.ok(M.width(I.get('compact_keys'), 16) <= 604, 'compact footer ' .. lang)
  local total = 20
  for _, k in ipairs({ 'active', 'finished', 'hidden', 'tracked', 'unstarted', 'here' }) do
    total = total + M.width(I.get('compact_' .. k), 16) + 28
  end
  H.ok(total <= 628, 'six filters ' .. lang)
  for _, width in ipairs({ 240, 320, 420, 570, 900 }) do
    for _, place in ipairs({ '', string.rep('Вероятное место ', 7), string.rep('Balmora ', 15) }) do
      for _, suffix in ipairs({ '  [12.4 km]', '  [' .. I.get('hud_no_route') .. ']' }) do
        for _, longHint in ipairs({
          string.rep('Дом Кая Косадеса ', 20),
          string.rep('a', 256),
          'Wait for the messenger.',
        }) do
          local line = C.fit(place, longHint, suffix, width, 16)
          H.ok(M.lines(line, width, 16) <= 2, 'bounded ' .. line)
          H.eq(line:sub(-#suffix), suffix, 'suffix')
          H.ok(not line:find('[\208\209]$') and not line:find('[\208\209]%.'), 'UTF-8 boundary')
        end
      end
    end
  end
end
H.done('test_caption')
