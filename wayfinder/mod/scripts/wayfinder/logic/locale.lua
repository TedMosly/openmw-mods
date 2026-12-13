-- Content language is independent of OpenMW's preferred UI language.
-- Prefer distinctive game settings, then compare live record names.
local Space = require('scripts.wayfinder.logic.space')

local M = {}

--- Record ids present (with a locale-specific name) in every names.lua; the live record name is read by the caller.
M.PROBES = {
  'fargoth',
  'arrille',
  'caius cosades',
  'nibani maesa',
  'divayth fyr',
  'ring_keley',
  'p_restore_health_b',
  'dagoth_ur',
  'sellus gravius',
  'ancestor_ghost',
  'drarayne thelas',
  'mudcrab',
  'guar',
  'cliff racer',
}

--- Module prefix of the data of one locale (data/<locale>/<module>.lua).
function M.prefix(locale)
  return 'scripts.wayfinder.data.' .. tostring(locale) .. '.'
end

---@return integer matches Probe IDs whose live names match
---@return integer probed Probe IDs with live names
function M.score(names, live, ids)
  local m, p = 0, 0
  for _, id in ipairs(ids or M.PROBES) do
    local lv = live(id)
    if type(lv) == 'string' and lv ~= '' then
      p = p + 1
      if names and names[id] == lv then
        m = m + 1
      end
    end
  end
  return m, p
end

-- Identical proper names are common across editions. Check distinctive game
-- settings before reading the larger name tables, in both LOAD and PLAYER.
local markers = {
  de = { sMonthMorningstar = 'Morgenstern', sNewGame = 'Neues Spiel', sClose = 'Schließen' },
  fr = { sMonthMorningstar = 'primétoile', sNewGame = 'Nouvelle partie', sClose = 'Fermer' },
  ru = {
    sMonthMorningstar = 'Месяц Утренней Звезды',
    sNewGame = 'Новая',
    sClose = { ['Закр'] = true, ['Закрыть'] = true },
  },
  it = {
    sMonthFrostfall = 'Gelata',
    sCancel = 'Annulla',
    sClose = 'Chiudi',
    sYes = { ['Sì'] = true, Si = true },
  },
}

function M.items(available)
  local items = { 'auto' }
  for _, code in ipairs(available) do
    items[#items + 1] = code
  end
  return items
end

local function settingsLocale(available, get)
  if not get then
    return
  end
  local best, high = nil, 0
  for _, code in ipairs(available) do
    local score = 0
    for key, expected in pairs(markers[code] or {}) do
      local ok, value = pcall(get, key)
      if ok and (value == expected or type(expected) == 'table' and expected[value]) then
        score = score + 1
      end
    end
    if score > high then
      best, high = code, score
    elseif score == high then
      best = nil
    end
  end
  return best
end

---@class WayfinderLocale
---@field locale string
---@field reason string
---@field scores table<string, integer>
---@field probed integer
---@field liveFallback boolean
---@field gmst string

---@return WayfinderLocale
function M.choose(locales, pref, getGMST, live)
  local ok, text = pcall(getGMST, 'sMonthMorningstar')
  local gmst = ok and type(text) == 'string' and text or ''
  local result = M.detect({
    available = locales.available,
    default = locales.default,
    pref = pref,
    gmst = gmst,
    getGMST = getGMST,
    live = live,
    loadNames = function(code)
      return require(M.prefix(code) .. 'names')
    end,
  })
  result.gmst = gmst
  return result
end

function M.detect(o)
  local avail, default = o.available or { 'en' }, o.default or 'en'
  local function selected(code, reason)
    local ok, meta = pcall(require, M.prefix(code) .. 'meta')
    return {
      locale = code,
      reason = reason,
      scores = {},
      probed = 0,
      liveFallback = ok and meta.fallback ~= nil,
    }
  end
  for _, code in ipairs(avail) do
    if o.pref == code then
      return selected(code, 'setting')
    end
  end
  if o.gmst and Space.looksLikeMojibake(o.gmst) then
    return { locale = default, reason = 'mojibake', scores = {}, probed = 0, liveFallback = true }
  end
  local detected = settingsLocale(avail, o.getGMST)
  if detected then
    return selected(detected, 'gmst-' .. detected)
  end
  local scores, best, bestN, probed = {}, nil, 0, 0
  for _, l in ipairs(avail) do
    local ok, names = pcall(o.loadNames, l)
    local n, p = M.score(ok and names or nil, o.live, o.ids)
    scores[l] = n
    probed = math.max(probed, p)
    if n > bestN or (n == bestN and n > 0 and l == default) then
      best, bestN = l, n
    end
  end
  if best and bestN >= 2 then
    return { locale = best, reason = 'probe', scores = scores, probed = probed, liveFallback = false }
  end
  return { locale = default, reason = 'default', scores = scores, probed = probed, liveFallback = true }
end

return M
