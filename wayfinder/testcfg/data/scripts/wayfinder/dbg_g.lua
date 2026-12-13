-- Scenario G: quest window (3 quests, then 150), scrolling, resize, search/filter, collapse, actions, reopen.
local L = require('scripts.wayfinder.dbg_lib')
local steps = {}
local function at(t, name, fn)
  steps[#steps + 1] = { at = t, name = name, run = fn }
end
local check, savedGeometry = L.check, nil
local function snapshot(c)
  return c.QuestLog.test.snapshot()
end
local started = {}
local function startMany(c, n)
  local idx = c.state.data:index()
  local ids = {}
  for gid, g in pairs(idx.groups) do
    if not g.hidden and g.file then
      ids[#ids + 1] = gid
    end
  end
  table.sort(ids)
  local cnt = 0
  for _, gid in ipairs(ids) do
    if cnt >= n then
      break
    end
    local g = idx.groups[gid]
    local jid = g.ids[1]
    local qq = c.state.data:quest(jid)
    if qq and not started[jid] then
      local best
      for stage, st in pairs(qq.stages) do
        if not st.no_text and not st.finished and (not best or stage < best) then
          best = stage
        end
      end
      if best then
        local ok2 = pcall(function()
          L.quests(c)[jid]:addJournalEntry(best)
        end)
        if ok2 then
          started[jid] = true
          cnt = cnt + 1
        end
      end
    end
  end
  check(c, cnt == n, 'seeded requested number of journal entries')
  c.log('started ' .. cnt .. ' quests')
end
local function info(c, tag)
  c.log('QW[' .. tag .. '] ' .. c.QuestLog.debugInfo())
end
local T = function(c)
  return c.QuestLog.test
end
local K = function(c)
  return c.input.KEY
end

-- TR_MHAttack route assertion with default settings
at(3, 'start tr_mhattack', function(c)
  L.start(c, 'tr_mhattack', 10)
end)
at(4.5, 'select', function(c)
  L.select(c, 'tr_mhattack')
end)
at(7, 'assert route', function(c)
  local p = c.nav.primary
  local lines = p and c.nav:describe() or {}
  local name = c.state.data:name('asciene rane')
  local found = false
  for _, l in ipairs(lines) do
    if name and l:find(name, 1, true) then
      found = true
    end
  end
  check(c, found, 'localized Tribunal teleporter on route')
  c.log(
    string.format(
      'ROUTE-ASSERT TR_MHAttack/10 from Seyda Neen: route=%s relaxed=%s steps=%d viaAsciene=%s allowTravel=%s allowTeleport=%s',
      tostring(p ~= nil),
      tostring(p and p.route.relaxed),
      p and #p.route.steps or 0,
      tostring(found),
      tostring(c.cfg.allowTravel),
      tostring(c.cfg.allowTeleport)
    )
  )
  for i, l in ipairs(lines) do
    c.log('  route ' .. i .. ': ' .. l)
  end
  c.log('HUD: ' .. c.Hud.debugInfo())
end)
at(8, 'start two more', function(c)
  L.start(c, 'ms_fargothring', 10)
  L.start(c, 'bm_morale', 10)
end)
at(10, 'open (3 quests)', function(c)
  c.QuestLog.open()
end)
at(11.5, 'info + wheel + keys', function(c)
  info(c, 'open3')
  check(c, snapshot(c).selected == 'tr_mhattack', 'journal follows active quest')
  T(c).wheel('list', -3)
  T(c).wheel('doc', -2)
  T(c).settle()
  info(c, 'wheel')
  T(c).key(K(c).DownArrow)
  T(c).key(K(c).DownArrow)
  info(c, 'down x2')
  T(c).key(K(c).Tab)
  T(c).key(K(c).PageDown)
  T(c).key(K(c).End)
  T(c).settle()
  info(c, 'doc end')
  T(c).key(K(c).Home)
  T(c).settle()
  T(c).key(K(c).Tab)
  T(c).key(K(c).T)
  info(c, 'track')
  T(c).key(K(c).Enter)
  info(c, 'set active')
  T(c).key(K(c).LeftArrow)
  info(c, 'collapse')
  T(c).key(K(c).RightArrow)
end)
at(13, 'search/filter', function(c)
  c.QuestLog.setSearch('rum')
  info(c, 'search rum')
  c.QuestLog.setSearch('zzzz')
  info(c, 'search none')
  check(c, snapshot(c).entries == 0, 'unmatched search hides every row')
  c.QuestLog.setSearch('')
  c.QuestLog.setFilter('finished', false)
  c.QuestLog.setFilter('hidden', true)
  info(c, 'filters')
  c.QuestLog.setFilter('hidden', false)
  c.QuestLog.setFilter('finished', true)
  c.QuestLog.setFilter('tracked', true)
  info(c, 'tracked only')
  c.QuestLog.setFilter('tracked', false)
  T(c).press('hide')
  info(c, 'hide')
  T(c).press('hide')
  info(c, 'hide again')
end)
at(14.5, 'resize narrow/wide', function(c)
  c.QuestLog.setGeometry({ x = 10, y = 10, w = 700, h = 520 })
  info(c, 'narrow(stacked)')
  check(c, snapshot(c).stacked, 'narrow layout')
  c.QuestLog.setGeometry({ x = 10, y = 10, w = 1200, h = 800 })
  info(c, 'wide(2col)')
  check(c, not snapshot(c).stacked, 'wide layout')
  c.QuestLog.setGeometry({ x = 50, y = 60, w = 1000, h = 700 })
  info(c, 'saved geometry candidate')
  savedGeometry = snapshot(c).geometry
end)
at(16, 'close', function(c)
  c.QuestLog.close()
  c.log('closed, mode=' .. tostring(c.I.UI.getMode()))
end)
at(17, 'reopen', function(c)
  c.QuestLog.open()
end)
at(18.5, 'restored?', function(c)
  info(c, 'reopened')
  check(c, snapshot(c).geometry == savedGeometry, 'window geometry restored')
  c.QuestLog.close()
end)
at(20, 'start 150', function(c)
  startMany(c, 150)
end)
at(23, 'open (150)', function(c)
  c.QuestLog.open()
end)
at(24.5, 'scroll 150', function(c)
  info(c, 'open150')
  local list = snapshot(c)
  check(c, list.entries > 100 and list.scrollbar, 'long list scrolls')
  for _i = 1, 40 do
    T(c).step('list', 1)
    T(c).settle()
  end
  info(c, 'list after 40 steps')
  check(c, snapshot(c).offset > 0, 'list scrolls down')
  for i = 1, 20 do
    T(c).jump('list', i * 97)
  end
  T(c).thumbDrag('list', 0.5)
  info(c, 'thumb drag clamps')
  check(c, snapshot(c).offset == list.maxOffset, 'drag clamps to bottom')
  T(c).key(K(c).Home)
  T(c).settle()
  info(c, 'home')
  local top = snapshot(c)
  check(c, top.offset == 0 and top.selected, 'home returns to first selection')
  for _i = 1, 30 do
    T(c).key(K(c).DownArrow)
  end
  info(c, 'selected 30 down')
  check(c, snapshot(c).selected ~= top.selected, 'arrow keys move selection')
  T(c).pageTrack('list', 1)
  T(c).settle()
  T(c).key(K(c).Tab)
  for _i = 1, 20 do
    T(c).step('doc', 1)
    T(c).settle()
  end
  info(c, 'doc scrolled')
  c.QuestLog.setSearch('house')
  info(c, 'search house')
  c.QuestLog.setSearch('')
  c.QuestLog.setGeometry({ x = 20, y = 20, w = 800, h = 600 })
  info(c, 'resized 150')
  check(c, snapshot(c).entries == list.entries, 'clearing search and resizing restores rows')
end)
at(28, 'close', function(c)
  c.QuestLog.close()
end)
at(29, 'done', function(c)
  c.log('scenario G complete')
end)
return { steps = steps }
