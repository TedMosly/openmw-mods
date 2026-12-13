-- Pure scroll math for the quest window's scroll views (Lua 5.1).
-- All values are pixels. "Blocks" are rows of possibly different heights; uniform rows are just equal heights.
local M = {}

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  elseif v > hi then
    return hi
  end
  return v
end
M.clamp = clamp

--- Largest valid offset.
function M.maxOffset(content, view)
  return math.max(0, content - view)
end

function M.clampOffset(off, content, view)
  return clamp(off, 0, M.maxOffset(content, view))
end

--- Whether the bar is needed. `slack` absorbs text-height estimation error.
function M.needsBar(content, view, slack)
  return content > view + (slack or 0)
end

--- Scrollbar thumb geometry inside a track of height `track`.
-- @return { h=thumbHeight, y=thumbTop, travel=track-h }
function M.thumb(content, view, off, track, minH)
  minH = minH or 18
  if content <= view or track <= 0 then
    return { h = track, y = 0, travel = 0 }
  end
  local h = clamp(track * view / content, math.min(minH, track), track)
  local travel = track - h
  local maxOff = content - view
  local y = travel * clamp(off, 0, maxOff) / maxOff
  return { h = h, y = y, travel = travel }
end

--- Offset for a thumb top position `y` (inverse of M.thumb).
function M.offsetFromThumb(y, content, view, track, minH)
  local t = M.thumb(content, view, 0, track, minH)
  if t.travel <= 0 then
    return 0
  end
  return clamp(y, 0, t.travel) / t.travel * (content - view)
end

--- Page direction for a click on the track at `clickY`: -1 (above thumb), 1 (below), 0 (on thumb).
function M.trackClick(clickY, thumbY, thumbH)
  if clickY < thumbY then
    return -1
  elseif clickY > thumbY + thumbH then
    return 1
  end
  return 0
end

--- Prefix sums of block heights. tops[i] = top of block i, total = content height.
function M.layout(heights)
  local tops, y = {}, 0
  for i = 1, #heights do
    tops[i] = y
    y = y + heights[i]
  end
  return tops, y
end

--- Index range of blocks intersecting [off - buffer, off + view + buffer]. Empty -> first > last.
function M.visibleRange(tops, heights, off, view, buffer)
  local n = #heights
  if n == 0 then
    return 1, 0
  end
  buffer = buffer or 0
  local lo, hi = off - buffer, off + view + buffer
  -- first block whose bottom > lo (binary search)
  local a, b = 1, n
  while a < b do
    local mid = math.floor((a + b) / 2)
    if tops[mid] + heights[mid] > lo then
      b = mid
    else
      a = mid + 1
    end
  end
  local first = a
  -- last block whose top < hi
  a, b = first, n
  while a < b do
    local mid = math.floor((a + b + 1) / 2)
    if tops[mid] < hi then
      a = mid
    else
      b = mid - 1
    end
  end
  local last = a
  if tops[first] >= hi or tops[last] + heights[last] <= lo then
    return 1, 0
  end
  return first, last
end

--- New offset that makes [top, top+h] visible with `margin` px of context (minimal movement).
function M.ensureVisible(off, view, top, h, margin)
  margin = margin or 0
  if top - margin < off then
    return math.max(0, top - margin)
  end
  if top + h + margin > off + view then
    return top + h + margin - view
  end
  return off
end

--- Exponential approach of `cur` towards `target` over roughly `tau` seconds per e-fold; snaps when close.
function M.animate(cur, target, dt, tau)
  tau = tau or 0.05
  if math.abs(target - cur) < 0.5 then
    return target, true
  end
  local k = 1 - math.exp(-dt / tau)
  local nxt = cur + (target - cur) * k
  if math.abs(target - nxt) < 0.5 then
    return target, true
  end
  return nxt, false
end

--- Wheel: new target after `ticks` notches (positive ticks = wheel up = scroll towards the top).
function M.wheelTarget(target, ticks, step, content, view)
  return M.clampOffset(target - ticks * step, content, view)
end

return M
