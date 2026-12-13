-- TEST ONLY: global helper that teleports the player (player scripts cannot teleport).
local world = require('openmw.world')
local util = require('openmw.util')
local auto = pcall(require, 'scripts.wayfinder.auto_tp')
local t = 0
local done = {}
return {
  engineHandlers = {
    onUpdate = function(dt)
      if not auto then
        return
      end
      t = t + dt
      local p = world.players[1]
      if not p then
        return
      end
      if t > 8 and not done[1] then
        done[1] = true
        p:teleport('seyda neen, census and excise office', util.vector3(800, 909, 343))
        print('[Wayfinder][test] auto tp in')
      end
      if t > 14 and not done[2] then
        done[2] = true
        p:teleport('', util.vector3(-10957, -72364, 322))
        print('[Wayfinder][test] auto tp out')
      end
    end,
  },
  eventHandlers = {
    WfTeleport = function(d)
      local p = world.players[1]
      print(string.format('[Wayfinder][test] teleport -> "%s" %.0f,%.0f,%.0f', d.cell or '', d.x, d.y, d.z))
      -- explicit yaw: without a rotation argument the player keeps whatever (possibly pitched/rolled) rotation it had
      p:teleport(d.cell or '', util.vector3(d.x, d.y, d.z), { rotation = util.transform.rotateZ(d.yaw or 0) })
    end,
    WfKill = function(d)
      local n = 0
      for _, a in ipairs(world.activeActors) do
        if
          a.recordId == d.id and a.type == require('openmw.types').Creature
          or a.recordId == d.id and a.type == require('openmw.types').NPC
        then
          a:sendEvent('ModifyStat', { stat = 'health', amount = -100000 })
          n = n + 1
        end
      end
      print('[Wayfinder][test] killed ' .. n .. ' x ' .. d.id)
    end,
    WfHour = function(d)
      local g = world.mwscript.getGlobalVariables()
      pcall(function()
        g.gamehour = d.h
        g.timescale = 0
        g.chargenstate = -1
      end)
      local core = require('openmw.core')
      for _, r in ipairs({ 'bitter coast region', 'west gash region', 'ascadian isles region' }) do
        print('[Wayfinder][test] weather ' .. r .. ' ' .. tostring(pcall(function()
          core.weather.changeWeather(r, core.weather.records['Clear'])
        end)))
      end
    end,
    WfTestRing = function()
      local inv = require('openmw.types').Actor.inventory(world.players[1])
      world.createObject('ring_keley', 1):moveInto(inv)
    end,
    WfGold = function(d)
      local p = world.players[1]
      local g = world.createObject('gold_001', d.n)
      g:moveInto(require('openmw.types').Actor.inventory(p))
      print('[Wayfinder][test] gave gold ' .. d.n)
    end,
  },
}
