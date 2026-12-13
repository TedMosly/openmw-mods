-- TEST ONLY: walks the player along the navmesh path to a point (for demo recordings).
local self = require('openmw.self')
local nearby = require('openmw.nearby')
local util = require('openmw.util')
local I = require('openmw.interfaces')
local camera = require('openmw.camera')
local types = require('openmw.types')
local W = { on = false, t = 0, path = nil }
local function norm(a)
  while a > math.pi do
    a = a - 2 * math.pi
  end
  while a < -math.pi do
    a = a + 2 * math.pi
  end
  return a
end
local function stop(why)
  if W.on then
    print('[Wayfinder][test] walk stop: ' .. why)
  end
  W.on = false
  self.controls.movement = 0
  self.controls.yawChange = 0
  self.controls.run = false
  pcall(function()
    I.Controls.overrideMovementControls(false)
  end)
end
return {
  eventHandlers = {
    WfWalk = function(d)
      W.on = true
      W.target = util.vector3(d.x, d.y, d.z)
      W.stopAt = d.stop or 150
      W.run = d.run ~= false
      W.t = 0
      W.path = nil
      W.life = d.secs or 30
      pcall(function()
        I.Controls.overrideMovementControls(true)
      end)
      print('[Wayfinder][test] walk start')
    end,
    WfWalkStop = function()
      stop('event')
    end,
    WfTurn = function(d)
      W.turn = { yaw = d.yaw, rate = d.rate or 1.2 }
    end,
  },
  engineHandlers = {
    onFrame = function(dt)
      if dt <= 0 then
        return
      end
      camera.setPitch(W.pitch or 0.06)
      if W.turn and not W.on then
        local diff = norm(W.turn.yaw - self.rotation:getYaw())
        if math.abs(diff) < 0.01 then
          W.turn = nil
          self.controls.yawChange = 0
        else
          local m = W.turn.rate * dt
          self.controls.yawChange = math.max(-m, math.min(m, diff))
        end
        return
      end
      if not W.on then
        return
      end
      W.life = W.life - dt
      local pos = self.position
      local dxy = util.vector2(W.target.x - pos.x, W.target.y - pos.y):length()
      if dxy < W.stopAt or W.life <= 0 then
        stop(dxy < W.stopAt and 'arrived' or 'timeout')
        return
      end
      W.t = W.t - dt
      if W.t <= 0 or not W.path then
        W.t = 0.5
        local opts
        local okb, b = pcall(function()
          return types.Actor.getPathfindingAgentBounds(self)
        end)
        if okb and b then
          opts = { agentBounds = b }
        end
        local ok, _status, path = pcall(nearby.findPath, pos, W.target, opts)
        W.path = (ok and path and #path > 1) and path or nil
      end
      local aim = W.target
      if W.path then
        for i = 1, #W.path do
          local q = W.path[i]
          if util.vector2(q.x - pos.x, q.y - pos.y):length() > 130 then
            aim = q
            break
          end
        end
      end
      local want = math.atan2(aim.x - pos.x, aim.y - pos.y)
      local diff = norm(want - self.rotation:getYaw())
      local m = 2.2 * dt
      self.controls.yawChange = math.max(-m, math.min(m, diff * 5 * dt))
      self.controls.run = W.run
      self.controls.movement = (math.abs(diff) < 1.0) and 1 or 0
    end,
  },
}
