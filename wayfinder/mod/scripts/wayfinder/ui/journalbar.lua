-- Small native button bar shown above the vanilla Journal when `journalMode == 'button'`.
-- Lives on the 'Windows' layer (above 'JournalBooks' and below 'Settings') in the top margin above the open book,
-- giving touch and controller players one-tap access to Wayfinder without extra HUD buttons.
local ui = require('openmw.ui')
local util = require('openmw.util')
local async = require('openmw.async')
local core = require('openmw.core')
local I = require('openmw.interfaces')
local Measure = require('scripts.wayfinder.logic.measure')

local v2 = util.vector2
local TPL = I.MWUI.templates
local FS = (TPL.textNormal.props and TPL.textNormal.props.textSize) or 16
local LH = math.ceil(FS * Measure.LINE_H)
local BORDER = 2

local JB = {}
local S = {
  ---@type WayfinderElement?
  el = nil,
  deps = nil,
}

function JB.init(deps)
  S.deps = deps
end

local function gmst(name, fb)
  local ok, r = pcall(function()
    return util.color.commaString(core.getGMST(name))
  end)
  return ok and r or fb
end

local function rgb(r, g, b)
  return util.color.rgb(r / 255, g / 255, b / 255)
end

local function palette()
  return {
    normal = gmst('FontColor_color_normal', rgb(202, 165, 96)),
    over = gmst('FontColor_color_normal_over', rgb(223, 201, 159)),
    pressed = gmst('FontColor_color_normal_pressed', rgb(243, 237, 221)),
    active = gmst('FontColor_color_active', rgb(96, 112, 202)),
    black = util.color.rgb(0, 0, 0),
  }
end

local whiteTex
local function white()
  if not whiteTex then
    whiteTex = ui.texture({ path = 'white' })
  end
  return whiteTex
end

local function cb(fn)
  return async:callback(function(...)
    local ok, err = pcall(fn, ...)
    if not ok and S.deps and S.deps.log then
      S.deps.log('journalbar callback error: ' .. tostring(err))
    end
  end)
end

local function makeBtn(C, text, x, w, bh, onClick)
  local b = { over = false, down = false }
  local iw, ih = math.max(0, w - 2 * BORDER), math.max(0, bh - 2 * BORDER)
  local bg = {
    type = ui.TYPE.Image,
    props = { resource = white(), color = C.active, alpha = 0, position = v2(0, 0), size = v2(iw, ih) },
  }
  local lbl = {
    type = ui.TYPE.Text,
    template = TPL.textNormal,
    props = {
      text = text,
      textColor = C.normal,
      autoSize = false,
      position = v2(0, 0),
      size = v2(iw, ih),
      textAlignH = ui.ALIGNMENT.Center,
      textAlignV = ui.ALIGNMENT.Center,
    },
  }
  local function style()
    lbl.props.textColor = b.down and C.pressed or (b.over and C.over or C.normal)
    bg.props.alpha = b.down and 0.75 or (b.over and 0.45 or 0)
  end
  local function redraw()
    if S.el then
      S.el:update()
    end
  end
  local frame = {
    template = TPL.boxSolid,
    props = { position = v2(0, 0) },
    content = ui.content({ { props = { size = v2(iw, ih) }, content = ui.content({ bg, lbl }) } }),
  }
  return {
    props = { position = v2(x, 0), size = v2(w, bh) },
    content = ui.content({ frame }),
    events = {
      focusGain = cb(function()
        b.over = true
        style()
        redraw()
      end),
      focusLoss = cb(function()
        b.over = false
        b.down = false
        style()
        redraw()
      end),
      mousePress = cb(function(e)
        if e.button == 1 then
          b.down = true
          style()
          redraw()
        end
      end),
      mouseRelease = cb(function(e)
        local was = b.down
        b.down = false
        style()
        redraw()
        if was and e.button == 1 then
          onClick()
        end
      end),
    },
  }
end

function JB.show(opts)
  if S.el or not S.deps then
    return
  end
  opts = opts or {}
  local C = palette()
  local tr = S.deps.l10n
  local tOpen = tr('journal_btn_quests')
  local showHere = opts.showHere ~= false
  local tHere = showHere and tr('journal_btn_here') or nil
  local bh = LH + 14
  local gap = 10
  local wOpen = Measure.width(tOpen, FS) + 36
  local wHere = tHere and (Measure.width(tHere, FS) + 36) or 0
  local totalW = wOpen + (tHere and (gap + wHere) or 0)
  local children = {
    makeBtn(C, tOpen, 0, wOpen, bh, function()
      JB.hide()
      if S.deps.openLog then
        S.deps.openLog()
      end
    end),
  }
  if tHere then
    children[#children + 1] = makeBtn(C, tHere, wOpen + gap, wHere, bh, function()
      JB.hide()
      if S.deps.openHere then
        S.deps.openHere()
      end
    end)
  end
  S.el = ui.create({
    layer = 'Windows',
    type = ui.TYPE.Widget,
    props = {
      relativePosition = v2(0.5, 0),
      anchor = v2(0.5, 0),
      position = v2(0, 22),
      size = v2(totalW, bh),
    },
    content = ui.content(children),
  })
end

function JB.hide()
  local el = S.el
  if not el then
    return
  end
  S.el = nil
  el:destroy()
end

function JB.isOpen()
  return S.el ~= nil
end

return JB
