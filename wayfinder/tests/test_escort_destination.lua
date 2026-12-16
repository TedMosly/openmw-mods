-- An escort step leads to the destination while the companion keeps up, and back to them otherwise.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('co_1') then
  print('test_escort_destination: no generated Bloodmoon data, skipped')
  return
end

-- Establish the Mine: Gidar Verothan follows the player from Fort Frostmoth's dock to Raven Rock
local function escortStep(gidarAt)
  local st = State.new({ data = data })
  st:resync({ co_1 = { stage = 20, started = true, finished = false } })
  local list = Resolver.new(data):resolve(st:group('co_1'), {
    space = '@ext',
    liveSpace = '@ext',
    from = { space = '@ext', x = -180000, y = 145000, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
    live = function(id)
      if id == 'gidar verothan' and gidarAt then
        return { { space = '@ext', x = gidarAt[1], y = gidarAt[2], z = 0 } }
      end
      return {}
    end,
  })
  for _, o in ipairs(list) do
    if o.action == 'escort' then
      return o
    end
  end
end

local o = escortStep({ -180300, 145200 })
local t = o and o.targets and o.targets[1]
H.ok(t ~= nil, 'escort step present')
H.eq(t and t.id, '@ext', 'companion close by: the step leads to the destination')
H.ok(t and math.abs(t.x - -197321.53) < 1 and math.abs(t.y - 160351.41) < 1, 'destination is Raven Rock')

o = escortStep({ -174437, 138803 })
t = o and o.targets and o.targets[1]
H.eq(t and t.id, 'gidar verothan', 'companion left behind: the step leads back to him')

o = escortStep(nil)
t = o and o.targets and o.targets[1]
H.eq(t and t.id, 'gidar verothan', 'companion not seen: the step leads to him')

H.done('test_escort_destination')
