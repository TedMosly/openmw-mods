local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local Italian = require('scripts.wayfinder.logic.translation')
local Locale = require('scripts.wayfinder.logic.locale')
local I18n = require('scripts.wayfinder.logic.i18n')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Declutter = require('scripts.wayfinder.logic.declutter')
local en = Locale.prefix('en')
local it = Locale.prefix('it')
local registry = require('scripts.wayfinder.data.locales')
if not registry.sources.it then
  H.ok(H.mainland, 'Base must include Italian quest translations')
  H.eq(I18n.configure('it', 'en'), 'it', 'select Italian over English mainland data')
  H.eq(I18n.get('btn_close'), 'Chiudi')
  H.eq(Locale.detect({ available = registry.available, ids = {}, pref = 'it' }).locale, 'en')
  H.done('test_italian')
  return
end
local tr = require(it .. 'tr')
local extra = require(it .. 'extra')
local translator = Italian.new({ tr = tr, extra = extra, enNames = require(en .. 'names') })
local data = Data.new({ prefix = it, fallbackPrefix = en, translate = translator.translate })
local default = Data.new({ prefix = en })
-- start fixes: the Italian overlay (extra.lua) and the fix agree on the werewolf hint, no script id is shown "unknown trigger" text
H.eq(
  data:starts().bm_ceremony2.hint,
  require('scripts.wayfinder.data.start_fixes').bm_ceremony2.hintText.it,
  'Italian werewolf start hint'
)
H.eq(
  data:starts().bm_frostgiant2.hint:find('werechange2script', 1, true),
  nil,
  'Italian hint does not name the script'
)
local markers = { sCancel = 'Annulla' }
H.eq(
  Locale.detect({
    available = { 'en', 'it' },
    getGMST = function(id)
      return markers[id]
    end,
  }).locale,
  'it'
)
H.eq(I18n.configure('auto', 'it'), 'it')
H.eq(I18n.configure('ru', 'it'), 'ru', 'explicit UI selection')
local before = default:quest('ms_matchmaker').stages[50].objectives
local size, original = #before, before[1].hint
H.eq(#data:quest('ms_matchmaker').stages[50].objectives, size + 3, 'Italian additional steps')
H.eq(#before, size, 'English module unchanged')
H.eq(before[1].hint, original, 'English hint unchanged')
H.eq(default:quest('ms_matchmaker').stages[50].objectives[1].hint, original, 'independent loader')
H.eq(data:world(), default:world(), 'world graph stays shared')
H.ok(data:starts().ms_estatesale.notes[1]:find('tempeste', 1, true), 'ashstorm warning in visible notes')
H.eq(#default:starts().ms_estatesale.notes, 0)
H.eq(require(en .. 'starts').ms_barbarianbook_b.excludedBy, nil, 'start fixes leave raw tables clean')
H.eq(data:starts().ms_summoner.giver, 'drathas reyas')
H.eq(data:quest('ms_summoner').start.objectives[1].targets[1], 'drathas reyas')
for _, d in ipairs({ data, default, Data.new({ prefix = Locale.prefix('ru') }) }) do
  local state = State.new({ data = d })
  state:resync({})
  local group = state:unstartedGroup('ms_barbarianbook_b')
  local resolver = Resolver.new(d)
  local objectives = resolver:resolve(group, {
    dead = function()
      return 0
    end,
  })
  local view = Declutter.group(objectives)
  H.eq(view.primary.action, 'talk', 'talk to the hostage')
  H.eq(view.rows[1].o.targets[1].id, 'drathas nerus', 'first captor')
  H.eq(#view.subs, 3, 'all three captors')
  for _, o in ipairs(objectives) do
    H.ok(o.action ~= 'kill' or o.deadId ~= 'dilborn', 'never target hostage')
  end
  if d == data then
    H.eq(view.primary.hint, extra.startHints.ms_barbarianbook_b)
  end
  state:resync({ ms_barbarianbook = { started = true, stage = 10 } })
  H.eq(state:unstartedGroup('ms_barbarianbook_b'), nil, 'alternative already started')
  local blade = d:quest('tr_blade')
  for stage, st in pairs(blade.stages) do
    for _, obj in ipairs(st.objectives) do
      if obj.next == 65 then
        H.ok(stage >= 60, 'do not collect before forging')
      end
    end
  end
  H.eq(blade.stages[60].objectives[2].next, 65, 'collection preserved')
end
for qid in pairs(data:index().quest_group) do
  H.ok(data:quest(qid), 'load fallback quest ' .. qid)
end
H.ok(data:places() and data:locations('caius cosades'), 'locations and places')
-- wilderness areas carry their region's name: translated like the region, not left in English under it
do
  local P = data:places()
  local wildEn, wildIt = 0, 0
  for _, a in pairs(P.areas or {}) do
    if a.wild and P.regions and P.regions[a.region] then
      if a.name == P.regions[a.region].name then
        wildIt = wildIt + 1
      else
        wildEn = wildEn + 1
      end
    end
  end
  H.ok(wildIt > 0, 'wilderness areas translated with their region (' .. wildIt .. ')')
  H.eq(wildEn, 0, 'no wilderness area left with a different name than its region')
end
-- House rule: dialogue topics and choices stay English inside quotes (the runtime swaps in the installed game's own
-- text), so an extra hint keeps every quoted English string of its key, and its quest titles match tr.lua's terms.
for english, italian in pairs(extra.hints) do
  for q in english:gmatch('"([^"]+)"') do
    H.ok(
      italian:find('"' .. q .. '"', 1, true),
      'Italian extra hint keeps "' .. q .. '" quoted: ' .. italian:sub(1, 60)
    )
  end
end
H.ok(
  extra.quests["East Empire Company: The Factor's Estate"]:find('Tenuta del Fattore', 1, true),
  "The Factor's Estate named as in tr.lua"
)
H.eq(next(data.errors), nil, 'translation succeeded')
H.done('test_italian')
