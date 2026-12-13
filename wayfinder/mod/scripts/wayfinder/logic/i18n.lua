-- OpenMW localizes Settings with core.l10n. Read the same catalogs by code for the
-- journal and HUD, whose language can be selected independently of the engine.
local catalog = require('scripts.wayfinder.catalog')
local Compass = require('scripts.wayfinder.logic.compass')

local I = { lang = 'en', pref = 'auto', metaLocale = nil }
local tables = {}
for _, code in ipairs(require('scripts.wayfinder.data.locales').available) do
  tables[code] = catalog(code)
end
I.tables = tables

local function apply()
  local t = tables[I.lang]
  Compass.dirNames = {}
  for _, k in ipairs({ 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }) do
    Compass.dirNames[k] = t['dir_' .. k]
  end
  Compass.unitNames = {
    u = t.unit_u,
    m = t.unit_m,
    km = t.unit_km,
    ft = t.unit_ft,
    mi = t.unit_mi,
  }
end

function I.configure(pref, metaLocale)
  I.pref, I.metaLocale = pref or 'auto', metaLocale
  local lang = tables[I.pref] and I.pref or metaLocale
  if not tables[lang] then
    lang = 'en'
  end
  I.lang = lang
  apply()
  return lang
end

function I.get(key, args)
  local s = tables[I.lang][key] or tables.en[key]
  if not s then
    return key
  end
  if args then
    s = s:gsub('{(%w+)}', function(k)
      local v = args[k]
      if v == nil then
        return nil
      end
      return tostring(v)
    end)
  end
  return s
end

--- Plural form index for a count: '1' (one), '2' (few, Russian only), '5' (many/other).
local plural = {
  fr = function(n)
    return n < 2 and '1' or '5'
  end,
  ru = function(n)
    local m10, m100 = n % 10, n % 100
    if m10 == 1 and m100 ~= 11 then
      return '1'
    end
    if m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14) then
      return '2'
    end
    return '5'
  end,
}
local function standard(n)
  return n == 1 and '1' or '5'
end
function I.plural(n)
  return (plural[I.lang] or standard)(math.abs(math.floor(tonumber(n) or 0)))
end

apply()
return I
