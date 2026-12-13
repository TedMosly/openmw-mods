-- Scenario P: promo screenshots (1920x1080, day). WF_LANG=en|ru testcfg/capture.sh <out> 90
local L = require('scripts.wayfinder.dbg_lib')
local camera = require('openmw.camera')
local function shot(c, n)
  c.log('SHOT ' .. n)
end
--- Exterior road nodes within [dmin,dmax] of (tx,ty) in the given area, spread out; returns up to n { x,y,z,yaw }.
local function candidates(c, tx, ty, area, dmin, dmax, n, ideal)
  local w, P = c.world, c.discover.places
  local list = {}
  for i = 1, #w.node_x do
    if w.node_space[i] == '@ext' then
      local dx, dy = tx - w.node_x[i], ty - w.node_y[i]
      local d = math.sqrt(dx * dx + dy * dy)
      if d >= dmin and d <= dmax and P:areaOf('@ext', w.node_x[i], w.node_y[i]) == area then
        list[#list + 1] =
          { x = w.node_x[i], y = w.node_y[i], z = w.node_z[i], yaw = math.atan2(dx, dy), d = d }
      end
    end
  end
  table.sort(list, function(a, b)
    return math.abs(a.d - ideal) < math.abs(b.d - ideal)
  end)
  local out = {}
  for _, e in ipairs(list) do
    local ok = true
    for _, o in ipairs(out) do
      if (o.x - e.x) ^ 2 + (o.y - e.y) ^ 2 < 500 ^ 2 then
        ok = false
      end
    end
    if ok then
      out[#out + 1] = e
    end
    if #out >= n then
      break
    end
  end
  return out
end
local nearby = require('openmw.nearby')
local util = require('openmw.util')
local good = {}
local function go(c, e)
  local p = c.nav.primary
  local wp = p and p.wp
  if wp and not e.fixed then
    e.yaw = math.atan2(wp.x - e.x, wp.y - e.y)
    e.wp = wp
  end
  c.log(string.format('GO %.0f,%.0f,%.0f d=%.0f yaw=%.2f', e.x, e.y, e.z, e.d, e.yaw))
  L.teleport(c, '@ext', e.x, e.y, e.z, e.yaw)
end
local function pitch(_c, p)
  camera.setPitch(p)
end
--- After landing: free view ahead (no wall/rock in front of the camera) and line of sight to the waypoint.
local function _check(c, e, key)
  local pos = c.self.position
  local head = util.vector3(pos.x, pos.y, pos.z + 120)
  local function ray(dx, dy, dist)
    local to = head + util.vector3(dx, dy, 0) * dist
    local r = nearby.castRay(head, to, { ignore = c.self })
    return r.hit and (r.hitPos - head):length() or dist
  end
  local fx, fy = math.sin(e.yaw), math.cos(e.yaw)
  local ahead = ray(fx, fy, 900)
  local left, right = ray(-fy, fx, 120), ray(fy, -fx, 120)
  local los = true
  if e.wp then
    local tgt = util.vector3(e.wp.x, e.wp.y, e.wp.z + 100)
    local r = nearby.castRay(head, tgt, { ignore = c.self })
    los = (not r.hit) or (r.hitPos - tgt):length() < 300
  end
  local ok = ahead >= 600 and left >= 110 and right >= 110 and los
  good[key] = ok
  c.log(
    string.format(
      'CHECK %s ahead=%.0f left=%.0f right=%.0f los=%s z=%.0f -> %s',
      key,
      ahead,
      left,
      right,
      tostring(los),
      pos.z,
      ok and 'OK' or 'blocked'
    )
  )
end
local function _firstExt(c)
  local p = c.nav.primary
  if p then
    for _, s in ipairs(p.route.steps) do
      if s.space == '@ext' then
        return s
      end
    end
  end
end

local function _pool(c, tx, ty, area, dmin, dmax, n)
  local out = {}
  for _, ideal in ipairs({ 800, 1000, 1200, 1400, 1700, 2000, 2400, 2800 }) do
    for _, e in ipairs(candidates(c, tx, ty, area, dmin, dmax, 6, ideal)) do
      local dup = false
      for _, o in ipairs(out) do
        if (o.x - e.x) ^ 2 + (o.y - e.y) ^ 2 < 200 ^ 2 then
          dup = true
        end
      end
      if not dup then
        out[#out + 1] = e
      end
    end
  end
  while #out > n do
    table.remove(out)
  end
  return out
end
local B1 = { x = -18459, y = -16321, z = 182, d = 1528, yaw = 0.25, fixed = true }
local win = { x = 180, y = 140, w = 1560, h = 800 }
local function pick(c, id)
  local list = c.discover:hereUnstarted(c.currentAreaKey(), true)
  for _, g in ipairs(list) do
    if g.id == id then
      c.log('PICK ' .. id)
      c.QuestLog.select(id)
      return
    end
  end
  c.log('PICK missing ' .. id .. ' of ' .. #list)
end
return {
  steps = {
    {
      at = 2,
      name = 'setup',
      run = function(c)
        camera.showCrosshair(false)
        c.storage.playerSection('SettingsWayfinderDisplay'):set('pathMode', 'always')
        c.core.sendGlobalEvent('WfHour', { h = 11.5 })
        L.start(c, 'a1_1_findspymaster', 5)
        L.start(c, 'fg_rathunt', 50)
        L.start(c, 'tr_mhattack', 10)
        L.finish(c, 'ms_fargothring')
        L.finish(c, 'ms_lookout')
      end,
    },
    {
      at = 4,
      name = 'select',
      run = function(c)
        L.select(c, 'fg_rathunt')
      end,
    },
    {
      at = 6,
      name = 'tp',
      run = function(c)
        go(c, B1)
      end,
    },
    {
      at = 7,
      name = 'pitch',
      run = function(c)
        pitch(c, 0.08)
      end,
    },
    {
      at = 16,
      name = 'here',
      run = function(c)
        c.QuestLog.toggleHere()
        c.QuestLog.setGeometry(win)
      end,
    },
    {
      at = 18,
      name = 'pick',
      run = function(c)
        pick(c, 'mv_skoomacorpse')
      end,
    },
    {
      at = 21,
      name = 'shot',
      run = function(c)
        shot(c, 'here_a')
      end,
    },
    {
      at = 23,
      name = 'shot',
      run = function(c)
        shot(c, 'here_b')
      end,
    },
    {
      at = 24,
      name = 'diamonds',
      run = function(c)
        pick(c, 'tg_diamonds')
      end,
    },
    {
      at = 27,
      name = 'shot',
      run = function(c)
        shot(c, 'diamonds')
      end,
    },
    {
      at = 28,
      name = 'close',
      run = function(c)
        c.QuestLog.toggleHere()
      end,
    },
    {
      at = 29,
      name = 'end',
      run = function(c)
        c.log('scenario P complete')
      end,
    },
  },
}
