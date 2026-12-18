-- Steps whose every dialogue variant needs another quest's stage are locked until that stage is reached.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('tr09_granny') then
  print('test_journal_needs: no generated data, skipped')
  return
end

local function talksTo(quests, gid, npc)
  local st = State.new({ data = data })
  local q = {}
  for id, n in pairs(quests) do
    q[id] = { stage = n, started = true, finished = false }
  end
  st:resync(q)
  local list = Resolver.new(data):resolve(st:group(data:groupOf(gid)), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
  })
  for _, o in ipairs(list) do
    local t = o.targets and o.targets[1]
    if not o.locked and t and t.id == npc then
      return true
    end
  end
  return false
end

-- Granny Varis talks about Trels only once Gee-Pop Varis has been asked (TR09_Gee-Pop >= 10)
H.ok(
  not talksTo({ tr09_granny = 10, ['tr09_gee-pop'] = 0 }, 'tr09_granny', 'granny varis'),
  'Granny Varis: locked'
)
H.ok(
  talksTo({ tr09_granny = 10, ['tr09_gee-pop'] = 10 }, 'tr09_granny', 'granny varis'),
  'Granny Varis: open'
)

-- Bolvyn Venim accepts you as Hortator only with the five other Redoran councilors behind you
local five =
  { b5_venimhort = 10, b5_arobarhort = 50, b5_llethrihort = 50, b5_morvaynhort = 50, b5_ramoranhort = 50 }
five.b5_sarethihort = 0
H.ok(not talksTo(five, 'b5_venimhort', 'bolvyn venim'), 'Bolvyn Venim: locked with four councilors')
five.b5_sarethihort = 50
H.ok(talksTo(five, 'b5_venimhort', 'bolvyn venim'), 'Bolvyn Venim: open with five councilors')

H.done('test_journal_needs')
