-- Scenario I: short capture (second resolution).
local L = require('scripts.wayfinder.dbg_lib')
local function shot(c, n)
  c.log('QW ' .. c.QuestLog.debugInfo())
  c.log('SHOT ' .. n)
end
return {
  steps = {
    {
      at = 3,
      name = 'start',
      run = function(c)
        L.start(c, 'tr_mhattack', 10)
        L.start(c, 'ms_fargothring', 10)
        L.start(c, 'bm_morale', 10)
      end,
    },
    {
      at = 5,
      name = 'select',
      run = function(c)
        L.select(c, 'tr_mhattack')
      end,
    },
    {
      at = 8,
      name = 'hud',
      run = function(c)
        shot(c, 'r_hud')
      end,
    },
    {
      at = 10,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 13,
      name = 'win',
      run = function(c)
        shot(c, 'r_win_default')
      end,
    },
    {
      at = 15,
      name = 'narrow',
      run = function(c)
        c.QuestLog.setGeometry({ x = 20, y = 20, w = 700, h = 640 })
      end,
    },
    {
      at = 17,
      name = 'narrow shot',
      run = function(c)
        shot(c, 'r_win_narrow')
      end,
    },
    {
      at = 19,
      name = 'min',
      run = function(c)
        c.QuestLog.setGeometry({ x = 10, y = 10, w = 640, h = 420 })
      end,
    },
    {
      at = 21,
      name = 'min shot',
      run = function(c)
        shot(c, 'r_win_min')
      end,
    },
    {
      at = 23,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 25,
      name = 'end',
      run = function(c)
        c.log('scenario I complete')
      end,
    },
  },
}
