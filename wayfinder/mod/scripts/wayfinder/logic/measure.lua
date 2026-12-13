-- Text extent estimation (pure Lua 5.1). OpenMW 0.51 Lua has no text-measuring API, so wrapped text heights are
-- estimated from the character count: width of a character ~ CHAR_W * textSize, line height ~ LINE_H * textSize.
-- The factors are deliberately a little pessimistic (blocks end up slightly too tall, never overlapping).
local U = require('scripts.wayfinder.logic.utf8x')
local M = {}

M.CHAR_W = 0.56
M.LINE_H = 1.22
-- Cyrillic glyphs in the Russian Magic Cards font are wider than Latin ones; calibrated on screenshots (tests/screens).
M.CYR_W = 0.62

--- Estimated width of one line of text, in 'character units' relative to CHAR_W (Cyrillic counts CYR_W / CHAR_W).
local function units(s)
  if not s:find('[\128-\255]') then
    return #s
  end
  local n = 0
  for _, ch in ipairs(U.chars(s)) do
    if #ch >= 2 and U.hasCyrillic(ch) then
      n = n + M.CYR_W / M.CHAR_W
    else
      n = n + 1
    end
  end
  return n
end
M.units = units

--- Pixel width estimate of a single line.
function M.chars(text)
  return U.chars(tostring(text or ''))
end
--- First n characters (UTF-8 safe).
function M.cutChars(text, n)
  return U.sub(tostring(text or ''), 1, n)
end

function M.width(text, size, charW)
  return math.ceil(units(tostring(text or '')) * (charW or M.CHAR_W) * size)
end

local function charsPerLine(width, size, charW)
  return math.max(4, math.floor(width / ((charW or M.CHAR_W) * size)))
end

--- Number of lines after greedy word wrapping (explicit "\n" respected).
function M.lines(text, width, size, charW)
  text = tostring(text or '')
  local per = charsPerLine(width, size, charW)
  local n = 0
  for para in (text .. '\n'):gmatch('(.-)\n') do
    local len, lines = 0, 1
    for word in para:gmatch('%S+') do
      local wl = units(word)
      if len == 0 then
        len = wl
        while len > per do
          lines = lines + 1
          len = len - per
        end
      elseif len + 1 + wl <= per then
        len = len + 1 + wl
      else
        lines = lines + 1
        len = wl
        while len > per do
          lines = lines + 1
          len = len - per
        end
      end
    end
    n = n + lines
  end
  return n
end

--- Height in pixels of a wrapped text block.
function M.height(text, width, size, charW, lineH)
  return M.lines(text, width, size, charW) * math.ceil((lineH or M.LINE_H) * size)
end

--- Truncate to fit one line of `width` pixels, appending ".." when cut. Returns text, truncated(bool).
function M.truncate(text, width, size, charW)
  text = tostring(text or '')
  local cw = (charW or M.CHAR_W) * size
  if units(text) * cw <= width then
    return text, false
  end
  local limit = math.max(1, math.floor(width / cw) - 2)
  local out, used = {}, 0
  for _, ch in ipairs(U.chars(text)) do
    local u = (#ch >= 2 and U.hasCyrillic(ch)) and (M.CYR_W / M.CHAR_W) or 1
    if used + u > limit then
      break
    end
    used = used + u
    out[#out + 1] = ch
  end
  if #out == 0 then
    out[1] = U.sub(text, 1, 1)
  end
  return table.concat(out) .. '..', true
end

return M
