-- i18n: key parity, substitution, language selection, localised route lines, space keys, encoding heuristic, prefix stripping
local H = dofile('tests/helper.lua')
local I18n = require('scripts.wayfinder.logic.i18n')
local RouteText = require('scripts.wayfinder.logic.routetext')
local Space = require('scripts.wayfinder.logic.space')
local Cats = require('scripts.wayfinder.logic.categories')
local Declutter = require('scripts.wayfinder.logic.declutter')
local Compass = require('scripts.wayfinder.logic.compass')
local U = require('scripts.wayfinder.logic.utf8x')

-- key parity between languages and with the yaml files
local en, ru = I18n.tables.en, I18n.tables.ru
local n = 0
for k in pairs(en) do n = n + 1; H.ok(ru[k] ~= nil, 'ru has key ' .. k) end
for k in pairs(ru) do H.ok(en[k] ~= nil, 'en has key ' .. k) end
H.ok(n > 150, 'string tables are populated')
local function yamlKeys(path)
  local keys, c = {}, 0
  for line in io.lines(path) do local k = line:match('^([%w_]+):') if k then keys[k] = true; c = c + 1 end end
  return keys, c
end
local ey, ec = yamlKeys('mod/l10n/Wayfinder/en.yaml'); local ry, rc = yamlKeys('mod/l10n/Wayfinder/ru.yaml')
H.eq(ec, rc, 'en.yaml and ru.yaml have the same number of keys')
for k in pairs(ey) do H.ok(ry[k], 'ru.yaml has ' .. k); H.ok(en[k] ~= nil, 'strings_en has ' .. k) end
-- placeholders must match
for k, v in pairs(en) do
  local a, b = {}, {}
  for p in v:gmatch('{(%w+)}') do a[p] = true end
  for p in ru[k]:gmatch('{(%w+)}') do b[p] = true end
  for p in pairs(a) do H.ok(b[p] or k:match('^rt_door') or k == 'hint_get_for' or k == 'rt_travel_plain', 'ru ' .. k .. ' keeps {' .. p .. '}') end
end

-- selection
H.eq(I18n.configure('auto', 'ru'), 'ru', 'auto follows data locale'); H.eq(I18n.get('btn_close'), 'Закрыть', 'ru string')
H.eq(I18n.configure('en', 'ru'), 'en', 'explicit English beats ru data'); H.eq(I18n.get('btn_close'), 'Close', 'en string')
H.eq(I18n.configure('ru', 'en'), 'ru', 'explicit Russian beats en data')
H.eq(I18n.configure('auto', nil), 'en', 'auto without meta -> en'); H.eq(I18n.configure('auto', 'xx'), 'en', 'unknown locale -> en')
H.eq(I18n.get('no_such_key'), 'no_such_key', 'missing key returns key')
I18n.configure('ru', 'ru')
H.eq(I18n.get('hint_kill_progress', { name = 'Крыса', have = 1, need = 3 }), 'Убить: Крыса (1/3).', 'ru kill progress')
H.eq(I18n.get('hint_gold', { need = 200, have = 5 }), 'Нужно золота: 200 (есть: 5).', 'ru gold')
H.eq(Compass.formatDistance(700, 'meters'), '10 м', 'ru metres'); H.eq(Compass.formatDistance(700 * 4, 'feet'), '131 фт', 'ru feet')
I18n.configure('en', 'en'); H.eq(Compass.formatDistance(700, 'meters'), '10 m', 'en metres')

-- route text
local world = { edges = { [5] = { 9, 10, 'travel', 8, 4, 'travel' } }, node_service = { [5] = 'strider' },
  edge_to_name = { [5] = { 'Вивек', 'Сейда Нин' } } }
local route = { steps = {
  { kind = 'door', label = 'Сейда Нин', to_space = '@ext' },
  { kind = 'door', label = 'Гильдия бойцов', to_space = 'x', lock = { level = 30, key = 'k1' } },
  { kind = 'travel', node = 5, to_node = 8, label = 'Силт-страйдер до Сейда Нин', node_label = 'Силт-страйдер (Дарвейм Хлеран)' },
  { kind = 'teleport', label = 'Телепорт: Балмора', requires = 'item1' },
  { kind = 'walk', id = 'guard', target = true },
} }
I18n.configure('ru', 'ru')
local function chestLine(label)
  local step = { kind = 'door', ref = 'tr_m2_mothrivra_mimic', label = label, to_space = 'tel mothrivra, prison' }
  return RouteText.describe({ steps = { step } }, { tr = I18n.get })[1]
end
H.eq(chestLine('Тюрьма'), 'Откройте сундук (Тюрьма)', 'ru scripted chest')
local L = RouteText.describe(route, { world = world, names = { guard = 'Королевский стражник', k1 = 'Ключ' }, tr = I18n.get })
H.eq(L[1], 'Дверь наружу: Сейда Нин', 'ru leave door'); H.eq(L[2], 'Дверь: Гильдия бойцов (заперто, уровень 30, ключ: Ключ)', 'ru locked door')
H.eq(L[3], 'Силт-страйдер: Сейда Нин (Дарвейм Хлеран)', 'ru travel with node_service/edge_to_name'); H.eq(L[5], 'Цель: Королевский стражник', 'ru target')
H.ok(L[4]:find('Телепорт'), 'ru teleport')
I18n.configure('en', 'en')
H.eq(chestLine('Prison'), 'Open the chest (Prison)', 'en scripted chest')
local en2 = RouteText.describe({ steps = {
  { kind = 'travel', node = 7, to_node = 8, label = 'Gondola to Vivec, Arena', node_label = 'Gondola (Dalse Adren)' },
  { kind = 'door', label = 'Balmora', to_space = '@ext' }, { kind = 'walk', id = 'x', target = true } } },
  { world = { edges = {} }, names = { x = 'Fargoth' }, tr = I18n.get })
H.eq(en2[1], 'Take the Gondola to Vivec, Arena (Dalse Adren)', 'en travel without node_service falls back to label parsing')
H.eq(en2[2], 'Leave through Door to Balmora', 'en leave door'); H.eq(en2[3], 'Go to Fargoth', 'en target')

-- space keys
local w2 = { space_alias = { ['Сейда Нин, Таможня'] = 'seyda neen, census and excise office' }, spaces = { ['seyda neen, census and excise office'] = {} } }
H.eq(Space.of({ isExterior = true, name = 'x' }, w2), '@ext', 'exterior'); H.eq(Space.of({ isExterior = false, name = 'Сейда Нин, Таможня' }, w2), 'seyda neen, census and excise office', 'alias lookup')
H.eq(Space.of({ isExterior = false, name = 'Seyda Neen, Census and Excise Office' }, {}), 'seyda neen, census and excise office', 'no alias -> lower')
H.eq(Space.of({ isExterior = false, name = 'Тест Дом' }, {}), 'тест дом', 'cyrillic fallback lowercases')
H.eq(Space.mismatch({ isExterior = false, name = 'Сейда Нин, Таможня' }, w2, { locale = 'ru', encoding = 'win1251' }), nil, 'matching russian cell is fine')
H.eq(Space.mismatch({ isExterior = false, name = '\195\145\195\165\195\185\195\164\195\160 \195\141\195\184\195\173' }, w2, { locale = 'ru', encoding = 'win1251' }), 'mojibake', 'cp1252-decoded cp1251 detected')
H.eq(Space.mismatch({ isExterior = false, name = 'Arrille\'s Tradehouse' }, w2, { locale = 'ru', encoding = 'win1251' }), 'locale', 'english cell with ru data')
H.eq(Space.mismatch({ isExterior = false, name = 'Arrille\'s Tradehouse' }, w2, { locale = 'en' }), nil, 'english data: unknown mod cell is not an error')
H.eq(Space.mismatch({ isExterior = true, name = '' }, w2, { locale = 'ru', encoding = 'win1251' }), nil, 'exterior never warns')

-- category prefix stripping
H.eq(Cats.stripPrefix('Fighters Guild: Exterminator', 'fighters', 'Fighters Guild'), 'Exterminator', 'strip EN prefix')
H.eq(Cats.stripPrefix('Гильдия бойцов: Истребитель', 'fighters', 'Гильдия бойцов'), 'Истребитель', 'strip RU prefix equal to header')
H.eq(Cats.stripPrefix('Гильдия бойцов: Истребитель', 'fighters', 'Another'), 'Истребитель', 'strip RU prefix via NAME_PREFIX')
H.eq(Cats.stripPrefix('Fighters Guild: X', 'mages', 'Mages Guild'), 'Fighters Guild: X', 'different category kept')
H.eq(Cats.stripPrefix('No prefix here', 'misc', 'Misc'), 'No prefix here', 'no prefix')
H.eq(Cats.classify('fg_ratHunt', 'Крысы'), 'fighters', 'id prefix classification is language independent')

-- declutter rows: waiting parent -> actionable prerequisite above, highlighted
local rows = Declutter.group({ { derived = true, hint = 'kill', key = 'k', targets = { 1 } }, { hint = 'talk', key = 'p', waiting = true, targets = { 1 } } }).rows
H.eq(rows[1].o.key, 'k', 'prerequisite first'); H.eq(rows[1].role, 'primary', 'prerequisite is the current step'); H.eq(rows[2].role, 'then', 'parent follows')
rows = Declutter.group({ { hint = 'pay', key = 'p', targets = { 1 } }, { derived = true, hint = 'gold', key = 'g', targets = {} } }).rows
H.eq(rows[1].o.key, 'p', 'non-waiting parent stays first')
-- russian search
H.ok(U.contains('Гильдия бойцов: Истребитель', 'истреб'), 'search lower in Cyrillic'); H.ok(U.contains('Гильдия', 'ГИЛЬ'), 'search upper in Cyrillic')
local Text = require('scripts.wayfinder.logic.text')
H.eq(Text.safe('A → B — «C» ×3 …'), 'A > B - "C" x3 ...', 'glyphs missing from the game fonts are replaced')
H.eq(Text.safe('Привет'), 'Привет', 'plain cyrillic untouched'); H.eq(Text.safe('plain'), 'plain', 'ascii untouched')
H.done('test_i18n')
