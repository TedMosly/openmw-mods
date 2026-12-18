-- Quests whose title entry lacks its flag are named and listed (data/quest_title_fixes.lua).
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Locale = require('scripts.wayfinder.logic.locale')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('co_estate') then
  print('test_quest_titles: no generated Bloodmoon data, skipped')
  return
end

local function listed(d, gid, stage)
  local st = State.new({ data = d })
  st:resync({ [gid] = { stage = stage, started = true, finished = false } })
  for _, g in ipairs(st:activeGroups()) do
    if g.id == d:groupOf(gid) then
      return g
    end
  end
end

local g = listed(data, 'co_estate', 10)
H.ok(g ~= nil, "The Factor's Estate is listed once started")
H.ok(g and not g.name:find('CO_', 1, true), "The Factor's Estate has a title")
g = listed(data, 'va_vampchild', 10)
H.ok(g ~= nil, 'Blood Ties is listed once started')

if H.locale == 'en' then
  H.eq(data:groupInfo('co_estate').name, "East Empire Company: The Factor's Estate")
  H.eq(data:groupInfo('va_vampchild').name, 'Blood Ties')
  -- other hidden journals (notes, tokens, rules) stay hidden
  H.ok(data:groupInfo('rules_blades').hidden, 'unnamed rule journals stay hidden')

  local registry = require('scripts.wayfinder.data.locales')
  if registry.sources.it then
    local Italian = require('scripts.wayfinder.logic.translation')
    local it, en = Locale.prefix('it'), Locale.prefix('en')
    local translator = Italian.new({ tr = require(it .. 'tr'), extra = require(it .. 'extra') })
    local itData = Data.new({ prefix = it, fallbackPrefix = en, translate = translator.translate })
    g = listed(itData, 'co_estate', 10)
    H.eq(
      g and g.name,
      "Compagnia dell'Impero Orientale: La Proprietà dell'Agente Commissionario",
      'Italian title'
    )
    g = listed(itData, 'va_vampchild', 10)
    H.eq(g and g.name, 'Legami di Sangue', 'Italian title')
  end
end

H.done('test_quest_titles')
