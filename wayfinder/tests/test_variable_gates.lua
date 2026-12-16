-- Steps whose dialogue checks a script counter or a wait: the hint (or a requirement) says what is still needed.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('ms_jobashaabolitionist') then
  print('test_variable_gates: no generated data, skipped')
  return
end

local function steps(id, stage, gold)
  local st = State.new({ data = data })
  st:resync({ [id] = { stage = stage, started = true, finished = false } })
  return Resolver.new(data):resolve(st:group(data:groupOf(id)), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(q)
      return st:stageOf(q)
    end,
    count = function()
      return 0
    end,
    gold = function()
      return gold or 0
    end,
  })
end

local function hasGoldStep(list)
  for _, o in ipairs(list) do
    if o.gold and o.progress and o.progress.need == 600 then
      return true
    end
  end
  return false
end

-- every locale: Arnsa Thendas sells the Droth Dagger for 600 gold
local list = steps('ms_estatesale', 35, 100)
H.ok(hasGoldStep(list), 'Droth Dagger: 600 gold asked for while the player has less')
list = steps('ms_estatesale', 35, 700)
H.ok(not hasGoldStep(list), 'Droth Dagger: no gold step with 700 gold')

local function hintOf(id, stage, pattern)
  for _, o in ipairs(steps(id, stage)) do
    if type(o.hint) == 'string' and o.hint:find(pattern, 1, true) then
      return o.hint
    end
  end
end

if H.locale == nil or H.locale == 'en' then
  H.ok(hintOf('ms_jobashaabolitionist', 10, 'more than 30 slaves'), 'Jobasha: free more than 30 slaves first')
  H.ok(hintOf('bm_frostgiant1', 70, 'eight grahls'), 'Krish: kill the eight grahls first')
  H.ok(hintOf('bm_meadhall_b', 10, 'Wait 7 days'), 'mead hall: wait 7 days for the mead')
  H.ok(hintOf('bm_meadhall_c', 10, 'Wait 5 days'), 'mead hall: wait 5 days for the hunters')
  H.ok(hintOf('cx_backpath', 25, 'Wait a day while Yagrum Bagarn'), 'Yagrum Bagarn: wait a day')
  H.ok(hintOf('hh_crassius', 10, 'Take off all your clothes'), 'Crassius Curio: undress first')
  H.ok(hintOf('a2_6_incarnate', 3, 'Come back another day'), 'Nibani Maesa: come back another day')

  -- every new English hint has its Italian text
  local fixes = require('scripts.wayfinder.data.objective_fixes')
  local it = require('scripts.wayfinder.data.it.extra').hints
  for _, h in ipairs({
    '1273438b82645eab',
    'd2d09a72efc330d1',
    '14541668323a3a7f',
    'efb950b11b2ded4b',
    '5e64dacdd235ad1b',
    '844933ecb0d9f13c',
    '99105bb130696283',
    '8833776d59d929cf',
    '7ff83c1ae6e72f72',
  }) do
    for _, text in pairs(fixes[h].hintIf) do
      H.ok(it[text] ~= nil, 'Italian text for: ' .. text)
    end
  end
end

-- Rabinna's Inner Beauty: Rabinna died on the way (101); Vorar Helas still explains and takes the moon sugar
local after = {}
for _, o in ipairs(steps('mv_slavemule', 101)) do
  local t = o.targets and o.targets[1]
  if t and t.id == 'vorar helas' then
    after[#after + 1] = o
  end
end
H.ok(#after >= 1, 'Rabinna dead: Vorar Helas is the next step')

H.done('test_variable_gates')
