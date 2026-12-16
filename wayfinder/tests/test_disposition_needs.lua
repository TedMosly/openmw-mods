-- A step whose dialogue needs a high disposition says so (data/objective_fixes.lua `disposition`).
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local I18n = require('scripts.wayfinder.logic.i18n')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('ht_cureblight') then
  print('test_disposition_needs: no generated data, skipped')
  return
end

-- Pierlette Rostorard teaches the Cure Blight spell only at disposition 90 or more
local found
local q = data:quest('ht_cureblight')
for stage in pairs(q and q.stages or {}) do
  local st = State.new({ data = data })
  st:resync({ ht_cureblight = { stage = stage, started = true, finished = false } })
  for _, o in
    ipairs(Resolver.new(data):resolve(st:group(data:groupOf('ht_cureblight')), {
      space = '@ext',
      from = { space = '@ext', x = 0, y = 0, z = 0 },
      stageOf = function(id)
        return st:stageOf(id)
      end,
      count = function()
        return 0
      end,
    }))
  do
    if o.disposition then
      found = o
    end
  end
end
H.ok(found ~= nil, 'Cure Blight: a step carries the disposition it needs')
H.eq(found and found.disposition, 90)
H.ok(found and found.hint:find('90', 1, true) ~= nil, 'the hint names the value')

-- every UI language has the note
for _, loc in ipairs({ 'en', 'it', 'de', 'fr', 'ru' }) do
  I18n.configure(loc, loc)
  local s = I18n.get('hint_disposition', { need = 70 })
  H.ok(type(s) == 'string' and s:find('70', 1, true) ~= nil, loc .. ': hint_disposition')
end

H.done('test_disposition_needs')
