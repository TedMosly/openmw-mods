-- Scenario O: quest discovery (unstarted quests, places, "here"). Run: WF_LANG=en|ru testcfg/capture.sh <outdir> <secs>
local L = require('scripts.wayfinder.dbg_lib')
local function shot(c, n)
  c.log('QW ' .. c.QuestLog.debugInfo())
  c.log('SHOT ' .. n)
end
local function areaDump(c, tag)
  c.log(
    string.format(
      '[%s] area=%s tracked=%s ready=%s',
      tag,
      tostring(c.currentAreaKey()),
      tostring(c.trackState.current),
      tostring(c.trackState.ready)
    )
  )
  local n = #c.discover:hereUnstarted(c.currentAreaKey(), true)
  c.log(string.format('[%s] available unstarted here=%d discover=%s', tag, n, tostring(c.discover:enabled())))
end
local function firstBalmora(c)
  local w, P = c.world, c.discover.places
  for n = 1, #w.node_x do
    if w.node_space[n] == '@ext' and P:areaOf('@ext', w.node_x[n], w.node_y[n]) == 'a:balmora' then
      return w.node_x[n], w.node_y[n], w.node_z[n]
    end
  end
end
return {
  steps = {
    {
      at = 2.5,
      name = 'bindings',
      run = function(c)
        local b = c.storage.playerSection('OMWInputBindings'):get('WayfinderHere')
        c.log(
          'BINDING WayfinderHere = '
            .. (b and (tostring(b.device) .. '/' .. tostring(b.button) .. '/' .. tostring(b.type)) or 'nil')
        )
        c.log(
          'BINDING flags V1='
            .. tostring(c.storage.playerSection('WayfinderMeta'):get('defaultBindingsV1'))
            .. ' V2='
            .. tostring(c.storage.playerSection('WayfinderMeta'):get('defaultBindingsV2'))
        )
        areaDump(c, 'start')
      end,
    },
    {
      at = 3,
      name = 'start',
      run = function(c)
        L.start(c, 'ms_fargothring', 10)
        L.start(c, 'tr_mhattack', 10)
        L.start(c, 'fg_rathunt', 50)
      end,
    },
    {
      at = 4.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
        c.QuestLog.setFilter('unstarted', true)
        c.QuestLog.setFilter('finished', false)
      end,
    },
    {
      at = 7,
      name = 'shot',
      run = function(c)
        shot(c, 'o01_category_notstarted')
      end,
    },
    {
      at = 8,
      name = 'place',
      run = function(c)
        c.QuestLog.setGroup('place')
      end,
    },
    {
      at = 10.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o02_place_collapsed')
      end,
    },
    {
      at = 11,
      name = 'expand',
      run = function(c)
        for _, k in ipairs({ 'r:ascadian isles region', 'r:west gash region', 'r:bitter coast region' }) do
          c.QuestLog.setHeaderCollapsed('region', k, false)
        end
      end,
    },
    {
      at = 13.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o03_place_expanded')
      end,
    },
    {
      at = 14,
      name = 'select available',
      run = function(c)
        local g = c.discover:hereUnstarted(c.currentAreaKey(), true)[1]
        c.log('select ' .. tostring(g and g.id))
        if g then
          c.QuestLog.select(g.id)
        end
      end,
    },
    {
      at = 16.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o04_doc_available')
      end,
    },
    {
      at = 17,
      name = 'select locked',
      run = function(c)
        for _, g in ipairs(c.state:unstartedGroups()) do
          if g.status == 'locked' and g.id:find('^a1_') then
            c.log('select locked ' .. g.id)
            c.QuestLog.select(g.id)
            break
          end
        end
      end,
    },
    {
      at = 19.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o05_doc_locked')
      end,
    },
    {
      at = 20,
      name = 'narrow',
      run = function(c)
        c.QuestLog.setGeometry({ x = 20, y = 20, w = 660, h = 640 })
      end,
    },
    {
      at = 22.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o06_narrow_place')
      end,
    },
    {
      at = 23,
      name = 'narrow cat',
      run = function(c)
        c.QuestLog.setGroup('cat')
      end,
    },
    {
      at = 25.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o07_narrow_category')
      end,
    },
    {
      at = 26,
      name = 'wide',
      run = function(c)
        c.QuestLog.setGeometry({ x = 100, y = 60, w = 1500, h = 900 })
        c.QuestLog.setGroup('place')
      end,
    },
    {
      at = 28.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o08_wide_place')
      end,
    },
    {
      at = 29,
      name = 'set active unstarted',
      run = function(c)
        local g = c.discover:hereUnstarted(c.currentAreaKey(), true)[1]
        if g then
          c.QuestLog.select(g.id)
          c.QuestLog.actSetActive()
        end
        c.log('selected now=' .. tostring(c.state.selected) .. ' navObjectives=' .. #c.cur.objectives)
      end,
    },
    {
      at = 31,
      name = 'nav',
      run = function(c)
        L.describe(c, 'unstarted-active')
        c.log('pseudo selected? ' .. tostring(c.state:selectedGroup() and c.state:selectedGroup().unstarted))
      end,
    },
    {
      at = 31.5,
      name = 'shot',
      run = function(c)
        shot(c, 'o09_active_unstarted')
      end,
    },
    {
      at = 32.5,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 33.5,
      name = 'here',
      run = function(c)
        c.QuestLog.toggleHere()
      end,
    },
    {
      at = 36,
      name = 'shot',
      run = function(c)
        shot(c, 'o10_here_seyda')
      end,
    },
    {
      at = 37,
      name = 'close here',
      run = function(c)
        c.QuestLog.toggleHere()
      end,
    },
    {
      at = 38,
      name = 'tp balmora',
      run = function(c)
        local x, y, z = firstBalmora(c)
        c.log('balmora node ' .. tostring(x) .. ',' .. tostring(y) .. ',' .. tostring(z))
        if x then
          L.teleport(c, '@ext', x, y, z, 0)
        end
      end,
    },
    {
      at = 42.5,
      name = 'shot',
      run = function(c)
        areaDump(c, 'balmora')
        c.log('announced balmora=' .. tostring(c.trackState.announced['a:balmora']))
        shot(c, 'o11_balmora_message')
      end,
    },
    {
      at = 44,
      name = 'here balmora',
      run = function(c)
        c.QuestLog.toggleHere()
      end,
    },
    {
      at = 47,
      name = 'shot',
      run = function(c)
        shot(c, 'o12_here_balmora')
      end,
    },
    {
      at = 48,
      name = 'close',
      run = function(c)
        c.QuestLog.toggleHere()
      end,
    },
    {
      at = 49.5,
      name = 'end',
      run = function(c)
        c.log('scenario O complete')
      end,
    },
  },
}
