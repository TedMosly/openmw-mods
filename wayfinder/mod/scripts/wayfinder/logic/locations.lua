-- Same byte hash as build_world.py. Each locale supplies its own chunk count.
return function(module, chunks)
  local cache, locations = {}, { chunks = chunks }
  function locations.get(id)
    if type(id) ~= 'string' then
      return nil
    end
    id = id:lower()
    local hash = 5381
    for i = 1, #id do
      hash = (hash * 33 + id:byte(i)) % 4294967296
    end
    local n = hash % chunks + 1
    if not cache[n] then
      cache[n] = require(module .. '_' .. n)
    end
    return cache[n][id]
  end
  return setmetatable(locations, {
    __index = function(_, k)
      return locations.get(k)
    end,
  })
end
