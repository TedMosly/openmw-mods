-- Quest window geometry (pure Lua 5.1): clamping to the layer and the rectangles of the window parts.
local M = {}
M.MIN_W, M.MIN_H = 640, 420
M.STACK_BELOW = 900
M.PAD, M.TITLE_H, M.TOOL_H, M.FOOT_H, M.GAP, M.GRIP = 6, 28, 32, 58, 5, 16

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  elseif v > hi then
    return hi
  end
  return v
end

--- Fit a stored/requested window rectangle into a layer; centred when `g` is nil.
function M.clampGeometry(g, lw, lh)
  g = g or {}
  local w = clamp(g.w or math.min(960, lw - 40), math.min(M.MIN_W, lw), lw)
  local h = clamp(g.h or math.min(640, lh - 40), math.min(M.MIN_H, lh), lh)
  local x = g.x or math.floor((lw - w) / 2)
  local y = g.y or math.floor((lh - h) / 2)
  -- keep the whole title bar reachable
  x = clamp(x, 0, math.max(0, lw - w))
  y = clamp(y, 0, math.max(0, lh - h))
  return { x = x, y = y, w = w, h = h }
end

--- Rectangles (relative to the window) for a window of size w x h.
--- `rows` = toolbar rows (1 = search + toggles, 2 = search/grouping row above the toggle row).
function M.compute(w, h, rows)
  local P, G = M.PAD, M.GAP
  local r = { stacked = w < M.STACK_BELOW }
  r.title = { x = P, y = P, w = w - 2 * P, h = M.TITLE_H }
  r.rows = rows or 1
  r.tool = { x = P, y = P + M.TITLE_H + G, w = w - 2 * P, h = M.TOOL_H * r.rows + (r.rows - 1) * 2 }
  local top = r.tool.y + r.tool.h + G
  r.foot = { x = P, y = h - P - M.FOOT_H, w = w - 2 * P, h = M.FOOT_H }
  local bodyH = r.foot.y - G - top
  local bodyW = w - 2 * P
  if r.stacked then
    local lh = math.max(110, math.floor(bodyH * 0.38))
    r.list = { x = P, y = top, w = bodyW, h = lh }
    r.doc = { x = P, y = top + lh + G, w = bodyW, h = bodyH - lh - G }
  else
    local lw = clamp(math.floor(bodyW * 0.36), 240, 560)
    r.list = { x = P, y = top, w = lw, h = bodyH }
    r.doc = { x = P + lw + G, y = top, w = bodyW - lw - G, h = bodyH }
  end
  r.grip = { x = w - P - M.GRIP, y = h - P - M.GRIP, w = M.GRIP, h = M.GRIP }
  return r
end

return M
