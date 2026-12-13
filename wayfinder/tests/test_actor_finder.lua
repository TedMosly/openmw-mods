local H = dofile('tests/helper.lua')
local gardens = require('fixtures.locale_names_' .. H.locale).space['old mournhold: temple gardens']
local answer, loads, unexpected = nil, 0, 0
local player = {
  sendEvent = function(_, event, data)
    H.eq(event, 'WayfinderActorFound')
    answer = data
  end,
}
local function actor(id, space, dead)
  return {
    recordId = id,
    isValid = function()
      return true
    end,
    enabled = true,
    dead = dead,
    cell = { name = space, isExterior = false },
    position = { x = 10, y = 20, z = 30 },
  }
end
local world = setmetatable({
  players = { player },
  activeActors = {},
  getCellByName = function(name)
    loads = loads + 1
    H.eq(name, gardens)
    return {
      getAll = function()
        return { actor('shunari eye-fly', name) }
      end,
    }
  end,
}, {
  __index = function(_, key)
    unexpected = unexpected + 1
    error('unexpected lookup ' .. key)
  end,
})
package.loaded['openmw.world'] = world
package.loaded['openmw.types'] =
  { NPC = {}, Actor = {
    isDead = function(o)
      return o.dead or false
    end,
  } }
local finder = require('scripts.wayfinder.actor_finder')
local function find(id)
  answer = nil
  finder.eventHandlers.WayfinderFindActor({ player = player, id = id, locale = H.locale })
  return answer
end
H.eq(find('missing').found, false)
local a = actor('caius cosades', 'house')
finder.engineHandlers.onActorActive(a)
a.cell.name = 'destination'
world.activeActors = { actor(a.recordId, 'house', true) }
H.eq(find(a.recordId).name, 'destination', 'living moved copy wins over corpse')
a.isValid = function()
  return false
end
H.eq(find(a.recordId).dead, true, 'ignore expired handle')
H.eq(loads, 0, 'no general cell search')
H.eq(find('shunari eye-fly').name, gardens)
H.eq(loads, 1, 'only documented destination')
H.eq(unexpected, 0, 'never access world.cells')
H.done('test_actor_finder')
