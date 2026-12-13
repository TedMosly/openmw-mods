-- Polyline helpers for the dotted path (pure Lua 5.1).
local M = {}

local function len(ax, ay, az, bx, by, bz)
  local dx, dy, dz = bx - ax, by - ay, bz - az
  return math.sqrt(dx * dx + dy * dy + dz * dz)
end

--- Resample a polyline of {x,y,z} points into dots spaced `spacing` apart.
-- The first dot is placed `startOffset` along the path. At most `maxDots` dots are returned.
function M.resample(points, spacing, maxDots, startOffset)
  local out = {}
  if not points or #points < 2 then
    return out
  end
  spacing = spacing or 150
  maxDots = maxDots or 30
  local want = startOffset or spacing
  local walked = 0
  for i = 1, #points - 1 do
    local a, b = points[i], points[i + 1]
    local seg = len(a.x, a.y, a.z, b.x, b.y, b.z)
    while seg > 0 and walked + seg >= want do
      local t = (want - walked) / seg
      out[#out + 1] = { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t, z = a.z + (b.z - a.z) * t }
      if #out >= maxDots then
        return out
      end
      want = want + spacing
    end
    walked = walked + seg
  end
  return out
end

return M
