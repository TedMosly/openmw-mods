-- Scenario F: quest log with hidden/finished sections.
local L = require('scripts.wayfinder.dbg_lib')
return {
  steps = {
    {
      at = 3,
      name = 'start two quests',
      run = function(c)
        L.start(c, 'ms_fargothring', 10)
        L.start(c, 'bm_morale', 10)
      end,
    },
    {
      at = 5,
      name = 'hide one, select other',
      run = function(c)
        c.state:select('ms_fargothring')
        c.state:setHidden('bm_morale', true)
        c.log('hidden groups: ' .. #c.state:hiddenGroups() .. ' active: ' .. #c.state:activeGroups())
      end,
    },
    {
      at = 6,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 8,
      name = 'info',
      run = function(c)
        c.log('questlog: ' .. c.QuestLog.debugInfo())
      end,
    },
    {
      at = 9,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 11,
      name = 'done',
      run = function(c)
        c.log('scenario F complete')
      end,
    },
  },
}
