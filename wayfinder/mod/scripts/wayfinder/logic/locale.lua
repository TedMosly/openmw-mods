-- Game-data locale detection (pure Lua, no engine access): the data language is read from the GAME, not from OpenMW's UI
-- locale. Each shipped locale carries names.lua (lowercase record id -> display name); the live engine name of a few probe
-- records is compared with every locale's entry and the locale with the most matches wins. Works for any future locale.
local Space = require('scripts.wayfinder.logic.space')

local M = {}

--- Record ids present (with a locale-specific name) in every names.lua; the live record name is read by the caller.
M.PROBES = { 'fargoth', 'arrille', 'caius cosades', 'nibani maesa', 'divayth fyr', 'ring_keley', 'p_restore_health_b',
  'dagoth_ur', 'sellus gravius', 'ancestor_ghost', 'drarayne thelas', 'mudcrab', 'guar', 'cliff racer' }

--- Module prefix of the data of one locale (data/<locale>/<module>.lua).
function M.prefix(locale) return 'scripts.wayfinder.data.' .. tostring(locale) .. '.' end

--- @return matches, probed  number of probe ids whose live name equals names[id], and how many had a live name
function M.score(names, live, ids)
  local m, p = 0, 0
  for _, id in ipairs(ids or M.PROBES) do
    local lv = live(id)
    if type(lv) == 'string' and lv ~= '' then
      p = p + 1
      if names and names[id] == lv then m = m + 1 end
    end
  end
  return m, p
end

--- o = { available = {...}, default = 'en', pref = 'auto'|locale, loadNames = function(locale) -> table|nil,
---       live = function(id) -> string|nil, gmst = string|nil, ids = {...}? }
--- @return { locale, reason = 'setting'|'probe'|'default'|'mojibake', scores = {[loc]=n}, probed, liveFallback }
function M.detect(o)
  local avail, default = o.available or { 'en' }, o.default or 'en'
  local function has(l) for _, a in ipairs(avail) do if a == l then return true end end end
  if o.pref and o.pref ~= 'auto' and has(o.pref) then
    return { locale = o.pref, reason = 'setting', scores = {}, probed = 0, liveFallback = (o.pref == 'it') }
  end
  if o.gmst and Space.looksLikeMojibake(o.gmst) then
    return { locale = default, reason = 'mojibake', scores = {}, probed = 0, liveFallback = true }
  end
  -- Italian game: same record names as the English one (the probe ties), so it is recognised from game settings.
  if o.italian and has('it') then
    return { locale = 'it', reason = 'gmst-it', scores = {}, probed = 0, liveFallback = true }
  end
  local scores, best, bestN, probed = {}, nil, 0, 0
  for _, l in ipairs(avail) do
    local ok, names = pcall(o.loadNames, l)
    local n, p = M.score(ok and names or nil, o.live, o.ids)
    scores[l] = n; probed = math.max(probed, p)
    if n > bestN or (n == bestN and n > 0 and l == default) then best, bestN = l, n end
  end
  if best and bestN >= 2 then
    return { locale = best, reason = 'probe', scores = scores, probed = probed, liveFallback = false }
  end
  return { locale = default, reason = 'default', scores = scores, probed = probed, liveFallback = true }
end

return M
