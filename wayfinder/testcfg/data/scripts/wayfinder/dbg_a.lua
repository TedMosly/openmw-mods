-- Scenario A: Tribunal + Bloodmoon quest routes from Seyda Neen.
local L = require('scripts.wayfinder.dbg_lib')
return {
  steps = {
    {
      at = 3,
      name = 'start tr_dbattack',
      run = function(c)
        L.start(c, 'tr_dbattack', 30)
      end,
    },
    {
      at = 4.5,
      name = 'select tr_dbattack',
      run = function(c)
        L.select(c, 'tr_dbattack')
      end,
    },
    {
      at = 7,
      name = 'describe tr_dbattack',
      run = function(c)
        L.describe(c, 'TR_DBAttack/30')
      end,
    },
    {
      at = 9,
      name = 'start tr_mhattack',
      run = function(c)
        L.start(c, 'tr_mhattack', 10)
      end,
    },
    {
      at = 10.5,
      name = 'select tr_mhattack',
      run = function(c)
        L.select(c, 'tr_mhattack')
      end,
    },
    {
      at = 13,
      name = 'describe tr_mhattack',
      run = function(c)
        L.describe(c, 'TR_MHAttack/10')
      end,
    },
    {
      at = 15,
      name = 'start bm_rumors',
      run = function(c)
        L.start(c, 'bm_rumors', 10)
      end,
    },
    {
      at = 16.5,
      name = 'select bm_rumors',
      run = function(c)
        L.select(c, 'bm_rumors')
      end,
    },
    {
      at = 19,
      name = 'describe bm_rumors',
      run = function(c)
        L.describe(c, 'BM_Rumors/10')
      end,
    },
    {
      at = 21,
      name = 'start bm_morale',
      run = function(c)
        L.start(c, 'bm_morale', 10)
      end,
    },
    {
      at = 22.5,
      name = 'select bm_morale',
      run = function(c)
        L.select(c, 'bm_morale')
      end,
    },
    {
      at = 25,
      name = 'describe bm_morale',
      run = function(c)
        L.describe(c, 'BM_Morale/10')
      end,
    },
    {
      at = 27,
      name = 'VFX spawn probe',
      run = function(c)
        local p = c.self.position
        c.core.sendGlobalEvent('SpawnVfx', {
          model = 'meshes/e/magic_hit_myst.nif',
          position = require('openmw.util').vector3(p.x + 100, p.y, p.z),
          options = { vfxId = 'wayfinder_trail', loop = true, scale = 0.3 },
        })
      end,
    },
    {
      at = 29,
      name = 'VFX remove',
      run = function(c)
        c.core.sendGlobalEvent('RemoveVfx', 'wayfinder_trail')
      end,
    },
    {
      at = 31,
      name = 'done',
      run = function(c)
        c.log('scenario A complete')
      end,
    },
  },
}
