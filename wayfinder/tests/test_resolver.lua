local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = H.data()
local res = Resolver.new(data)
local st = State.new({ data = data })

local quests = { ms_fargothring = { stage = 10, started = true, finished = false } }
st:resync(quests)
local g = st:group('ms_fargothring')
local function ctx(over)
  local c = {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function(_id)
      return 0
    end,
    live = nil,
  }
  for k, v in pairs(over or {}) do
    c[k] = v
  end
  return c
end

-- item missing -> "get ring" first, then the talk objective (waiting)
local list, items = res:resolve(g, ctx())
H.eq(#list, 2, 'two objectives')
H.eq(list[1].action, 'get', 'first is get')
H.eq(list[1].item, 'ring_keley', 'get item')
H.eq(list[1].targets[1].holder, 'com_barrel_01_fargoth', 'holder kept')
H.eq(list[1].targets[1].x, -11000, 'item location')
H.ok(list[1].hint:find('Engraved Ring of Healing'), 'hint uses display name')
H.eq(list[2].action, 'talk', 'second is talk')
H.eq(list[2].waiting, true, 'waiting flag')
H.eq(#list[2].targets, 2, 'fargoth has two locations')
H.eq(items[1], 'ring_keley', 'relevant item reported')

-- item present -> only talk, not waiting
list = res:resolve(
  g,
  ctx({
    count = function(id)
      return id == 'ring_keley' and 1 or 0
    end,
  })
)
H.eq(#list, 1, 'one objective')
H.eq(list[1].action, 'talk', 'talk')
H.eq(list[1].waiting, nil, 'not waiting')
H.eq(list[1].hint, 'Give the Engraved Ring of Healing to Fargoth.', 'hint')

-- no count function: requirements treated as met
list = res:resolve(g, ctx({ count = false }))
H.eq(#list, 1, 'no inventory info')

-- live positions replace static ones in the current space
list = res:resolve(
  g,
  ctx({
    count = function()
      return 1
    end,
    live = function(id)
      if id == 'fargoth' then
        return { { x = 1, y = 2, z = 3 } }
      end
    end,
  })
)
H.eq(#list[1].targets, 2, 'live + interior static')
H.eq(list[1].targets[1].live, true, 'live first')
H.eq(list[1].targets[1].x, 1, 'live x')
H.eq(list[1].targets[2].space, "seyda neen, fargoth's hut", 'other-space static kept')

-- held item: holder's live position replaces the static one
list = res:resolve(
  g,
  ctx({
    live = function(id)
      if id == 'com_barrel_01_fargoth' then
        return { { x = 7, y = 8, z = 9 } }
      end
    end,
  })
)
H.eq(list[1].targets[1].x, 7, 'holder live pos')
H.eq(list[1].targets[1].holder, 'com_barrel_01_fargoth', 'holder id')

-- finished quest / finished stage -> nothing
quests.ms_fargothring = { stage = 100, started = true, finished = true }
st:resync(quests)
list = res:resolve(st:group('ms_fargothring'), ctx())
H.eq(#list, 0, 'finished -> no objectives')
quests.ms_fargothring = { stage = 100, started = true, finished = false }
st:resync(quests)
list = res:resolve(st:group('ms_fargothring'), ctx())
H.eq(#list, 0, 'finished stage entry -> no objectives')

-- stage between defined entries uses the highest lower stage
quests.ms_fargothring = { stage = 50, started = true, finished = false }
st:resync(quests)
list = res:resolve(
  st:group('ms_fargothring'),
  ctx({
    count = function()
      return 1
    end,
  })
)
H.eq(#list, 1, 'stage fallback to lower entry')

-- multi-id group: goto with explicit pos, any=true candidates, journal requirement
quests = {
  a1_1_findspymaster = { stage = 5, started = true, finished = false },
  a1_2_antabolisinformant = { stage = 0, started = true, finished = false },
}
st:resync(quests)
g = st:group('a1_1_findspymaster')
list = res:resolve(g, ctx())
H.eq(g.started[1] ~= nil, true, 'has ids')
local actions = {}
for _, o in ipairs(list) do
  actions[#actions + 1] = o.action
end
-- a1_2 stage 0 needs journal a1_1 >= 10 -> blocked, so only a1_1's two objectives remain
H.eq(table.concat(actions, ','), 'goto,talk', 'journal requirement blocks, goto + talk remain')
H.eq(list[1].targets[1].space, "balmora, caius cosades' house", 'goto space')
H.eq(list[1].targets[1].x, 100, 'goto pos')
quests.a1_1_findspymaster = { stage = 10, started = true, finished = false }
st:resync(quests)
list = res:resolve(st:group('a1_1_findspymaster'), ctx())
H.eq(#list, 1, 'a1_2 stage 0 now allowed (a1_1 stage 10; a1_1 stage 10 is finished entry)')
H.eq(#list[1].targets, 2, 'any=true: both guards are candidates')

-- unknown quest id / missing data -> empty, no error
local st2 = State.new({ data = data })
st2:resync({ nothing_here = { stage = 4, started = true } })
list = res:resolve(st2:group('nothing_here'), ctx())
H.eq(#list, 0, 'unknown quest -> empty list')
H.eq(#res:resolve(nil, ctx()), 0, 'nil group')
H.eq(Resolver.signature({ { key = 'a' }, { key = 'b' } }), 'a|b', 'signature')
-- A missed exact stage cannot be reached by advancing the journal.
local generated = require('scripts.wayfinder.logic.data').new({ prefix = H.dataPrefix })
local shrine = 'tr_shrinedead'
local function lockedAt(stage)
  local steps = Resolver.new(generated):resolve({ id = shrine, started = { shrine } }, {
    stageOf = function(id)
      if id == shrine then
        return 10, true, false
      end
      if id == 'tr_mazedband' then
        return stage, stage > 0, false
      end
      return 0
    end,
  })
  for _, step in ipairs(steps) do
    if step.locked then
      return true
    end
  end
  return false
end
H.ok(lockedAt(0), 'exact stage still ahead')
H.eq(lockedAt(10), false, 'gate satisfied')
H.eq(lockedAt(50), false, 'exact stage already passed')
H.done('test_resolver')
