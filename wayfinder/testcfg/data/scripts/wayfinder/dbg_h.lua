-- Scenario H: visual capture. Holds each UI state ~3 s and prints "SHOT <name>".
local L = require('scripts.wayfinder.dbg_lib')
local steps, t = {}, 0
local lastShot = false
local function at(dt, name, fn)
  if lastShot and dt < 1.5 then
    dt = 1.5
  end
  t = t + dt
  steps[#steps + 1] = { at = t, name = name, run = fn }
  lastShot = name:find('shot') ~= nil
    or name:find('marker') ~= nil
    or name:find('hud') ~= nil
    or name == 'win'
    or name == 'notice'
end
local function shot(c, n)
  local p = c.nav.primary
  c.log(
    string.format(
      'STATE %s dots=%d alpha=%.2f spell=%s sel=%s wp=%s space=%s',
      n,
      #c.dots.list,
      c.pathState.alpha,
      tostring(c.pathState.spell),
      tostring(c.state.selected),
      p and p.wp and (p.wp.kind .. ' ' .. math.floor(p.wp.x) .. ',' .. math.floor(p.wp.y)) or 'none',
      tostring(c.currentSpace())
    )
  )
  c.log('QW ' .. c.QuestLog.debugInfo())
  c.log('SHOT ' .. n)
end
local K = function(c)
  return c.input.KEY
end
local Q = function(c)
  return c.QuestLog.test
end
local ID = 'wayfinders_sight'
local function cast(c)
  c.types.Actor.activeSpells(c.self):add({ id = ID, effects = { 0 } })
end
local function face(c, dist)
  local p = c.nav.primary
  if not (p and p.wp) then
    c.log('no wp to face')
    return
  end
  c.log(
    string.format(
      'face wp kind=%s %.0f,%.0f,%.0f space=%s',
      tostring(p.wp.kind),
      p.wp.x,
      p.wp.y,
      p.wp.z,
      tostring(c.currentSpace())
    )
  )
  L.teleport(c, c.currentSpace(), p.wp.x, p.wp.y - dist, p.wp.z)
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
      if best and pcall(function()
        L.quests(c)[jid]:addJournalEntry(best)
      end) then
        started[jid] = true
        cnt = cnt + 1
      end
    end
  end
  c.log('started ' .. cnt .. ' quests')
end
t = 3
at(0, 'start', function(c)
  L.start(c, 'tr_mhattack', 10)
  L.start(c, 'ms_fargothring', 10)
  L.start(c, 'bm_morale', 10)
end)
at(2.5, 'select travel quest', function(c)
  L.select(c, 'tr_mhattack')
  cast(c)
end)
at(4, 'edge arrow (travel marker off-screen)', function(c)
  shot(c, 'hud_ext_edge')
end)
at(0.5, 'turn to path', function(c)
  c.self.controls.yawChange = 1.65
  c.log('turn yaw')
end)
at(2.5, 'dots trail shot', function(c)
  shot(c, 'hud_dots_trail')
end)
at(1.7, 'dots trail shot2', function(c)
  shot(c, 'hud_dots_trail2')
end)
at(0.5, 'face travel', function(c)
  face(c, 500)
end)
at(6, 'travel marker', function(c)
  shot(c, 'hud_travel')
end)
at(0.5, 'select ground quest', function(c)
  L.select(c, 'ms_fargothring')
end)
at(4, 'face ground', function(c)
  L.teleport(c, '@ext', -10560, -73150, 330)
  cast(c)
end)
at(6, 'ground marker + dots', function(c)
  shot(c, 'hud_ground_dots')
end)
at(1.7, 'dots later', function(c)
  shot(c, 'hud_ground_dots2')
end)
at(0.5, 'tp interior', function(c)
  local key = 'seyda neen, census and excise office'
  local n = c.world.space_nodes[key][1]
  L.teleport(c, key, c.world.node_x[n], c.world.node_y[n], c.world.node_z[n])
end)
at(6, 'face door', function(c)
  cast(c)
  face(c, 250)
end)
at(5, 'door marker interior', function(c)
  shot(c, 'hud_door_interior')
end)
local origRouter
at(0.5, 'no route sim', function(c)
  origRouter = c.nav.router
  c.nav.router = {
    route = function()
      return nil
    end,
  }
  c.nav.RouterModule = c.nav.RouterModule
  c.nav.sig = nil
end)
at(4, 'no route hud', function(c)
  shot(c, 'hud_noroute')
end)
at(0.5, 'cycle notice', function(c)
  c.cycle(1)
end)
at(0.6, 'notice', function(c)
  shot(c, 'notice_cycle')
end)
at(1.5, 'open', function(c)
  c.nav.router = origRouter
  c.nav.sig = nil
  L.teleport(c, '@ext', -10957, -72364, 322)
  c.QuestLog.open()
end)
at(3, 'win', function(c)
  shot(c, 'win_wide')
end)
at(0.5, 'tooltip', function(c)
  Q(c).tip('tr_mhattack')
end)
at(2, 'tip shot', function(c)
  shot(c, 'win_tooltip')
end)
at(1.5, 'tip hide', function(c)
  Q(c).hideTip()
end)
at(0.5, 'doc scroll', function(c)
  Q(c).jump('doc', 90)
end)
at(2.5, 'docscroll shot', function(c)
  shot(c, 'win_docscroll')
end)
at(0.5, 'narrow', function(c)
  c.QuestLog.setGeometry({ x = 20, y = 20, w = 700, h = 640 })
end)
at(2.5, 'narrow shot', function(c)
  shot(c, 'win_narrow')
end)
at(0.5, 'search', function(c)
  c.QuestLog.setGeometry({ x = 60, y = 40, w = 1000, h = 700 })
  c.QuestLog.setSearch('att')
end)
at(2.5, 'search shot', function(c)
  shot(c, 'win_search')
end)
at(0.5, 'close', function(c)
  c.QuestLog.setSearch('')
  c.QuestLog.close()
  startMany(c, 150)
end)
at(3, 'open 150', function(c)
  c.QuestLog.open()
end)
at(0.5, 'scroll', function(c)
  Q(c).jump('list', 900)
  Q(c).settle()
end)
at(2.5, '150 shot', function(c)
  shot(c, 'win_150_list')
end)
at(0.5, 'collapse', function(c)
  Q(c).key(K(c).Home)
  c.QuestLog.setGeometry({ x = 200, y = 60, w = 1200, h = 900 })
  Q(c).settle()
end)
at(2.5, 'wide 150 shot', function(c)
  shot(c, 'win_150_wide')
end)
at(0.5, 'close', function(c)
  c.QuestLog.close()
end)
at(2, 'end', function(c)
  c.log('scenario H complete')
end)
return { steps = steps }
