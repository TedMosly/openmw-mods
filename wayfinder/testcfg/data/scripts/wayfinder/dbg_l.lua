-- Scenario L: language-neutral capture run (WF_LANG=en|de|fr|ru): Fargoth, TR_MHAttack, Bloodmoon, window states, settings language switch.
local L = require('scripts.wayfinder.dbg_lib')
local function shot(c, n)
  c.log('QW ' .. c.QuestLog.debugInfo())
  c.log('HUD ' .. c.Hud.debugInfo())
  c.log('LANG ' .. require('scripts.wayfinder.logic.i18n').lang)
  c.log('SHOT ' .. n)
end
local function route(c, tag)
  local p = c.nav.primary
  c.log(string.format('[%s] hint=%s', tag, p and p.objective.hint or 'none'))
  if p then
    for i, l in ipairs(c.nav:describe()) do
      c.log(string.format('[%s]  route %d: %s', tag, i, l))
    end
  end
end
local T = function(c)
  return c.QuestLog.test
end
local function startLong(c)
  local idx = c.state.data:index()
  local list = {}
  for gid, g in pairs(idx.groups) do
    if g.file and not g.hidden and not g.unobtainable and #g.name > 60 then
      list[#list + 1] = { gid = gid, jid = g.ids[1], file = g.file, len = #g.name }
    end
  end
  table.sort(list, function(a, b)
    return a.len > b.len
  end)
  local n = 0
  for _, e in ipairs(list) do
    if n >= 3 then
      break
    end
    local q = c.state.data:quest(e.jid)
    local best
    for stage, st in pairs(q and q.stages or {}) do
      if not st.no_text and not st.finished and (not best or stage < best) then
        best = stage
      end
    end
    if best then
      pcall(function()
        L.quests(c)[e.jid]:addJournalEntry(best)
      end)
      n = n + 1
      c.log('long quest ' .. e.gid)
    end
  end
end
return {
  steps = {
    {
      at = 2.5,
      name = 'mode',
      run = function(c)
        c.storage.playerSection('SettingsWayfinderDisplay'):set('pathMode', 'always')
      end,
    },
    {
      at = 3,
      name = 'start',
      run = function(c)
        L.start(c, 'ms_fargothring', 10)
        L.start(c, 'tr_mhattack', 10)
        L.start(c, 'bm_morale', 10)
        L.start(c, 'fg_rathunt', 50)
        L.start(c, 'fg_sanit', 10)
        startLong(c)
      end,
    },
    {
      at = 4.5,
      name = 'select fargoth',
      run = function(c)
        L.select(c, 'ms_fargothring')
      end,
    },
    {
      at = 7,
      name = 'fargoth',
      run = function(c)
        route(c, 'fargoth')
      end,
    },
    {
      at = 7.5,
      name = 'shot',
      run = function(c)
        shot(c, 'l01_fargoth_hud')
      end,
    },
    {
      at = 9.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 12,
      name = 'shot',
      run = function(c)
        shot(c, 'l02_window_fargoth')
      end,
    },
    {
      at = 12.5,
      name = 'long hint',
      run = function(c)
        for _, o in ipairs(c.cur.objectives) do
          if o.derived and o.markKey then
            c.state:setManual(o.markKey, true)
            c.log('marked done ' .. o.markKey)
            break
          end
        end
      end,
    },
    {
      at = 14,
      name = 'close for hud',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 16.5,
      name = 'hud long',
      run = function(c)
        route(c, 'longhint')
      end,
    },
    {
      at = 17,
      name = 'shot',
      run = function(c)
        shot(c, 'l02b_fargoth_long_hint_hud')
      end,
    },
    {
      at = 19,
      name = 'open2',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 22,
      name = 'tr',
      run = function(c)
        L.select(c, 'tr_mhattack')
        c.QuestLog.select('tr_mhattack')
      end,
    },
    {
      at = 22.5,
      name = 'alts',
      run = function(c)
        T(c).alts('tr_mhattack', false)
      end,
    },
    {
      at = 25.0,
      name = 'shot',
      run = function(c)
        route(c, 'tr')
        shot(c, 'l03_window_tr_alternatives_open')
      end,
    },
    {
      at = 26.5,
      name = 'all',
      run = function(c)
        T(c).alts('tr_mhattack', true)
      end,
    },
    {
      at = 29.0,
      name = 'shot',
      run = function(c)
        shot(c, 'l04_window_tr_show_all')
      end,
    },
    {
      at = 30.5,
      name = 'doc scroll',
      run = function(c)
        T(c).key(c.input.KEY.Tab)
        for _i = 1, 6 do
          T(c).step('doc', 1)
          T(c).settle()
        end
        T(c).key(c.input.KEY.Tab)
      end,
    },
    {
      at = 32.5,
      name = 'shot',
      run = function(c)
        shot(c, 'l04b_window_doc_scrolled')
      end,
    },
    {
      at = 34.0,
      name = 'search',
      run = function(c)
        c.QuestLog.setSearch(c.I18N_SEARCH or c.state.data:groupInfo('ms_fargothring').name)
      end,
    },
    {
      at = 36.5,
      name = 'shot',
      run = function(c)
        shot(c, 'l05_window_search')
      end,
    },
    {
      at = 38.0,
      name = 'clear',
      run = function(c)
        c.QuestLog.setSearch('')
        c.QuestLog.setGeometry({ x = 20, y = 20, w = 900, h = 700 })
      end,
    },
    {
      at = 40.5,
      name = 'tooltip',
      run = function(c)
        local i = T(c).firstCut()
        c.log('first cut row ' .. tostring(i))
        if i then
          T(c).tooltip(i)
        end
      end,
    },
    {
      at = 42.0,
      name = 'shot',
      run = function(c)
        shot(c, 'l06_window_narrow_tooltip')
      end,
    },
    {
      at = 43.5,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
        L.select(c, 'bm_morale')
      end,
    },
    {
      at = 46.5,
      name = 'bm',
      run = function(c)
        route(c, 'bloodmoon')
      end,
    },
    {
      at = 47.0,
      name = 'shot',
      run = function(c)
        shot(c, 'l07_bloodmoon_hud')
      end,
    },
    {
      at = 49.0,
      name = 'lang switch',
      run = function(c)
        local other = (require('scripts.wayfinder.logic.i18n').lang == 'ru') and 'en' or 'ru'
        c.storage.playerSection('SettingsWayfinderDisplay'):set('language', other)
        c.log('language -> ' .. other)
      end,
    },
    {
      at = 50.5,
      name = 'open',
      run = function(c)
        c.QuestLog.open()
      end,
    },
    {
      at = 53.0,
      name = 'shot',
      run = function(c)
        shot(c, 'l08_window_after_language_switch')
      end,
    },
    {
      at = 54.5,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
        c.storage.playerSection('SettingsWayfinderDisplay'):set('language', 'auto')
      end,
    },
    {
      at = 56.0,
      name = 'end',
      run = function(c)
        c.log('scenario L complete')
      end,
    },
  },
}
