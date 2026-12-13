local markup = require('openmw.markup')

-- Keep the engine's English fallback for language names and missing keys.
local function read(code)
  return markup.loadYaml('l10n/Wayfinder/' .. code .. '.yaml')
end
local english = read('en')
local fallback = { __index = english }
return function(code)
  if code == 'en' then
    return english
  end
  return setmetatable(read(code), fallback)
end
