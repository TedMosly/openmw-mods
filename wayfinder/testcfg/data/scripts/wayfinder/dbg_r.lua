-- Scenario R: demo video (1280x720). Recorded with ffmpeg x11grab on :99.
local L = require('scripts.wayfinder.dbg_lib')
local camera = require('openmw.camera')
local B1 = { x = -18459, y = -16321, z = 182, yaw = 0.25 }
local win = { x = 50, y = 44, w = 1180, h = 632 }
local function mark(c, n)
  c.log('MARK ' .. n)
end
local function walk(c, secs, stop)
  local p = c.nav.primary
  local wp = p and p.wp
  if not wp then
    c.log('WALK no waypoint')
    return
  end
  c.log(
    string.format('WALK to %s "%s" %.0f,%.0f,%.0f', tostring(wp.kind), tostring(wp.label), wp.x, wp.y, wp.z)
  )
  c.self:sendEvent('WfWalk', { x = wp.x, y = wp.y, z = wp.z, secs = secs, stop = stop or 170 })
end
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

local NEXT = 'mv_skoomacorpse'
local K = require('openmw.input').KEY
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
        L.teleport(c, '@ext', B1.x, B1.y, B1.z, B1.yaw)
      end,
    },
    {
      at = 14,
      name = 'list',
      run = function(c)
        for _, g in ipairs(c.discover:hereUnstarted(c.currentAreaKey(), true)) do
          local st = c.discover.starts and c.discover.starts[g.id]
          c.log(
            string.format(
              'HERE %s | %s | %s | giver=%s space=%s',
              g.id,
              tostring(g.name or g.title),
              tostring(g.status),
              tostring(st and st.giver),
              tostring(st and st.space)
            )
          )
        end
      end,
    },
    {
      at = 15,
      name = 'scene1',
      run = function(c)
        mark(c, 'scene1')
        L.describe(c, 's1')
      end,
    },
    {
      at = 17,
      name = 'walk1',
      run = function(c)
        walk(c, 12, 420)
      end,
    },
    {
      at = 27,
      name = 'here',
      run = function(c)
        mark(c, 'scene2')
        c.QuestLog.toggleHere()
        c.QuestLog.setGeometry(win)
      end,
    },
    {
      at = 30,
      name = 'pick',
      run = function(c)
        pick(c, NEXT)
      end,
    },
    {
      at = 34,
      name = 'activate',
      run = function(c)
        c.QuestLog.actSetActive()
      end,
    },
    {
      at = 36,
      name = 'close',
      run = function(c)
        if c.QuestLog.isOpen() then
          c.QuestLog.toggleHere()
        end
      end,
    },
    {
      at = 37,
      name = 'scene3',
      run = function(c)
        mark(c, 'scene3')
        L.describe(c, 's3')
      end,
    },
    {
      at = 38.5,
      name = 'walk2',
      run = function(c)
        walk(c, 9, 420)
      end,
    },
    {
      at = 48,
      name = 'stop',
      run = function(c)
        c.self:sendEvent('WfWalkStop', {})
      end,
    },
    {
      at = 49,
      name = 'all',
      run = function(c)
        mark(c, 'scene4')
        c.QuestLog.open()
        c.QuestLog.setGeometry(win)
        c.QuestLog.setGroup('place')
        c.QuestLog.setFilter('here', false)
        c.QuestLog.setFilter('unstarted', true)
      end,
    },
    {
      at = 52,
      name = 'pg',
      run = function(c)
        c.QuestLog.onKey({ code = K.PageDown })
      end,
    },
    {
      at = 53.2,
      name = 'pg',
      run = function(c)
        c.QuestLog.onKey({ code = K.PageDown })
      end,
    },
    {
      at = 54.4,
      name = 'pg',
      run = function(c)
        c.QuestLog.onKey({ code = K.PageDown })
      end,
    },
    {
      at = 55.6,
      name = 'pg',
      run = function(c)
        c.QuestLog.onKey({ code = K.PageDown })
      end,
    },
    {
      at = 58,
      name = 'close',
      run = function(c)
        c.QuestLog.close()
      end,
    },
    {
      at = 60,
      name = 'end',
      run = function(c)
        mark(c, 'end')
        c.log('scenario R complete')
      end,
    },
  },
}
