-- Probe-based game-data locale detection (logic/locale.lua), live-name fallback in Data
local H = dofile('tests/helper.lua')
local Locale = require('scripts.wayfinder.logic.locale')
local Data = require('scripts.wayfinder.logic.data')

local NAMES = {
  en = {
    fargoth = 'Fargoth',
    arrille = 'Arrille',
    ['caius cosades'] = 'Caius Cosades',
    ['nibani maesa'] = 'Nibani Maesa',
  },
  ru = {
    fargoth = 'Фаргот',
    arrille = 'Аррилл',
    ['caius cosades'] = 'Кай Косадес',
    ['nibani maesa'] = 'Нибани Меса',
  },
  de = {
    fargoth = 'Fargoth',
    arrille = 'Arrille',
    ['caius cosades'] = 'Caius Kosades',
    ['nibani maesa'] = 'Nibani Maesa',
  },
}
local function detect(liveTable, over)
  local o = {
    available = { 'en', 'ru' },
    default = 'en',
    pref = 'auto',
    loadNames = function(l)
      return NAMES[l]
    end,
    live = function(id)
      return liveTable[id]
    end,
  }
  for k, v in pairs(over or {}) do
    o[k] = v
  end
  return Locale.detect(o)
end

local r = detect(NAMES.en)
H.eq(r.locale, 'en', 'English names -> en')
H.eq(r.reason, 'probe')
H.ok(not r.liveFallback)
r = detect(NAMES.ru)
H.eq(r.locale, 'ru', 'Russian names -> ru')
H.eq(r.reason, 'probe')
H.eq(r.scores.ru, 4)
H.eq(r.scores.en, 0)
r = detect({ fargoth = 'Zzz', arrille = 'Qqq', ['caius cosades'] = 'Www' })
H.eq(r.locale, 'en', 'garbage -> default')
H.eq(r.reason, 'default')
H.ok(r.liveFallback, 'default via garbage prefers live names')
r = detect({ fargoth = 'Fargoth' })
H.eq(r.reason, 'default', 'a single match is not enough')
H.ok(r.liveFallback)
r = detect(NAMES.ru, { gmst = 'Ìåñÿö Óòðåííåé Çâåçäû' })
H.eq(r.reason, 'mojibake', 'mojibake GMST -> warning case')
H.eq(r.locale, 'en')
H.ok(r.liveFallback)
r = detect(NAMES.ru, { gmst = 'Месяц Утренней Звезды' })
H.eq(r.locale, 'ru', 'sane Cyrillic GMST does not trigger mojibake')
r = detect(NAMES.en, { pref = 'ru' })
H.eq(r.locale, 'ru', 'explicit setting wins')
H.eq(r.reason, 'setting')
r = detect(NAMES.en, { pref = 'xx' })
H.eq(r.locale, 'en', 'unknown explicit setting falls back to probing')
-- a future locale needs no code change
r = detect(NAMES.de, { available = { 'en', 'ru', 'de' } })
H.eq(r.locale, 'de', 'third locale detected; ties with the default are resolved by distinct names')
r = detect({
  fargoth = 'Fargoth',
  arrille = 'Arrille',
  ['caius cosades'] = 'Caius Cosades',
  ['nibani maesa'] = 'Nibani Maesa',
}, { available = { 'ru', 'en' } })
H.eq(r.locale, 'en', 'order of the available list does not matter')
-- a throwing loader is tolerated
r = detect(NAMES.en, {
  loadNames = function(l)
    if l == 'ru' then
      error('missing')
    end
    return NAMES[l]
  end,
})
H.eq(r.locale, 'en', 'missing locale data tolerated')

-- live names win when the shipped locale did not match
local d = Data.new({
  require = function(_m)
    return { fargoth = 'Fargoth' }
  end,
  live = function(id)
    return id == 'fargoth' and 'Фарготъ' or nil
  end,
  preferLive = true,
})
H.eq(d:name('fargoth'), 'Фарготъ', 'live name preferred')
H.eq(d:name('nobody'), nil, 'unknown id without live name stays nil')
d.preferLive = false
H.eq(d:name('fargoth'), 'Fargoth', 'shipped name when live is not preferred')

-- the real data of the chosen locale must agree with its own probe table
local loc = os.getenv('WF_LOCALE') or 'en'
local ok, names = pcall(require, 'scripts.wayfinder.data.' .. loc .. '.names')
if ok then
  local n = 0
  for _, id in ipairs(Locale.PROBES) do
    if names[id] then
      n = n + 1
    end
  end
  H.ok(n >= 6, 'at least 6 probe ids exist in the shipped names (' .. n .. ')')
  local m = Locale.score(names, function(id)
    return names[id]
  end)
  H.eq(m, n, 'a game that reports exactly the shipped names scores every probe')
end
H.done('test_locale')
