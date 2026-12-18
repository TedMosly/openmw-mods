-- A "go to" step keeps its actor's body as the place to reach; other steps never route to a corpse.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('bm_bearhunt1') then
  print('test_corpse_targets: no generated Bloodmoon data, skipped')
  return
end

local function stepsAt(stage)
  local st = State.new({ data = data })
  st:resync({ bm_bearhunt1 = { stage = stage, started = true, finished = false } })
  return Resolver.new(data):resolve(st:group('bm_bearhunt1'), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
  })
end

-- the Ristaag: Sattir the Bold is killed where he walked to, and the journal waits for the player at his body
local corpses = Resolver.corpseTargets(stepsAt(30))
H.ok(corpses['sattir the bold'], 'Ristaag 30: go to Sattir the Bold, alive or dead')
corpses = Resolver.corpseTargets(stepsAt(40))
H.eq(corpses['rolf long-tooth'], nil, 'Ristaag 40: talking to Rolf never routes to a body')

local merged = Resolver.corpseTargets({ { action = 'talk', targets = { { id = 'a' } } } }, { b = true })
H.eq(merged.a, nil, 'talk targets are not added')
H.ok(merged.b, 'existing entries are kept')
H.eq(next(Resolver.corpseTargets(nil)), nil, 'no list, no targets')

-- Hircine's Hunt: the second Glowing Key is looted from Tharsten Heart-Fang's body
if data:groupOf('bm_wildhunt') then
  local st = State.new({ data = data })
  st:resync({ bm_wildhunt = { stage = 69, started = true, finished = false } })
  local list = Resolver.new(data):resolve(st:group('bm_wildhunt'), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
  })
  H.ok(
    Resolver.corpseTargets(list)['tharsten heart-fang2'],
    'Hunt 69: the key holder keeps his body in the scan'
  )
end
local held = Resolver.corpseTargets({ { action = 'get', targets = { { id = 'key', holder = 'npc' } } } })
H.ok(held.npc, 'a holder of a wanted item is kept')
H.eq(held.key, nil, 'the item itself is not an actor to keep')

H.done('test_corpse_targets')
