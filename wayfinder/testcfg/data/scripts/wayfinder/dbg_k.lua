-- Scenario K: interiors (upright camera), path 'always', marker + trail in a small house and in chained-door dungeons.
local L = require('scripts.wayfinder.dbg_lib')
local facingYaw
local function shot(c, n)
  c.log('HUD ' .. c.Hud.debugInfo())
  c.log('SHOT ' .. n)
end
local function tpAt(c, cell, _i, yaw) -- teleport to the first world node of a cell
  local w = c.world
  for n = 1, #w.node_x do
    if w.node_space[n] == cell then
      L.teleport(c, cell, w.node_x[n], w.node_y[n], w.node_z[n], yaw or 0)
      return
    end
  end
  c.log('no node in ' .. cell)
end
return {
  steps = {
    {
      at = 2,
      name = 'mode',
      run = function(c)
        c.storage.playerSection('SettingsWayfinderDisplay'):set('pathMode', 'always')
        L.start(c, 'ms_fargothring', 10)
        L.start(c, 'fg_rathunt', 50)
      end,
    },
    {
      at = 3.5,
      name = 'select',
      run = function(c)
        L.select(c, 'fg_rathunt')
      end,
    },
    {
      at = 5,
      name = 'tp house',
      run = function(c)
        L.teleport(c, "balmora, drarayne thelas' house", 300, 0, 27, 1.5708)
      end,
    },
    {
      at = 11,
      name = 'describe',
      run = function(c)
        L.describe(c, 'house')
      end,
    },
    {
      at = 11.5,
      name = 'shot',
      run = function(c)
        shot(c, 'k01_house_trail_marker')
      end,
    },
    {
      at = 14,
      name = 'turn',
      run = function(c)
        L.teleport(c, "balmora, drarayne thelas' house", 300, 0, 27, -1.5708)
      end,
    },
    {
      at = 18,
      name = 'shot',
      run = function(c)
        shot(c, 'k02_house_other_way')
      end,
    },
    {
      at = 20,
      name = 'select',
      run = function(c)
        L.select(c, 'ms_fargothring')
      end,
    },
    {
      at = 21,
      name = 'tp caves',
      run = function(c)
        tpAt(c, 'ebonheart, underground caves', 1, 0)
      end,
    },
    {
      at = 27,
      name = 'describe',
      run = function(c)
        L.describe(c, 'caves')
      end,
    },
    {
      at = 27.5,
      name = 'shot',
      run = function(c)
        shot(c, 'k03_dungeon_ebonheart_caves')
      end,
    },
    {
      at = 29.5,
      name = 'tp arena',
      run = function(c)
        tpAt(c, 'vivec, arena holding cells', 1, 0)
      end,
    },
    {
      at = 35,
      name = 'describe',
      run = function(c)
        L.describe(c, 'arena')
      end,
    },
    {
      at = 35.5,
      name = 'shot',
      run = function(c)
        shot(c, 'k04_canton_arena_holding_cells')
      end,
    },
    {
      at = 37.5,
      name = 'tp canton',
      run = function(c)
        tpAt(c, 'vivec, foreign quarter underworks', 1, 0)
      end,
    },
    {
      at = 43,
      name = 'describe',
      run = function(c)
        L.describe(c, 'underworks')
      end,
    },
    {
      at = 43.5,
      name = 'shot',
      run = function(c)
        shot(c, 'k05_canton_underworks')
      end,
    },
    {
      at = 44.5,
      name = 'face trail',
      run = function(c)
        local d = c.dots.list[3] or c.dots.list[1]
        local pos = c.self.position
        if d then
          local yaw = math.atan2(d.x - pos.x, d.y - pos.y)
          c.log(string.format('facing dot %.0f,%.0f from %.0f,%.0f yaw=%.2f', d.x, d.y, pos.x, pos.y, yaw))
          L.teleport(c, 'vivec, foreign quarter underworks', pos.x, pos.y, pos.z - 40, yaw)
          facingYaw = yaw
        end
      end,
    },
    {
      at = 47,
      name = 'camera',
      run = function(c)
        local cam = require('openmw.camera')
        cam.setMode(cam.MODE.FirstPerson, true)
        cam.setYaw(facingYaw or 0)
        cam.setPitch(0)
        c.log('camera mode=' .. tostring(cam.getMode()) .. ' yaw=' .. string.format('%.2f', cam.getYaw()))
      end,
    },
    {
      at = 49.5,
      name = 'shot',
      run = function(c)
        shot(c, 'k06_underworks_facing_trail')
      end,
    },
    {
      at = 53,
      name = 'end',
      run = function(c)
        c.log('scenario K complete')
      end,
    },
  },
}
