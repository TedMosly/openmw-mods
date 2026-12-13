-- Text helpers (pure Lua 5.1).
local M = {}

--- Strip Morrowind journal hyperlink markup: "@topic#" -> "topic", "@@" etc.
function M.stripMarkup(s)
  if not s then
    return ''
  end
  s = s:gsub('@([^@#]*)#', '%1')
  s = s:gsub('@', ''):gsub('#', '')
  s = s:gsub('<br>', '\n'):gsub('<BR>', '\n')
  s = s:gsub('<[^>]*>', '')
  s = s:gsub('\r', '')
  return s
end

function M.humanize(id)
  if not id then
    return ''
  end
  local s = tostring(id):gsub('_', ' ')
  return (s:gsub('^%l', string.upper))
end

--- Replace characters the Morrowind fonts have no glyph for (they render as blanks or underscores) by safe ones.
local SAFE = {
  ['\226\134\146'] = '>',
  ['\194\171'] = '"',
  ['\194\187'] = '"',
  ['\226\128\148'] = '-',
  ['\226\128\147'] = '-',
  ['\195\151'] = 'x',
  ['\226\128\166'] = '...',
  ['\226\128\158'] = '"',
  ['\226\128\156'] = '"',
  ['\226\128\157'] = '"',
  ['\226\128\152'] = "'",
  ['\226\128\153'] = "'",
}
function M.safe(s)
  if not s or not s:find('[\194\195\226]') then
    return s
  end
  return (
    s:gsub('\226[\128-\134][\128-\191]', function(c)
      return SAFE[c]
    end)
      :gsub('\194[\171\187]', function(c)
        return SAFE[c]
      end)
      :gsub('\195\151', 'x')
  )
end

return M
