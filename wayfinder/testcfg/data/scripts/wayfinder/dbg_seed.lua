local L = require('scripts.wayfinder.dbg_lib')
return {
  steps = {
    {
      at = 1.5,
      name = 'seed 2 quests for live E2E',
      run = function(c)
        L.start(c, 'a1_1_findspymaster', 1)
        L.start(c, 'ms_fargothring', 10)
      end,
    },
  },
}
