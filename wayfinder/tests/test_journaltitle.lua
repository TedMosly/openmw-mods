local H = dofile('tests/helper.lua')
local T = require('scripts.wayfinder.logic.journaltitle')
local U = require('scripts.wayfinder.logic.utf8x')
local probe = 'tr_m3_oe_breadcrumbtrailjournal'
local heart = 'tr_m4_tj_heartthief'
local records = {
  [probe] = { questName = 'Тропа хлебных крошек' },
  [heart] = { questName = 'The Heart Thief of Tur Julan' },
}
H.eq(T.resolve(records, probe, 'ru'), records[probe].questName, 'existing translation')
H.eq(
  T.resolve(records, heart, 'ru'),
  'Похититель сердец из Тур Джулана',
  'RU title'
)
H.eq(T.resolve(records, heart, 'en'), records[heart].questName, 'English locale')
for _, suffix in ipairs({ '', 'a', 'b', 'c', 'd', 'e' }) do
  local id = 'tr_m3_kz_ias' .. suffix
  local name = 'The Hall of the Dwemer King'
  records[id] = { questName = name }
  H.eq(
    T.resolve(records, id, 'ru'),
    suffix == 'e' and name or 'Зал двемерского короля',
    'strict id ' .. id
  )
end
records[probe].questName = 'A Breadcrumb Trail'
H.eq(T.resolve(records, heart, 'ru'), records[heart].questName, 'English expansion on RU base')
records[probe] = nil
H.eq(T.resolve(records, heart, 'ru'), records[heart].questName, 'missing probe')
records[probe] = { questName = 'Тропа хлебных крошек' }
records[heart].questName = 'Новое название'
H.eq(T.resolve(records, heart, 'ru'), 'Новое название', 'newer translations win')
H.eq(T.resolve(records, 'missing', 'ru'), nil, 'no record')
H.ok(U.contains('Храм: С Черного Острова', 'ЧЁРНОГО'), 'ё query')
H.ok(U.contains('Чёрный', 'черный'), 'ё title')
H.ok(not U.contains('Чёрный', 'чорный'), 'no unrelated substitutions')
H.done('test_journaltitle')
