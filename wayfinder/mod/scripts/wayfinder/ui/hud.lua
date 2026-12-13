-- HUD: compass bar, floating world marker, path dots.
-- One root element on the HUD layer, created once. All children are pooled and mutated in place; `update` only
-- sets props and calls element:update() (throttled by the caller).
local ui = require('openmw.ui')
local util = require('openmw.util')
local camera = require('openmw.camera')
local core = require('openmw.core')
local Compass = require('scripts.wayfinder.logic.compass')
local Measure = require('scripts.wayfinder.logic.measure')
local Caption = require('scripts.wayfinder.logic.caption')
local Text = require('scripts.wayfinder.logic.text')
local Dots = require('scripts.wayfinder.logic.dots')

local TPL = require('openmw.interfaces').MWUI.templates
local FS = (TPL.textNormal.props and TPL.textNormal.props.textSize) or 16 -- native default font size
local BAR_H = math.floor(FS * 2.9) -- bar height scales with the native font size
local LINE_H = math.ceil(FS * 1.3)
local MAX_HINT_LINES = 2
local CONT_H = BAR_H + (1 + MAX_HINT_LINES) * LINE_H + 14 -- the container must include the text lines below the bar (children are clipped)

local v2, v3 = util.vector2, util.vector3
local TEX = 'textures/wayfinder/'

local SPAN = math.pi -- visible compass span (180 degrees)
local TICKS, LABELS, SECONDARY, DOTS = 25, 9, 3, 30
local CAMERA_Z_OFFSET = 40 -- raise world marker above the waypoint

--- OpenMW UI elements returned by ui.create.
---@class WayfinderElement
---@field layout table
---@field update fun(self: WayfinderElement)
---@field destroy fun(self: WayfinderElement)

local Hud = {}
local S = {
  dbg = {},
  ---@type WayfinderElement?
  el = nil,
  layerName = 'HUD',
  normalized = nil,
  built = false,
  barW = 0,
  layerSize = v2(1920, 1080),
  screen = v2(1920, 1080),
}

local function texture(name)
  return ui.texture({ path = TEX .. name .. '.tga' })
end
local tex

local function safeColor(gmst, fallback)
  local ok, c = pcall(function()
    return util.color.commaString(core.getGMST(gmst))
  end)
  if ok and c then
    return c
  end
  return fallback
end

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  elseif v > hi then
    return hi
  end
  return v
end

local function image(name, size, color, alpha)
  return {
    type = ui.TYPE.Image,
    props = {
      resource = tex[name],
      size = size,
      anchor = v2(0.5, 0.5),
      position = v2(0, 0),
      visible = false,
      color = color or util.color.rgb(1, 1, 1),
      alpha = alpha or 1,
    },
  }
end

local function text(size, color, anchor)
  return {
    type = ui.TYPE.Text,
    props = {
      text = '',
      textSize = size,
      textColor = color,
      textShadow = true,
      textShadowColor = util.color.rgb(0, 0, 0),
      anchor = anchor or v2(0.5, 0),
      position = v2(0, 0),
      visible = false,
    },
  }
end

--- Build the element (call once). Safe to call again after destroy.
function Hud.create()
  if S.el then
    return S.el
  end
  tex = tex
    or {
      strip = texture('strip'),
      shadow = texture('shadow'),
      left = texture('finial_left'),
      right = texture('finial_right'),
      marker = texture('marker'),
      float = texture('marker_float'),
      door = texture('marker_door'),
      travel = texture('marker_travel'),
      dot = texture('dot'),
      note = texture('act_note'),
      wait = texture('act_wait'),
      arrowL = texture('arrow_left'),
      arrowR = texture('arrow_right'),
      up = texture('caret_up'),
      down = texture('caret_down'),
      white = ui.texture({ path = 'white' }),
    }
  S.colNormal = safeColor('FontColor_color_normal', util.color.rgb(0.79, 0.65, 0.38))
  S.colHeader = safeColor('FontColor_color_header', util.color.rgb(0.87, 0.77, 0.52))
  S.colPrimary = util.color.rgb(1.0, 0.84, 0.48) -- warm quest gold
  S.colDoor = util.color.rgb(1.0, 0.95, 0.8)
  S.colSecondary = util.color.rgb(0.85, 0.85, 0.85)
  S.colOver = safeColor('FontColor_color_normal_over', util.color.rgb(0.87, 0.79, 0.62))

  local bar = {}
  local black = util.color.rgb(0.045, 0.032, 0.02)
  local function decoration(name, color, alpha)
    local item = image(name, v2(1, 1), color, alpha)
    item.props.visible = true
    bar[#bar + 1] = item
    return item.props
  end
  S.back = decoration('shadow', black, 0.73)
  S.back.anchor = v2(0.5, 0)
  S.scale = decoration('strip', S.colHeader, 0.95)
  S.left = decoration('left', S.colPrimary, 1)
  S.right = decoration('right', S.colPrimary, 1)
  S.needle = decoration('down', S.colPrimary, 1)
  S.needle.size = v2(16, 8)
  S.ticks = {}
  for i = 1, TICKS do
    local t = {
      type = ui.TYPE.Image,
      props = {
        resource = tex.white,
        size = v2(2, 6),
        anchor = v2(0.5, 1),
        position = v2(0, BAR_H - 3),
        visible = false,
        color = S.colHeader,
      },
    }
    S.ticks[i] = t
    bar[#bar + 1] = t
  end
  S.labels = {}
  for i = 1, LABELS do
    local l = text(FS, S.colHeader, v2(0.5, 0.5))
    S.labels[i] = l
    bar[#bar + 1] = l
  end
  S.secondary = {}
  for i = 1, SECONDARY do
    local m = image('marker', v2(14, 14), S.colSecondary, 0.8)
    S.secondary[i] = m
    bar[#bar + 1] = m
  end
  S.primary = image('marker', v2(22, 22), S.colPrimary)
  bar[#bar + 1] = S.primary
  S.caretUp = image('up', v2(12, 7), S.colPrimary)
  S.caretDown = image('down', v2(12, 7), S.colPrimary)
  bar[#bar + 1] = S.caretUp
  bar[#bar + 1] = S.caretDown
  S.title = text(FS + 1, S.colPrimary)
  S.line = text(FS, util.color.rgb(0.96, 0.9, 0.77))
  S.line.props.autoSize = false
  S.line.props.wordWrap = true
  S.line.props.multiline = true
  S.line.props.textAlignH = ui.ALIGNMENT.Center
  S.hintIcon = image('wait', v2(16, 16), S.colOver)
  S.hintIcon.props.anchor = v2(1, 0)
  bar[#bar + 1] = S.hintIcon
  bar[#bar + 1] = S.title
  bar[#bar + 1] = S.line
  S.compass = {
    props = {
      relativePosition = v2(0.5, 0),
      anchor = v2(0.5, 0),
      position = v2(0, 10),
      size = v2(500, CONT_H),
      visible = false,
    },
    content = ui.content(bar),
  }

  S.marker = image('float', v2(26, 36), S.colPrimary)
  S.marker.props.anchor = v2(0.5, 1)
  S.markerBack = {
    type = ui.TYPE.Image,
    props = {
      resource = tex.shadow,
      color = black,
      alpha = 0.86,
      anchor = v2(0.5, 0),
      size = v2(50, LINE_H),
      visible = false,
    },
  }
  S.markerText = text(FS, S.colPrimary)
  S.dots = {}
  local world = {}
  for i = 1, DOTS do
    local d = image('dot', v2(12, 12), util.color.rgb(1.0, 0.9, 0.55), 0.8)
    S.dots[i] = d
    world[#world + 1] = d
  end
  world[#world + 1] = S.marker
  world[#world + 1] = S.markerBack
  S.edge = image('arrowR', v2(30, 30), S.colPrimary)
  S.edgeText = text(FS, S.colPrimary)
  S.edgeText.props.anchor = v2(0.5, 0)
  world[#world + 1] = S.edge
  world[#world + 1] = S.edgeText
  world[#world + 1] = S.markerText

  S.el = ui.create({
    layer = S.layerName,
    props = { relativeSize = v2(1, 1), visible = true },
    content = ui.content({
      {
        props = { relativeSize = v2(1, 1) },
        content = ui.content(world),
      },
      S.compass,
    }),
  })
  S.built = true
  return S.el
end

function Hud.destroy()
  if S.el then
    S.el:destroy()
  end
  S.el = nil
end

--- Check that nested layout tables reached through element.layout are the very tables we mutate (debug aid).
function Hud.identityCheck()
  if not S.el then
    return 'no element'
  end
  local ok, res = pcall(function()
    local c = S.el.layout.content[2]
    return rawequal(c, S.compass) and 'same-table' or 'copied-table'
  end)
  return ok and res or ('error: ' .. tostring(res))
end

local function refreshMetrics()
  local screen = ui.screenSize()
  S.screen = screen
  local ok, size = pcall(function()
    local idx = ui.layers.indexOf(S.layerName)
    return idx and ui.layers[idx].size or nil
  end)
  S.layerSize = (ok and size) or screen
end

local function hideAll()
  S.compass.props.visible = false
  S.marker.props.visible = false
  S.markerText.props.visible = false
  S.markerBack.props.visible = false
  S.edge.props.visible, S.edgeText.props.visible = false, false
  for _, d in ipairs(S.dots) do
    d.props.visible = false
  end
end

--- Convert camera.worldToViewportVector output to HUD layer coordinates (auto-detects normalised vs pixels).
local function project(p, cpos, fwd)
  if S.normalized == nil then
    local ok, s = pcall(
      camera.worldToViewportVector,
      v3(cpos.x + fwd.x * 500, cpos.y + fwd.y * 500, cpos.z + fwd.z * 500)
    )
    if ok and s then
      S.normalized = (math.abs(s.x) <= 2 and math.abs(s.y) <= 2)
    end
  end
  local v = camera.worldToViewportVector(p)
  local x, y = v.x, v.y
  if S.normalized then
    x, y = x * S.screen.x, y * S.screen.y
  end
  return x * S.layerSize.x / S.screen.x, y * S.layerSize.y / S.screen.y, v.z
end

local function updateTicks(yaw, barW, pad, mid)
  local ticks = Compass.ticks(yaw, SPAN, barW, 15)
  local ti, li = 0, 0
  for _, t in ipairs(ticks) do
    if t.kind == 'minor' or t.kind == 'inter' or t.kind == 'cardinal' then
      ti = ti + 1
      local tk = S.ticks[ti]
      if tk then
        tk.props.visible = true
        tk.props.position = v2(pad + t.x, mid)
        tk.props.size = v2(t.kind == 'cardinal' and 2 or 1, t.kind == 'minor' and 4 or 7)
        tk.props.alpha = Compass.edgeFade(t.x, barW) * ((t.kind == 'minor') and 0.7 or 1)
      end
    end
    if t.label then
      li = li + 1
      local lb = S.labels[li]
      if lb then
        lb.props.visible = true
        lb.props.text = Compass.dirNames[t.label] or t.label
        lb.props.textSize = (t.kind == 'cardinal') and (FS + 2) or FS
        lb.props.textColor = (t.label == 'N') and S.colPrimary
          or ((t.kind == 'cardinal') and S.colHeader or S.colNormal)
        lb.props.position = v2(pad + t.x, mid * 0.46)
        lb.props.alpha = Compass.edgeFade(t.x, barW)
      end
    end
  end
  for i = ti + 1, TICKS do
    S.ticks[i].props.visible = false
  end
  for i = li + 1, LABELS do
    S.labels[i].props.visible = false
  end
end

local function updatePrimary(view, cpos, yaw, barW, pad, mid)
  local P = view.player
  local wp = view.wp
  S.caretUp.props.visible, S.caretDown.props.visible = false, false
  if wp then
    local rel = Compass.relative(Compass.bearing(cpos.x, cpos.y, wp.x, wp.y), yaw)
    local x, _off, a = Compass.place(rel, SPAN, barW, 0.5)
    x = clamp(x, 13, barW - 13)
    S.dbg.compassX, S.dbg.rel = x, rel
    local pm = S.primary.props
    pm.visible = true
    pm.position = v2(pad + x, mid)
    pm.alpha = a
    local door = (wp.kind == 'door')
    local trav = (wp.kind == 'travel' or wp.kind == 'teleport')
    pm.resource = trav and tex.travel or (door and tex.door or tex.marker)
    pm.color = (door or trav) and S.colDoor or S.colPrimary
    local dz = wp.z - (P and P.z or cpos.z)
    local horiz = Compass.dist2d(P and P.x or cpos.x, P and P.y or cpos.y, wp.x, wp.y)
    local vert = Compass.vertical(dz, horiz)
    local caret = v2(pad + x + (x > barW - 28 and -16 or 16), mid)
    if vert == 'up' then
      S.caretUp.props.visible = true
      S.caretUp.props.position = caret
      S.caretUp.props.alpha = a
    elseif vert == 'down' then
      S.caretDown.props.visible = true
      S.caretDown.props.position = caret
      S.caretDown.props.alpha = a
    end
  else
    S.primary.props.visible = false
  end
end

local function updateSecondary(view, cpos, yaw, barW, pad, mid)
  local wp = view.wp
  local sn = 0
  if view.showSecondary then
    for _, sp in ipairs(view.secondary or {}) do
      if sn == SECONDARY then
        break
      end
      local rel = Compass.relative(Compass.bearing(cpos.x, cpos.y, sp.x, sp.y), yaw)
      local x, _, a = Compass.place(rel, SPAN, barW, 0.35)
      x = pad + clamp(x, 9, barW - 9)
      -- Give the selected bearing and its elevation cue priority.
      local clear = not wp or math.abs(x - S.primary.props.position.x) > 25
      for j = 1, sn do
        if math.abs(x - S.secondary[j].props.position.x) < 13 then
          clear = false
        end
      end
      if clear then
        sn = sn + 1
        local m = S.secondary[sn].props
        m.visible, m.position, m.alpha = true, v2(x, mid), 0.8 * a
      end
    end
  end
  for i = sn + 1, SECONDARY do
    S.secondary[i].props.visible = false
  end
end

local function updateCaption(view, width, center, barW)
  local P, wp = view.player, view.wp

  local suffix, place = '', ''
  if view.noRoute then
    suffix = '  [' .. (view.noRouteText or 'No route found') .. ']'
  elseif wp and P then
    if not wp.final then
      place = Text.safe(wp.place or wp.label or '')
    end
    if not view.showMarker then
      suffix = '  [' .. Compass.formatDistance(Compass.dist3d(P, wp), view.units) .. ']'
    end
  end
  local maxW = math.floor(width * 0.84)
  local lineW = maxW - (view.hintIcon and 40 or 0)
  local title = S.title.props
  title.text = Measure.truncate(Text.safe(view.title or ''), maxW, FS + 1)
  title.visible, title.position = title.text ~= '', v2(center, BAR_H + 2)
  local y = BAR_H + 2 + (title.visible and LINE_H or 0)
  local hint = view.hint or ''
  local kind = wp and wp.kind
  local cap = S.caption
  if
    not cap
    or cap.width ~= lineW
    or cap.kind ~= kind
    or cap.place ~= place
    or cap.hint ~= hint
    or cap.suffix ~= suffix
  then
    local line = Caption.fit(place, Text.safe(hint), suffix, lineW, FS, kind)
    cap = {
      kind = kind,
      place = place,
      hint = hint,
      suffix = suffix,
      width = lineW,
      line = line,
      lines = line ~= '' and Measure.lines(line, lineW, FS) or 0,
    }
    S.caption = cap
  end
  local line, lines = cap.line, cap.lines
  local body = S.line.props
  body.visible, body.text = lines > 0, line
  body.position, body.size = v2(center, y), v2(lineW, MAX_HINT_LINES * LINE_H)
  local hi = S.hintIcon.props
  hi.visible = view.hintIcon ~= nil and lines > 0
  if hi.visible then
    hi.resource = view.hintIcon == 'wait' and tex.wait or tex.note
    hi.position = v2(center - math.min(lineW, Measure.width(line, FS)) / 2 - 4, y + 1)
  end
  local backingW = (title.visible or lines > 0) and width or barW
  S.back.size = v2(backingW, y + lines * LINE_H + 10)
end

local function updateCompass(view, cpos, yaw)
  -- compass -----------------------------------------------------------------
  local barW = math.floor(clamp(S.layerSize.x * (view.widthPct or 45) / 100, 240, 1100))
  S.barW = barW
  local c = S.compass.props
  c.visible = view.showCompass and true or false
  if c.visible then
    -- The backing can grow to fit a translated caption without changing
    -- the bearing scale chosen in settings.
    local width = math.min(S.layerSize.x, math.max(barW, math.min(620, S.layerSize.x * 0.75)))
    local center, pad = width / 2, (width - barW) / 2
    local mid = BAR_H - 12
    c.size = v2(width, CONT_H)
    S.back.position = v2(center, 0)
    S.scale.position, S.scale.size = v2(center, mid / 2 + 1), v2(barW, mid)
    S.left.position, S.right.position = v2(pad + 17, mid), v2(width - pad - 17, mid)
    S.left.size, S.right.size = v2(34, 17), v2(34, 17)
    S.needle.position = v2(center, 4)
    updateTicks(yaw, barW, pad, mid)
    updatePrimary(view, cpos, yaw, barW, pad, mid)
    updateSecondary(view, cpos, yaw, barW, pad, mid)
    updateCaption(view, width, center, barW)
  end
end

local function updateMarker(view, cpos, fx, fy, fz)
  -- floating marker -------------------------------------------------------------
  local mk = S.marker.props
  local showM = false
  if view.showMarker and view.wp then
    local wp = view.wp
    local tx, ty, tz = wp.x - cpos.x, wp.y - cpos.y, wp.z + CAMERA_Z_OFFSET - cpos.z
    local ahead = tx * fx + ty * fy + tz * fz
    if ahead > 20 then
      local px, py = project(v3(wp.x, wp.y, wp.z + CAMERA_Z_OFFSET), cpos, v3(fx, fy, fz))
      if px > 18 and px < S.layerSize.x - 18 and py > 34 and py < S.layerSize.y - LINE_H - 8 then
        showM = true
        local door = (wp.kind == 'door')
        local trav = (wp.kind == 'travel' or wp.kind == 'teleport')
        mk.visible = true
        S.dbg.markerX, S.dbg.markerY = px, py
        mk.position = v2(px, py)
        mk.resource = trav and tex.travel or (door and tex.door or tex.float)
        mk.color = (door or trav) and S.colDoor or S.colPrimary
        mk.size = (door or trav) and v2(34, 34) or v2(32, 40)
        local d = view.player and Compass.dist3d(view.player, wp) or math.sqrt(tx * tx + ty * ty + tz * tz)
        local mt = S.markerText.props
        mt.visible = true
        mt.text = Compass.formatDistance(d, view.units)
        local badgeW = Measure.width(mt.text, FS) + 24
        local bx = clamp(px, badgeW / 2, S.layerSize.x - badgeW / 2)
        mt.position = v2(bx, py + 2)
        S.markerBack.props.visible = true
        S.markerBack.props.position = v2(bx, py)
        S.markerBack.props.size = v2(badgeW, LINE_H + 5)
      end
    end
  end
  if not showM then
    mk.visible = false
    S.markerText.props.visible = false
    S.markerBack.props.visible = false
  end
  return showM
end

local function updateEdge(view, cpos, fx, fy, fz, yaw, showM)
  -- off-screen target: clamp an arrow to the screen edge pointing towards it, with the distance below
  local eg, et = S.edge.props, S.edgeText.props
  eg.visible, et.visible = false, false
  if view.showMarker and view.wp and not showM then
    local wp = view.wp
    local tx, ty, tz = wp.x - cpos.x, wp.y - cpos.y, wp.z + CAMERA_Z_OFFSET - cpos.z
    local ahead = tx * fx + ty * fy + tz * fz
    local W, H = S.layerSize.x, S.layerSize.y
    local right, y
    if ahead > 20 then
      local px, py = project(v3(wp.x, wp.y, wp.z + CAMERA_Z_OFFSET), cpos, v3(fx, fy, fz))
      right, y = px > W / 2, clamp(py, 120, H - 160)
    else
      right = Compass.relative(Compass.bearing(cpos.x, cpos.y, wp.x, wp.y), yaw) > 0
      y = H * 0.5
    end
    eg.visible, et.visible = true, true
    eg.resource = right and tex.arrowR or tex.arrowL
    eg.position = v2(right and (W - 26) or 26, y)
    local d = view.player and Compass.dist3d(view.player, wp) or math.sqrt(tx * tx + ty * ty + tz * tz)
    et.text = Compass.formatDistance(d, view.units)
    local inset = math.max(28, Measure.width(et.text, FS) / 2 + 6)
    et.position = v2(right and (W - inset) or inset, y + 18)
    S.dbg.edge = right and 'right' or 'left'
  end
end

local function updateTrail(view, cpos, fx, fy, fz)
  -- path dots (in-world trail: perspective size/alpha, lifted, animated flow towards the target) ----------
  local n = 0
  local pathAlpha = view.dotsAlpha or 0
  if view.showDots and pathAlpha > 0 then
    local cvec = v3(fx, fy, fz)
    for i, p in ipairs(view.dots or {}) do
      local pz = p.z + Dots.LIFT
      local tx, ty, tz = p.x - cpos.x, p.y - cpos.y, pz - cpos.z
      local ahead = tx * fx + ty * fy + tz * fz
      if ahead > 0 then
        local dist = math.sqrt(tx * tx + ty * ty + tz * tz)
        local size, a = Dots.perspective(dist)
        if size and a then
          local px, py = project(v3(p.x, p.y, pz), cpos, cvec)
          if px > 0 and px < S.layerSize.x and py > 0 and py < S.layerSize.y then
            n = n + 1
            local dd = S.dots[n]
            if not dd then
              break
            end
            dd.props.visible = true
            dd.props.position = v2(px, py)
            local ds = size * 2.6
            dd.props.size = v2(ds, ds)
            dd.props.alpha =
              clamp(math.max(a, 0.45) * pathAlpha * Dots.flow(i, view.time or 0, nil, nil, 0.55), 0, 1)
          end
        end
      end
    end
  end
  for i = n + 1, DOTS do
    S.dots[i].props.visible = false
  end
  return n
end

--[[ view = {
  hudVisible = bool, showCompass, showMarker, showDots, showSecondary = bool, widthPct = number, units = 'meters'...,
  player = {x,y,z}, wp = {x,y,z,kind,label,final} | nil, title = string|nil, hint = string|nil,
  secondary = { {x,y,z} ... }, dots = { {x,y,z} ... },
} ]]
function Hud.update(view)
  if not S.el then
    return
  end
  refreshMetrics()
  if not view.hudVisible then
    hideAll()
    S.el:update()
    return
  end
  local cpos = camera.getPosition()
  local f = camera.viewportToWorldVector(v2(0.5, 0.5))
  local fl = math.sqrt(f.x * f.x + f.y * f.y + f.z * f.z)
  if fl < 1e-6 then
    return
  end
  local fx, fy, fz = f.x / fl, f.y / fl, f.z / fl
  local yaw = Compass.yawOfVector(fx, fy)
  view.debugYaw = yaw

  updateCompass(view, cpos, yaw)
  local showM = updateMarker(view, cpos, fx, fy, fz)
  updateEdge(view, cpos, fx, fy, fz, yaw, showM)
  local n = updateTrail(view, cpos, fx, fy, fz)
  S.dbg.dotsShown, S.dbg.yaw, S.dbg.markerShown = n, yaw, showM

  S.el:update()
end

function Hud.debugInfo()
  local d = S.dbg
  return string.format(
    'yaw=%.2f compassX=%s rel=%s markerShown=%s marker=%s,%s dotsShown=%s',
    d.yaw or 0,
    tostring(d.compassX and math.floor(d.compassX)),
    tostring(d.rel and string.format('%.2f', d.rel)),
    tostring(d.markerShown),
    tostring(d.markerX and math.floor(d.markerX)),
    tostring(d.markerY and math.floor(d.markerY)),
    tostring(d.dotsShown)
  )
end

function Hud.exists()
  return S.el ~= nil
end
function Hud.metrics()
  return S.layerSize, S.barW, S.normalized
end

return Hud
