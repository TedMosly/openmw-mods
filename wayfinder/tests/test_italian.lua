local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local Italian = require('scripts.wayfinder.logic.italian')
local Locale = require('scripts.wayfinder.logic.locale')
local I18n = require('scripts.wayfinder.logic.i18n')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Declutter = require('scripts.wayfinder.logic.declutter')
local en = Locale.prefix('en')
local it = Locale.prefix('it')
local tr = require(it .. 'tr')
local extra = require(it .. 'extra')
local translator = Italian.new({ tr = tr, extra = extra, enNames = require(en .. 'names') })
local data = Data.new({ prefix = it, fallbackPrefix = en, translate = translator.translate })
local default = Data.new({prefix=en})
local markers = { sCancel = 'Annulla' }
H.ok(Italian.isItalian(function(id) return markers[id] end), 'Italian game settings')
H.eq(Locale.detect({available={'en','it'}, italian=true}).locale, 'it')
H.eq(I18n.configure('auto', 'it'), 'it')
H.eq(I18n.configure('ru', 'it'), 'ru', 'explicit UI selection')
local yaml = {}
for line in io.lines('mod/l10n/Wayfinder/it.yaml') do
  local key = line:match('^([%w_]+):')
  if key then H.ok(not yaml[key], 'unique key ' .. key) yaml[key] = true end
end
local function placeholders(s)
  local args = {}
  for arg in s:gmatch('{(%w+)}') do args[#args+1] = arg end
  table.sort(args)
  return table.concat(args, ',')
end
for key, v in pairs(I18n.tables.en) do
  H.ok(yaml[key] and I18n.tables.it[key], 'Italian key ' .. key)
  H.eq(placeholders(I18n.tables.it[key]), placeholders(v), key)
end
for key in pairs(yaml) do H.ok(I18n.tables.en[key], 'known YAML key ' .. key) end
for key in pairs(I18n.tables.it) do H.ok(yaml[key], 'known Lua key ' .. key) end

local source = require(en .. 'quests.ms_matchmaker')
local before = source.ms_matchmaker.stages[50].objectives
local size, original = #before, before[1].hint
H.eq(#data:quest('ms_matchmaker').stages[50].objectives, size+3, 'Italian additional steps')
H.eq(#before, size, 'English module unchanged')
H.eq(before[1].hint, original, 'English hint unchanged')
H.eq(default:quest('ms_matchmaker').stages[50].objectives[1].hint, original, 'independent loader')
H.eq(data:world(), default:world(), 'world graph stays shared')
H.ok(data:starts().ms_estatesale.notes[1]:find('tempeste',1,true), 'ashstorm warning in visible notes')
H.eq(#default:starts().ms_estatesale.notes, 0)
H.eq(require(en .. 'starts').ms_barbarianbook_b.excludedBy, nil, 'start fixes leave raw tables clean')
H.eq(data:starts().ms_summoner.giver, 'drathas reyas')
H.eq(data:quest('ms_summoner').start.objectives[1].targets[1], 'drathas reyas')
for _, d in ipairs({data, default, Data.new({prefix=Locale.prefix('ru')})}) do
  local state = State.new({data=d})
  state:resync({})
  local group = state:unstartedGroup('ms_barbarianbook_b')
  local resolver = Resolver.new(d)
  local objectives = resolver:resolve(group, {dead=function() return 0 end})
  local view = Declutter.group(objectives)
  H.eq(view.primary.action, 'talk', 'talk to the hostage')
  H.eq(view.rows[1].o.targets[1].id, 'drathas nerus', 'first captor')
  H.eq(#view.subs, 3, 'all three captors')
  for _, o in ipairs(objectives) do
    H.ok(o.action ~= 'kill' or o.deadId ~= 'dilborn', 'never target hostage')
  end
  if d == data then H.eq(view.primary.hint, extra.startHints.ms_barbarianbook_b) end
  state:resync({ms_barbarianbook={started=true,stage=10}})
  H.eq(state:unstartedGroup('ms_barbarianbook_b'), nil, 'alternative already started')
  local blade = d:quest('tr_blade')
  for stage, st in pairs(blade.stages) do
    for _, obj in ipairs(st.objectives) do
      if obj.next == 65 then H.ok(stage >= 60, 'do not collect before forging') end
    end
  end
  H.eq(blade.stages[60].objectives[2].next, 65, 'collection preserved')
end
for qid in pairs(data:index().quest_group) do H.ok(data:quest(qid), 'load fallback quest ' .. qid) end
H.ok(data:places() and data:locations('caius cosades'), 'locations and places')
H.eq(next(data.errors), nil, 'translation succeeded')
H.done('test_italian')
