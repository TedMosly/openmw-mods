-- Pixel-scrolling viewport with virtualised blocks and a native-looking scrollbar.
--
-- Structure (one ui element per scroll view, so scrolling only updates this sub-tree):
--   root Widget (size W x H)
--     viewport Widget (size (W-bar) x H)           <- children are clipped to it by MyGUI (child attach style)
--       content Widget (size (W-bar) x total)      <- position = (0, -offset); rows are absolutely positioned in it
--     [cover strips]                               <- optional opaque strips, fallback if clipping were not applied
--     scrollbar column: up arrow, track (groove + thumb), down arrow
-- Only rows intersecting the viewport (+ buffer) exist as children. Rows are built by `build(i, width)` which returns a
-- layout table; the row's `position` is set here. Rows are cached while they stay visible so callers can mutate them
-- in place (hover/selection) and call `sv:update()`.
local ui = require('openmw.ui')
local util = require('openmw.util')
local I = require('openmw.interfaces')
local async = require('openmw.async')
local input = require('openmw.input')
local core = require('openmw.core')
local Scroll = require('scripts.wayfinder.logic.scroll')

local v2 = util.vector2
local SV = {}
SV.__index = SV

SV.BAR_W = 18
SV.ARROW = 16
SV.coverStrips = false -- global fallback switch (see settings: quest window cover strips)

local TEX = {}
local function tex(path)
  local t = TEX[path]
  if not t then
    t = ui.texture({ path = path })
    TEX[path] = t
  end
  return t
end

local function cb(self, fn)
  return async:callback(function(...)
    local ok, err = pcall(fn, ...)
    if not ok and self.log then
      self.log('scrollview callback error: ' .. tostring(err))
    end
  end)
end

--- o = { width, height, step=36, buffer=160, slack=0, tau=0.06, colors={normal=,over=,groove=,cover=}, log=fn,
---       onHover=function(sv, bool), timing=function(label, ms) }
function SV.new(o)
  local self = setmetatable({}, SV)
  self.w, self.h = o.width or 200, o.height or 200
  self.step = o.step or 36
  self.buffer = o.buffer or 160
  self.slack = o.slack or 0
  self.tau = o.tau or 0.06
  self.colors = o.colors or {}
  self.log = o.log
  self.onHover = o.onHover
  self.timing = o.timing
  self.heights, self.tops, self.total = {}, {}, 0
  self.build = function()
    return { props = {} }
  end
  self.off, self.target = 0, 0
  self.first, self.last = 1, 0
  self.rows = {}
  self.drag, self.repeatState = nil, nil
  self.focused = false
  self.hovered = false
  self.pxScale = o.pxScale or 1

  local colNormal = self.colors.normal or util.color.rgb(0.79, 0.65, 0.38)
  self.colNormal = colNormal
  self.colOver = self.colors.over or util.color.rgb(0.87, 0.79, 0.62)

  local vw = self.w - SV.BAR_W
  self.content = { props = { size = v2(vw, 0), position = v2(0, 0) }, content = ui.content({}) }
  self.viewport = { props = { size = v2(vw, self.h) }, content = ui.content({ self.content }) }

  local BW, AR = SV.BAR_W, SV.ARROW
  local function arrow(path, dir)
    return {
      type = ui.TYPE.Image,
      props = {
        resource = tex(path),
        size = v2(BW - 4, AR - 2),
        position = v2(2, 2),
        color = util.color.rgb(1, 1, 1),
      },
      events = {
        mousePress = cb(self, function(e)
          if e.button ~= 1 then
            return
          end
          self:scrollBy(dir * self.step, true)
          self.repeatState = { dir = dir, t = 0, fired = false }
        end),
        mouseRelease = cb(self, function()
          self.repeatState = nil
        end),
        focusGain = cb(self, function()
          self.arrowTint(dir, true)
        end),
        focusLoss = cb(self, function()
          self.arrowTint(dir, false)
        end),
      },
    }
  end
  self.up = arrow('textures/omw_menu_scroll_up.dds', -1)
  self.down = arrow('textures/omw_menu_scroll_down.dds', 1)
  local normal = util.color.rgb(1, 1, 1)
  self.arrowTint = function(dir, on)
    local el = (dir < 0) and self.up or self.down
    el.props.color = on and util.color.rgb(1.0, 0.9, 0.7) or normal
    self.element:update()
  end
  -- groove: native solid box, full column height
  self.grooveInner = { props = { size = v2(BW - 4, self.h - 4) } }
  self.groove = {
    template = I.MWUI.templates.boxSolid,
    props = { position = v2(0, 0) },
    content = ui.content({ self.grooveInner }),
  }
  self.down.props.position = v2(2, self.h - AR)
  -- thumb: native thin box around a tan texture
  self.thumbImg = {
    type = ui.TYPE.Image,
    props = {
      resource = tex('textures/omw_menu_scroll_center_v.dds'),
      tileV = true,
      tileH = false,
      size = v2(BW - 8, 16),
    },
  }
  self.thumb = {
    template = I.MWUI.templates.box,
    props = { position = v2(2, AR) },
    content = ui.content({ self.thumbImg }),
    events = {
      mousePress = cb(self, function(e)
        if e.button ~= 1 then
          return
        end
        self.drag = { off = self.off, accum = 0 }
        input.getMouseMoveY() -- reset the delta baseline
        self.target = self.off
      end),
      mouseRelease = cb(self, function()
        self.drag = nil
      end),
    },
  }
  self.track = {
    props = { position = v2(2, AR), size = v2(BW - 4, math.max(0, self.h - 2 * AR)) },
    events = {
      mousePress = cb(self, function(e)
        if e.button ~= 1 then
          return
        end
        local t = Scroll.thumb(self.total, self.h, self.off, self.h - 2 * SV.ARROW, 18)
        local dir = Scroll.trackClick(e.offset.y, t.y, t.h)
        if dir ~= 0 then
          self:scrollBy(dir * (self.h - self.step), true)
        end
      end),
    },
  }
  self.bar = {
    props = { position = v2(vw, 0), size = v2(BW, self.h), visible = false },
    content = ui.content({ self.groove, self.track, self.thumb, self.up, self.down }),
  }

  local rootContent = { self.viewport }
  if SV.coverStrips then
    local strip = function(y)
      return {
        type = ui.TYPE.Image,
        props = {
          resource = tex('white'),
          position = v2(0, y),
          size = v2(vw, self.buffer),
          color = self.colors.cover or util.color.rgb(0.02, 0.02, 0.02),
          alpha = 1,
        },
      }
    end
    self.coverTop, self.coverBottom = strip(-self.buffer), strip(self.h)
    rootContent[#rootContent + 1] = self.coverTop
    rootContent[#rootContent + 1] = self.coverBottom
  end
  rootContent[#rootContent + 1] = self.bar
  self.root = {
    props = { size = v2(self.w, self.h), position = v2(0, 0) },
    content = ui.content(rootContent),
    events = {
      mouseMove = cb(self, function(_e)
        self:_setHover(true)
      end),
      focusGain = cb(self, function()
        self:_setHover(true)
      end),
      focusLoss = cb(self, function()
        self:_setHover(false)
      end),
      mouseRelease = cb(self, function()
        self.drag = nil
        self.repeatState = nil
      end),
    },
  }
  -- The scroll view is embedded in a host element (the window); it only asks the host to update.
  self.element = {
    update = function()
      local h = self.host
      if h then
        h:update()
      end
    end,
    destroy = function() end,
  }
  return self
end

function SV:_setHover(v)
  if self.hovered ~= v then
    self.hovered = v
    if self.onHover then
      self.onHover(self, v)
    end
  end
end

--- Thumb drag is driven by polled mouse deltas (input.getMouseMoveY) while button 1 is held, so it keeps working
-- when the cursor leaves the thumb or the window (mouseMove is only delivered over widgets).
function SV:_dragBy(dyPixels)
  local track = self.h - 2 * SV.ARROW
  local t = Scroll.thumb(self.total, self.h, self.drag.off, track, 18)
  if t.travel <= 0 then
    return
  end
  self.drag.accum = (self.drag.accum or 0) + dyPixels / (self.pxScale or 1)
  local off =
    Scroll.clampOffset(self.drag.off + self.drag.accum * (self.total - self.h) / t.travel, self.total, self.h)
  self.target = off
  self:_apply(off)
end

function SV:needsBar()
  return Scroll.needsBar(self.total, self.h, self.slack)
end

function SV:_updateBar()
  local need = self:needsBar()
  self.bar.props.visible = need
  if need then
    local track = self.h - 2 * SV.ARROW
    local t = Scroll.thumb(self.total, self.h, self.off, track, 18)
    self.thumbImg.props.size = v2(SV.BAR_W - 8, math.max(4, math.floor(t.h) - 4))
    self.thumb.props.position = v2(2, SV.ARROW + math.floor(t.y))
  end
end

--- (Re)build the children for the current range. Rows that stay visible keep their layout table.
function SV:_rebuildRows()
  local f, l = Scroll.visibleRange(self.tops, self.heights, self.off, self.h, self.buffer)
  local newRows, list = {}, {}
  for i = f, l do
    local row = self.rows[i]
    if not row then
      row = self.build(i, self.w - SV.BAR_W)
      row.props = row.props or {}
      row.props.position = v2(0, self.tops[i])
      row.props.size = v2(self.w - SV.BAR_W, self.heights[i])
    end
    newRows[i] = row
    list[#list + 1] = row
  end
  self.rows = newRows
  self.first, self.last = f, l
  self.content.content = ui.content(list)
end

function SV:_apply(off)
  local t0 = core.getRealTime()
  off = Scroll.clampOffset(off, self.total, self.h)
  local oldF, oldL = self.first, self.last
  self.off = off
  self.content.props.position = v2(0, -math.floor(off + 0.5))
  local f, l = Scroll.visibleRange(self.tops, self.heights, off, self.h, self.buffer)
  if f ~= oldF or l ~= oldL then
    self:_rebuildRows()
  end
  self:_updateBar()
  self.element:update()
  if self.timing then
    self.timing('scroll', (core.getRealTime() - t0) * 1000)
  end
end

--- Replace the content. `heights` is an array of block heights; `build(i, width)` returns the block layout.
function SV:setItems(heights, build, keepOffset)
  local t0 = core.getRealTime()
  self.heights, self.build = heights, build
  self.tops, self.total = Scroll.layout(heights)
  self.rows = {}
  self.content.props.size = v2(self.w - SV.BAR_W, self.total)
  local off = keepOffset and Scroll.clampOffset(self.off, self.total, self.h) or 0
  self.off, self.target = off, off
  self.first, self.last = 1, 0
  self.content.props.position = v2(0, -math.floor(off + 0.5))
  self:_rebuildRows()
  self:_updateBar()
  self.element:update()
  if self.timing then
    self.timing('setItems(' .. #heights .. ')', (core.getRealTime() - t0) * 1000)
  end
end

function SV:setSize(w, h)
  self.w, self.h = w, h
  local vw = w - SV.BAR_W
  self.root.props.size = v2(w, h)
  self.viewport.props.size = v2(vw, h)
  self.content.props.size = v2(vw, self.total)
  self.bar.props.position = v2(vw, 0)
  self.bar.props.size = v2(SV.BAR_W, h)
  self.track.props.size = v2(SV.BAR_W - 4, math.max(0, h - 2 * SV.ARROW))
  self.grooveInner.props.size = v2(SV.BAR_W - 4, h - 4)
  self.down.props.position = v2(2, h - SV.ARROW)
  if self.coverBottom then
    self.coverBottom.props.position = v2(0, h)
    self.coverTop.props.size = v2(vw, self.buffer)
    self.coverBottom.props.size = v2(vw, self.buffer)
  end
  self.off = Scroll.clampOffset(self.off, self.total, h)
  self.target = self.off
end

function SV:setPosition(x, y)
  self.root.props.position = v2(x, y)
end
function SV:setVisible(v)
  self.root.props.visible = v
end

--- Rebuild rows (e.g. after widths changed) keeping the offset.
function SV:rebuild()
  self.rows = {}
  self:_rebuildRows()
  self:_updateBar()
  self.element:update()
end

function SV:update()
  self.element:update()
end
function SV:rowLayout(i)
  return self.rows[i]
end

--- Scroll by `px`. immediate = jump (still redrawn once); otherwise the wheel/animation path.
function SV:scrollBy(px, animate)
  local t = Scroll.clampOffset(self.target + px, self.total, self.h)
  self.target = t
  if not animate then
    self:_apply(t)
  end
end

function SV:scrollTo(off, animate)
  self.target = Scroll.clampOffset(off, self.total, self.h)
  if not animate then
    self:_apply(self.target)
  end
end

--- Wheel notches: positive = up.
function SV:wheel(ticks)
  self.target = Scroll.wheelTarget(self.target, ticks, self.step, self.total, self.h)
end

function SV:page(dir)
  self:scrollBy(dir * math.max(self.step, self.h - self.step), true)
end
function SV:home()
  self:scrollTo(0, true)
end
function SV:finish()
  self:scrollTo(self.total, true)
end

--- Make block i visible with minimal movement.
function SV:ensureVisible(i, margin, animate)
  if not self.tops[i] then
    return
  end
  local off = Scroll.ensureVisible(self.target, self.h, self.tops[i], self.heights[i], margin or 0)
  if off ~= self.target then
    self:scrollTo(off, animate)
  end
end

--- Per-frame: animation, arrow auto-repeat, drag safety, gamepad stick. Runs while the game is paused (onFrame).
function SV:onFrame(dt)
  local pressed = input.isMouseButtonPressed(1)
  if not pressed then
    self.drag, self.repeatState = nil, nil
  end
  local r = self.repeatState
  if r then
    r.t = r.t + dt
    local delay = r.fired and 0.05 or 0.35
    if r.t >= delay then
      r.t = 0
      r.fired = true
      self.target = Scroll.clampOffset(self.target + r.dir * self.step * 0.5, self.total, self.h)
    end
  end
  if self.focused and self.padEnabled then
    local ok, v = pcall(input.getAxisValue, input.CONTROLLER_AXIS.RightY)
    if ok and v and math.abs(v) > 0.25 then
      self.target = Scroll.clampOffset(self.target + v * 900 * dt, self.total, self.h)
    end
  end
  if self.drag then
    local dy = input.getMouseMoveY()
    if dy ~= 0 then
      self:_dragBy(dy)
    end
  end
  if self.off ~= self.target and not self.drag then
    local nxt = Scroll.animate(self.off, self.target, dt, self.tau)
    if nxt ~= self.off then
      self:_apply(nxt)
    end
  end
end

function SV:destroy()
  if self.element then
    self.element:destroy()
  end
  self.element = nil
end

return SV
