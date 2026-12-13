-- Dot trail math (pure Lua 5.1): perspective size/alpha by distance and a flow animation towards the target.
local M = {}

M.LIFT = 30 -- units above the navmesh point
M.MIN_DIST = 90 -- hidden closer than this (would sit under the camera)
M.MAX_DIST = 2400 -- hidden beyond this

local function clamp(v, lo, hi)
  if v < lo then
    return lo
  elseif v > hi then
    return hi
  end
  return v
end

--- Size (pixels) and alpha for a dot at camera distance `dist`; nil when it should be hidden.
function M.perspective(dist, maxDist)
  maxDist = maxDist or M.MAX_DIST
  if dist < M.MIN_DIST or dist > maxDist then
    return nil
  end
  local size = clamp(4200 / dist, 4, 14)
  local alpha
  if dist <= 400 then
    alpha = 1
  else
    alpha = 1 - 0.85 * (dist - 400) / (maxDist - 400)
  end
  if dist < M.MIN_DIST + 80 then
    alpha = alpha * (dist - M.MIN_DIST) / 80
  end
  return size, clamp(alpha, 0, 1)
end

--- Brightness multiplier (lo..1) of dot number `i` (1 = nearest the player) at time `t` seconds.
-- The bright band travels from the player towards the target (increasing i).
function M.flow(i, t, period, speed, lo)
  period = period or 7
  speed = speed or 0.7
  lo = lo or 0.3
  local phase = t * speed - i / period
  return lo + (1 - lo) * (0.5 + 0.5 * math.cos(2 * math.pi * phase))
end

return M
