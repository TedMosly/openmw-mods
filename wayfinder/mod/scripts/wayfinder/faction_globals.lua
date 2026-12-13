-- Read-only bridge. MWScript globals are available only to global scripts.
local core = require('openmw.core')
local world = require('openmw.world')
return {
  eventHandlers = {
    -- The meeting timer only relocates Senillos on CellChanged. Elapsed
    -- hours alone cannot distinguish a scheduled move from a completed one.
    WayfinderReadBeacon = function(player)
      if not core.contentFiles.has('TR_Mainland.esm') or not player or not player:isValid() then
        return
      end
      local move = world.mwscript.getGlobalScript('tr_m1_fw_senillostulnusmove', player)
      local atBeacon = move and move.isRunning and move.variables.triggerfirstmove == 2
      player:sendEvent('WayfinderBeacon', { atBeacon = atBeacon or false })
    end,
    WayfinderReadFactions = function(player)
      if not core.contentFiles.has('TR_Factions.esp') or not player or not player:isValid() then
        return
      end
      local vars = world.mwscript.getGlobalVariables(player)
      player:sendEvent('WayfinderFactions', {
        tribes = vars.tr_fac_nerevarinecount,
        votes = vars.hortatorvotes,
      })
    end,
  },
}
