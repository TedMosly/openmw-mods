local H = dofile('tests/helper.lua')
local aux, berries = 'bm_wolfgiver_a', 'ingred_belladonna_01'
local entry = { id = 'receipt', questStage = 10 }
local records = { [aux] = { infos = { entry } } }
local history, quests, moved, written, result
local function actor(id)
  return {
    recordId = id,
    enabled = true,
    cell = { name = 'cave', isExterior = false },
    position = { x = 0, y = 0, z = 0 },
    isValid = function()
      return true
    end,
  }
end

local function inventory(count)
  local inv = { count = count }
  function inv:countOf(id)
    assert(id == berries, 'unexpected inventory query')
    return self.count
  end
  function inv.find(source, id)
    if source:countOf(id) == 0 then
      return nil
    end
    local item = { recordId = id, count = source.count }
    function item:split(n)
      assert(n == 1 and self.count > 1, 'split exactly one from a stack')
      self.count = n
      return self
    end
    function item:moveInto(dest)
      assert(self.count == 1, 'transfer one bunch')
      inv.count = inv.count - 1
      moved = dest
    end
    return item
  end
  return inv
end

local player, witch = actor('player'), actor('glenmoril_witch_cave_3')
function player:sendEvent(name, value)
  assert(name == 'WayfinderIsobelResult', 'unexpected response event')
  result = value
end

local oldCore, oldTypes = package.loaded['openmw.core'], package.loaded['openmw.types']
package.loaded['openmw.core'] = { dialogue = { journal = { records = records } } }
package.loaded['openmw.types'] = {
  Player = {
    quests = function()
      return quests
    end,
    journal = function()
      return { journalTextEntries = history }
    end,
  },
  Actor = {
    inventory = function(a)
      return a.inv
    end,
    isDead = function(a)
      return a.dead
    end,
  },
}
local Isobel = require('scripts.wayfinder.logic.isobel')
package.loaded['openmw.core'], package.loaded['openmw.types'] = oldCore, oldTypes
local recovery = Isobel.new({ players = { player } })
local function reset(count)
  recovery.reset()
  history, moved, result, written = {}, nil, nil, 0
  player.inv, witch.inv = inventory(count), inventory(0)
  quests = {
    bm_wolfgiver = { started = true, stage = 70 },
    [aux] = {
      stage = 0,
      addJournalEntry = function(_, stage, npc)
        assert(npc == witch and stage == 10, 'unexpected journal update')
        written = written + 1
      end,
    },
  }
end

local function request()
  recovery.request({ player = player, actor = witch })
end

reset(3)
H.eq(Isobel.greeting({ type = 'topic', actor = witch }), nil, 'ignore ordinary topics')
H.eq(Isobel.greeting({ type = 'greeting', actor = witch }), witch, 'recognise Isobel')
request()
request()
recovery.update()
H.eq(player.inv.count, 2, 'only one berry transfer in flight')
H.eq(written, 0, 'wait for inventory confirmation')
H.eq(moved, witch.inv, 'Isobel receives the item')
moved.count = 1
recovery.update()
recovery.update()
H.eq(written, 1, 'issue one journal write')
H.eq(result, nil, 'no early success')
quests[aux].stage = 10
recovery.update()
H.eq(result, 'given', 'wait for the engine to confirm the stage')
request()
H.eq(written, 1, 'ignore repeated requests after completion')

reset(1)
history[1] = { questId = aux, id = entry.id }
request()
recovery.update()
H.eq(result, 'restored', 'recover existing receipt')
H.eq(written, 0, 'do not duplicate journal entries')
H.eq(player.inv.count, 1, 'do not charge twice')

reset(0)
request()
H.eq(result, 'missing', 'no ripe belladonna')
H.eq(written, 0, 'no receipt for a missing item')
reset(1)
records[aux] = nil
request()
H.eq(result, 'failed', 'missing journal record')
H.eq(player.inv.count, 1, 'verify journal before taking an item')
records[aux] = { infos = { entry } }

reset(1)
quests.bm_wolfgiver.stage = 60
request()
H.eq(moved, nil, 'leave normal deliveries alone')
quests.bm_wolfgiver.stage = 70
witch.position.x = 1000
request()
H.eq(moved, nil, 'ignore distant NPC')
H.done('test_isobel_recovery')
