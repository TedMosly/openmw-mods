local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local Resolver = require('scripts.wayfinder.logic.resolver')
local State = require('scripts.wayfinder.logic.state')
local data = Data.new({ prefix = H.dataPrefix, fallbackPrefix = 'scripts.wayfinder.data.en.' })
local resolver = Resolver.new(data)

local function resolve(id, stage, flags, inventory)
  local from = { space = '@ext', x = -20000, y = -20000, z = 100 }
  return resolver:resolve({ id = data:groupOf(id), started = { id } }, {
    from = from,
    space = from.space,
    stageOf = function(q)
      local n = q == id and stage or (flags and flags[q]) or 0
      return n, n > 0, false
    end,
    count = function(item)
      return (inventory and inventory[item]) or 0
    end,
    dead = function()
      return 0
    end,
    gold = function()
      return 0
    end,
  })
end

local function noKill(list)
  for _, obj in ipairs(list) do
    H.ok(obj.action ~= 'kill', obj.key)
  end
end

local state = State.new({
  data = data,
  showBlocked = function()
    return true
  end,
})
state:setGlobals({ pcwerewolf = 1 })
state:setGlobals({ colonystate = 21 })
H.eq(state.globals.pcwerewolf, 1, 'a delta preserves other globals')
state:setGlobals({ colonystate = 21 }, true)
H.eq(state.globals.pcwerewolf, nil, 'a full snapshot clears stale globals')

if data:groupOf('bm_wolfgiver') then
  local id, aux = 'bm_wolfgiver', 'bm_wolfgiver_a'
  local ripe = 'ingred_belladonna_01'
  local greeting = resolve(id, 50, {}, { ingred_wolfsbane_01 = 1 })
  H.eq(greeting[1].targets[1].id, 'glenmoril_witch_cave_3', 'speak to Isobel before handing in petals')
  local need = resolve(id, 70, {}, { ingred_belladonna_02 = 1 })
  noKill(need)
  H.eq(need[1].item, ripe, 'unripe berries do not count')
  H.ok(need[2].waiting, 'wait for berries before sending the player back')
  H.eq(need[1].parentKey, need[2].key, 'prerequisite belongs to this delivery')
  local ready = resolve(id, 70, {}, { [ripe] = 1 })
  H.eq(ready[1].targets[1].id, 'glenmoril_witch_cave_3', 'return to Isobel')
  local given = resolve(id, 70, { [aux] = 10 })
  H.eq(given[1].targets[1].id, 'glenmoril_witch_cave', 'return to Ettiene')
  state:resync({
    [id] = { stage = 70, started = true },
    [aux] = { stage = 10, started = true, finished = true },
  })
  H.ok(not state:group(data:groupOf(id)).finished, 'the hand-in does not finish the rite')
end

if data:groupOf('bm_cursedcaptain') then
  local report = 'bm_cursedcaptain_a'
  state:resync({ bm_cursedcaptain = { stage = 30, started = true } })
  H.eq(state:unstartedGroup(report).status, 'locked', 'no death report for a living NPC')
  H.ok(not state:select(report), 'blocked branch cannot be selected')
  H.ok(state:noteDeath('geilir the mumbling', 'ref1'), 'observe a death')
  H.ok(not state:noteDeath('geilir the mumbling', 'ref1'), 'ignore duplicate notifications')
  H.eq(state:unstartedGroup(report).status, 'available', 'report becomes available')
  state:resync({ bm_cursedcaptain = { stage = 40, started = true } })
  H.eq(state:unstartedGroup(report).status, 'locked', 'exact journal stage required')
end

if data:groupOf('hh_wincamonna') then
  local blocked = resolve('hh_wincamonna', 5)
  H.eq(#blocked, 1, 'no independent prerequisites for a locked objective')
  H.ok(blocked[1].locked, 'waiting for the Saryoni quest')
  noKill(blocked)
  local available = resolve('hh_wincamonna', 5, { hh_winsaryoni = 100 })
  H.eq(available[1].targets[1].id, 'vedam dren', 'report to Vedam Dren')
  noKill(available)
  H.eq(resolve('hh_wincamonna', 10)[2].action, 'kill', 'retain the explicit alternative')
end

H.done('test_guidance_regressions')
