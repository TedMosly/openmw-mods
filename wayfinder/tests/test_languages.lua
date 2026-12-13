-- Exercise the shared LOAD / PLAYER detector with each edition's real data.
local H = dofile('tests/helper.lua')
local Locale = require('scripts.wayfinder.logic.locale')
local registry = require('scripts.wayfinder.data.locales')
local I = require('scripts.wayfinder.logic.i18n')
local Data = require('scripts.wayfinder.logic.data')
local U = require('scripts.wayfinder.logic.utf8x')
local Space = require('scripts.wayfinder.logic.space')
local Categories = require('scripts.wayfinder.logic.categories')

local options = Locale.items(registry.interface)
H.eq(options[1], 'auto')
for i, code in ipairs(registry.interface) do
  H.eq(options[i + 1], code)
  H.eq(I.configure('auto', code), code)
  for _, lang in ipairs(registry.interface) do
    H.eq(I.get(lang), I.tables.en[lang], code .. ' option ' .. lang)
    if code ~= 'en' then
      H.eq(rawget(I.tables[code], lang), nil, 'shared label ' .. lang)
    end
  end
  for key in pairs(I.tables.en) do
    H.ok(I.tables[code][key], code .. ' key ' .. key)
  end
end

local cases = {
  de = {
    month = 'Morgenstern',
    new = 'Neues Spiel',
    close = 'Schließen',
    guide = 'Wegweiser',
    ring = 'Ring',
    item = 'Gravierter Ring der Heilung',
    zero = '5',
    other = 'fr',
    caius = 'Caius Cosades zu Hause in Balmora Bericht erstatten.',
    yes = 'Ja. > Ja',
    path = 'Weiter > Weiter > Weiter',
    category = 'Haus Redoran: Test',
  },
  fr = {
    month = 'primétoile',
    new = 'Nouvelle partie',
    close = 'Fermer',
    guide = 'Guide de voyage',
    ring = 'anneau',
    item = 'Anneau gravé de Guérison',
    zero = '1',
    other = 'de',
    caius = 'Faire son rapport à Caïus Cosadès chez lui à Balmora.',
    yes = 'Oui. > Oui.',
    path = 'Continuez. > Poursuivez. > Poursuivez.',
    category = 'Maison Rédoran : Test',
  },
}
local function checkData(code, t)
  local gmst = { sNewGame = t.new, sClose = t.close, sMonthMorningstar = t.month }
  local function read(key)
    return gmst[key]
  end
  local data = Data.new({ prefix = Locale.prefix(code) })
  local names = data:load('names')
  local function live(id)
    return names[id]
  end
  H.eq(Locale.choose(registry, 'auto', read, live).reason, 'gmst-' .. code)
  H.eq(
    Locale.choose(registry, 'auto', function()
      error('GMST unavailable')
    end, live).locale,
    code
  )
  H.eq(Locale.choose(registry, t.other, read, live).locale, t.other)
  H.eq(data:name('ring_keley'), t.item)
  local ring = data:quest('ms_fargothring').stages[10].objectives[1]
  H.eq(ring.topic, t.ring)
  H.ok(ring.hint:find(t.item, 1, true))
  H.ok(ring.hint:find(ring.choice, 1, true))
  local report
  for _, objective in ipairs(data:quest('a1_1_findspymaster').stages[5].objectives) do
    if objective.src == 'override' then
      report = objective
    end
  end
  H.eq(report.hint, t.caius)
  H.eq(report.choice, t.yes)
  H.eq(data:quest('hr_madmilk').start.objectives[1].choice, false, 'merged prompt')
  H.eq(data:quest('ic29_crusher').start.objectives[1].choice, t.path, 'ordered choices')
  H.eq(next(data.errors), nil)
end
for code, t in pairs(cases) do
  H.eq(I.configure('auto', code), code)
  H.eq(I.get('btn_close'), t.close)
  H.eq(I.get('guide_spell_name'), t.guide)
  H.eq(I.plural(0), t.zero)
  H.eq(I.plural(1), '1')
  H.eq(I.plural(2), '5')
  H.eq(Categories.stripPrefix(t.category, 'houses', 'Houses'), 'Test')
  H.eq(Space.looksLikeMojibake(t.item), false)
  if registry.sources[code] then
    checkData(code, t)
  else
    H.ok(H.mainland, 'Base must include ' .. code .. ' quest data')
    H.eq(
      Locale.detect({ available = registry.available, ids = {}, pref = code }).locale,
      'en',
      'missing data falls back'
    )
  end
end
H.ok(U.contains('Caïus Cosadès', 'CAIUS COSADES'))
H.ok(U.contains('Cœur d’Œuf', "coeur d'oeuf"))
H.ok(U.contains('Große Händlergilde', 'GROSSE HANDLER'))
H.eq(U.lower('MÜNZE ŒIL'), 'münze œil', 'case mapping preserves accents')
H.eq(Space.looksLikeMojibake('Coeurébène, délégation argonienne'), false)
H.done('test_languages')
