-- Scenario J: kill tracking, gold, wait-only, unobtainable group, declutter (screenshots in shots/final2).
local L = require('scripts.wayfinder.dbg_lib')
local function shot(c, n)
  c.log('QW ' .. c.QuestLog.debugInfo())
  c.log('HUD ' .. c.Hud.debugInfo())
  c.log('SHOT ' .. n)
end
local function obj(c, tag)
  for i, o in ipairs(c.cur.objectives) do
    c.log(
      string.format(
        '[%s] obj %d: %s action=%s derived=%s waiting=%s targets=%d hint=%s',
        tag,
        i,
        o.key,
        o.action,
        tostring(o.derived),
        tostring(o.waiting),
        #(o.targets or {}),
        o.hint
      )
    )
  end
  c.log(
    '['
      .. tag
      .. '] kills rat_cave_fgrh='
      .. c.state:killCount('rat_cave_fgrh')
      .. ' gold='
      .. c.types.Actor.inventory(c.self):countOf('gold_001')
  )
end
return {
  steps = {
    {
      at = 3,
      name = 'start rathunt',
      run = function(c)
        L.start(c, 'fg_rathunt', 50)
        L.start(c, 'fg_deseledebt', 70)
        L.start(c, 'ht_eddieamulet', 50)
        L.start(c, 'fg_sanit', 10)
      end,
    },
    {
      at = 4.5,
      name = 'select',
      run = function(c)
        L.select(c, 'fg_rathunt')
      end,
    },
    {
      at = 6,
      name = 'tp storage',
      run = function(c)
        L.teleport(c, "balmora, drarayne thelas' house", 400, 0, 27, 1.5708)
      end,
    },
    {
      at = 12,
      name = 'rats 0/3 log',
      run = function(c)
        obj(c, 'rats0')
      end,
    },
    {
      at = 12.5,
      name = 'rats 0/3 shot',
      run = function(c)
        shot(c, 'j01_rats_0of3_hud')
      end,
    },
    {
      at = 14.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 17,
      name = 'win shot',
      run = function(c)
        shot(c, 'j02_rats_0of3_window')
      end,
    },
    {
      at = 19,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 20,
      name = 'kill',
      run = function(c)
        c.core.sendGlobalEvent('WfKill', { id = 'rat_cave_fgrh' })
      end,
    },
    {
      at = 23,
      name = 'after kill log',
      run = function(c)
        obj(c, 'rats1')
      end,
    },
    {
      at = 23.5,
      name = 'dead shot',
      run = function(c)
        shot(c, 'j03_rats_1of3_hud')
      end,
    },
    {
      at = 25.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 28,
      name = 'dead win',
      run = function(c)
        shot(c, 'j04_rats_1of3_window')
      end,
    },
    {
      at = 29.5,
      name = 'close+tp storage',
      run = function(c)
        c.QuestLog.close()
        L.teleport(c, "balmora, drarayne thelas' storage", 60, -170, 73, 1.5708)
        c.self:sendEvent('ModifyStat', { stat = 'health', amount = 5000 })
      end,
    },
    {
      at = 33,
      name = 'kill storage',
      run = function(c)
        c.core.sendGlobalEvent('WfKill', { id = 'rat_cave_fgrh' })
      end,
    },
    {
      at = 38,
      name = 'storage log',
      run = function(c)
        obj(c, 'rats3')
      end,
    },
    {
      at = 38.5,
      name = 'storage shot',
      run = function(c)
        shot(c, 'j04b_rats_3of3_hud')
      end,
    },
    {
      at = 40.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 43,
      name = 'storage win',
      run = function(c)
        shot(c, 'j04c_rats_3of3_window')
      end,
    },
    {
      at = 44.5,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
        L.select(c, 'fg_deseledebt')
      end,
    },
    {
      at = 46.5,
      name = 'gold log',
      run = function(c)
        obj(c, 'gold')
      end,
    },
    {
      at = 47.0,
      name = 'gold shot',
      run = function(c)
        shot(c, 'j05_gold_unmet_hud')
      end,
    },
    {
      at = 49.0,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 51.5,
      name = 'gold win',
      run = function(c)
        shot(c, 'j06_gold_unmet_window')
      end,
    },
    {
      at = 53.5,
      name = 'close+gold',
      run = function(c)
        c.QuestLog.close()
        c.core.sendGlobalEvent('WfGold', { n = 5000 })
      end,
    },
    {
      at = 56.5,
      name = 'gold met log',
      run = function(c)
        obj(c, 'goldmet')
      end,
    },
    {
      at = 57.0,
      name = 'gold met shot',
      run = function(c)
        shot(c, 'j07_gold_met_hud')
      end,
    },
    {
      at = 59.0,
      name = 'wait select',
      run = function(c)
        L.select(c, 'ht_eddieamulet')
      end,
    },
    {
      at = 61.0,
      name = 'wait log',
      run = function(c)
        obj(c, 'wait')
      end,
    },
    {
      at = 61.5,
      name = 'wait shot',
      run = function(c)
        shot(c, 'j08_wait_hud')
      end,
    },
    {
      at = 63.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 66.0,
      name = 'wait win',
      run = function(c)
        shot(c, 'j09_wait_window_and_unobtainable_list')
      end,
    },
    {
      at = 68.0,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 69.5,
      name = 'end',
      run = function(c)
        c.log('scenario J complete')
      end,
    },
  },
}
