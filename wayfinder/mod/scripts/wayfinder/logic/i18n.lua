-- Runtime UI strings from Lua tables (not core.l10n): core.l10n follows OpenMW's preferred-locales setting and cannot be
-- forced, but the game data language (Russian Morrowind with an English OpenMW locale) is what decides the right language.
-- Settings-page labels still go through core.l10n (mod/l10n/Wayfinder/*.yaml): the engine renders them.
local Compass = require('scripts.wayfinder.logic.compass')

local I = { lang = 'en', pref = 'auto', metaLocale = nil }
local tables = {
  en = require('scripts.wayfinder.logic.strings_en'),
  ru = require('scripts.wayfinder.logic.strings_ru'),
  it = require('scripts.wayfinder.logic.strings_it'),
}
I.tables = tables

local function apply()
  local t = tables[I.lang]
  Compass.dirNames = {}
  for _, k in ipairs({ 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }) do Compass.dirNames[k] = t['dir_' .. k] end
  Compass.unitNames = {
    u = t.unit_u, m = t.unit_m, km = t.unit_km, ft = t.unit_ft, mi = t.unit_mi,
  }
end

--- pref: 'auto' | 'en' | 'ru' | 'it'; metaLocale: data/meta.lua locale ('ru' | 'en' | 'it' | nil).
function I.configure(pref, metaLocale)
  I.pref, I.metaLocale = pref or 'auto', metaLocale
  local lang = I.pref
  if lang ~= 'en' and lang ~= 'ru' and lang ~= 'it' then lang = metaLocale or 'en' end
  if not tables[lang] then lang = 'en' end
  I.lang = lang
  apply()
  return lang
end

function I.get(key, args)
  local s = tables[I.lang][key] or tables.en[key]
  if not s then return key end
  if args then
    s = s:gsub('{(%w+)}', function(k) local v = args[k]; if v == nil then return nil end return tostring(v) end)
  end
  return s
end

--- Plural form index for a count: '1' (one), '2' (few, Russian only), '5' (many/other).
function I.plural(n)
  n = math.abs(math.floor(tonumber(n) or 0))
  if I.lang == 'ru' then
    local m10, m100 = n % 10, n % 100
    if m10 == 1 and m100 ~= 11 then return '1' end
    if m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14) then return '2' end
    return '5'
  end
  return n == 1 and '1' or '5'
end

apply()
return I
