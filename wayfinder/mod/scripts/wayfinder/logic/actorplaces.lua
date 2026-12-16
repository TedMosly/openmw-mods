-- Generated actor places plus the hand-checked ones (data/actor_place_fixes.lua), without duplicates.
local M = {}

function M.merge(base, extra)
  local out = {}
  for id, list in pairs(base or {}) do
    local copy = {}
    for i, name in ipairs(list) do
      copy[i] = name
    end
    out[id] = copy
  end
  for id, list in pairs(extra or {}) do
    local cur = out[id] or {}
    local seen = {}
    for _, name in ipairs(cur) do
      seen[name] = true
    end
    for _, name in ipairs(list) do
      if not seen[name] then
        cur[#cur + 1] = name
        seen[name] = true
      end
    end
    out[id] = cur
  end
  return out
end

return M
