-- LuaJIT adapter for our flat, double-quoted YAML catalogs. OpenMW uses its own parser.
local function loadYaml(path)
  local strings = {}
  for line in io.lines('mod/' .. path) do
    if line:match('^%s*[^#%s]') then
      local key, value = line:match('^([%w_]+): "(.*)"$')
      assert(key, 'Invalid translation in ' .. path .. ': ' .. line)
      strings[key] = value:gsub('\\(["\\])', '%1')
    end
  end
  return strings
end
return { loadYaml = loadYaml }
