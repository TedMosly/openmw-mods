-- Budget the two HUD lines independently of the compass scale. Never cut a
-- distance or a route warning off the end of a long place name.
local Measure = require('scripts.wayfinder.logic.measure')
local M = {}

local function fits(text, width, size)
  return Measure.lines(text, width, size) <= 2
end

function M.fit(place, hint, suffix, width, size, kind)
  hint = hint:gsub('%s+', ' ')
  place = place:gsub('%s+', ' ')
  local sep = place ~= '' and hint ~= '' and ': ' or ''
  local line = place .. sep .. hint .. suffix
  if fits(line, width, size) then
    return line
  end

  -- Keep an entire travel step when it fits on one line. If it does
  -- not, drop the optional provider before shortening the destination.
  local step = place
  if kind == 'travel' and Measure.width(step .. sep, size) > width then
    step = step:gsub(' %b()$', '')
  end
  local prefix = Measure.truncate(step, width - Measure.width(sep, size), size) .. sep
  if fits(prefix .. hint .. suffix, width, size) then
    return prefix .. hint .. suffix
  end

  local words, best = {}, prefix
  for word in hint:gmatch('%S+') do
    words[#words + 1] = word
    local part = prefix .. table.concat(words, ' ') .. '...'
    if not fits(part .. suffix, width, size) then
      break
    end
    best = part
  end
  if best == prefix then
    -- One very long word, or a prefix that leaves no room for the action.
    best = Measure.truncate(hint ~= '' and hint or place, width, size)
  end
  return best .. suffix
end

return M
