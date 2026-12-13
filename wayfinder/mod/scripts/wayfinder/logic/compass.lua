-- Compass math (pure Lua 5.1).
-- Angles are radians. Bearing/yaw convention follows OpenMW: 0 = north (+Y), increasing clockwise towards east (+X).
local M = {}

local PI = math.pi
local TWO_PI = 2 * math.pi
-- LuaJIT has atan2. Lua 5.3+ accepts both coordinates in atan.
local atan2 = math.atan2 or math.atan

M.UNITS_PER_METER = 70
M.FEET_PER_METER = 3.28084

--- Normalise to (-pi, pi].
function M.norm(a)
  a = a % TWO_PI
  if a > PI then
    a = a - TWO_PI
  end
  return a
end

--- Bearing from (x0,y0) to (x1,y1).
function M.bearing(x0, y0, x1, y1)
  return atan2(x1 - x0, y1 - y0)
end

--- Yaw of a forward vector (world axes).
function M.yawOfVector(fx, fy)
  return atan2(fx, fy)
end

--- Relative angle of a bearing to the view yaw in (-pi, pi]; positive = to the right.
function M.relative(bearing, yaw)
  return M.norm(bearing - yaw)
end

--- Horizontal position on the bar for a relative angle.
-- @return x (0..width), offscreen (bool), alpha multiplier (1 inside, `edgeAlpha` pinned)
function M.place(rel, span, width, edgeAlpha)
  edgeAlpha = edgeAlpha or 0.45
  local half = span / 2
  if rel >= -half and rel <= half then
    return width / 2 + rel / span * width, false, 1
  end
  if rel > 0 then
    return width, true, edgeAlpha
  end
  return 0, true, edgeAlpha
end

--- Tick marks currently visible.
-- @return array of { x=, deg=, label=|nil, kind='cardinal'|'inter'|'minor' }
function M.ticks(yaw, span, width, stepDeg)
  stepDeg = stepDeg or 15
  local out = {}
  local half = span / 2
  local labels = { [0] = 'N', [90] = 'E', [180] = 'S', [270] = 'W' }
  local inter = { [45] = 'NE', [135] = 'SE', [225] = 'SW', [315] = 'NW' }
  local deg = 0
  while deg < 360 do
    local rel = M.norm(math.rad(deg) - yaw)
    if rel >= -half and rel <= half then
      local kind, label = 'minor', nil
      if labels[deg] then
        kind, label = 'cardinal', labels[deg]
      elseif inter[deg] then
        kind, label = 'inter', inter[deg]
      end
      out[#out + 1] = { x = width / 2 + rel / span * width, deg = deg, label = label, kind = kind, alpha = 1 }
    end
    deg = deg + stepDeg
  end
  return out
end

--- Fade factor for things near the bar edges (1 in the middle, 0 at the edge).
function M.edgeFade(x, width, fadeFrac)
  fadeFrac = fadeFrac or 0.15
  local f = math.min(x, width - x) / (width * fadeFrac)
  if f < 0 then
    return 0
  end
  if f > 1 then
    return 1
  end
  return f
end

--- Vertical indicator: 'up', 'down' or nil.
function M.vertical(dz, horizDist, threshold)
  threshold = threshold or 150
  if dz > threshold and dz > 0.25 * (horizDist or 0) then
    return 'up'
  end
  if dz < -threshold and -dz > 0.25 * (horizDist or 0) then
    return 'down'
  end
  return nil
end

local function round(v)
  return math.floor(v + 0.5)
end

M.dirNames = {}
M.unitNames = { u = 'u', m = 'm', km = 'km', ft = 'ft', mi = 'mi' }

--- Format a distance given in game units. unit = 'meters' | 'feet' | 'units'. Unit names come from M.unitNames (localisable).
function M.formatDistance(units, unit)
  units = math.max(0, units or 0)
  local N = M.unitNames
  if unit == 'units' then
    return string.format('%d %s', round(units), N.u)
  end
  local m = units / M.UNITS_PER_METER
  if unit == 'feet' then
    local ft = m * M.FEET_PER_METER
    if ft >= 5280 then
      return string.format('%.1f %s', ft / 5280, N.mi)
    end
    return string.format('%d %s', round(ft), N.ft)
  end
  if m >= 1000 then
    return string.format('%.1f %s', m / 1000, N.km)
  end
  return string.format('%d %s', round(m), N.m)
end

function M.dist2d(ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  return math.sqrt(dx * dx + dy * dy)
end

function M.dist3d(a, b)
  local dx, dy, dz = b.x - a.x, b.y - a.y, b.z - a.z
  return math.sqrt(dx * dx + dy * dy + dz * dz)
end

return M
