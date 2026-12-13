-- Scenario E: pathMode setting behaviour (always / off / spell) changed through the settings storage.
local L = require('scripts.wayfinder.dbg_lib')
local function setMode(c, m)
  c.storage.playerSection('SettingsWayfinderDisplay'):set('pathMode', m)
  c.log('pathMode set to ' .. m .. ' (cfg now ' .. tostring(c.cfg.pathMode) .. ')')
end
return {
  steps = {
    {
      at = 3,
      name = 'start',
      run = function(c)
        L.start(c, 'ms_fargothring', 10)
      end,
    },
    {
      at = 4.5,
      name = 'select',
      run = function(c)
        L.select(c, 'ms_fargothring')
      end,
    },
    {
      at = 7,
      name = 'default mode',
      run = function(c)
        L.describe(c, 'mode=' .. tostring(c.cfg.pathMode))
      end,
    },
    {
      at = 8,
      name = 'always',
      run = function(c)
        setMode(c, 'always')
      end,
    },
    {
      at = 11,
      name = 'describe',
      run = function(c)
        L.describe(c, 'always')
      end,
    },
    {
      at = 12,
      name = 'cast while off',
      run = function(c)
        setMode(c, 'off')
        c.types.Actor.activeSpells(c.self):add({ id = 'wayfinders_sight', effects = { 0 } })
      end,
    },
    {
      at = 16,
      name = 'describe',
      run = function(c)
        L.describe(c, 'off+spell')
      end,
    },
    {
      at = 17,
      name = 'back to spell',
      run = function(c)
        setMode(c, 'spell')
      end,
    },
    {
      at = 20,
      name = 'describe (spell still active)',
      run = function(c)
        L.describe(c, 'spell+active')
      end,
    },
    {
      at = 21,
      name = 'done',
      run = function(c)
        c.log('scenario E complete')
      end,
    },
  },
}
