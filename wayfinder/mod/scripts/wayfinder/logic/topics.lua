-- INFO ids are scoped to a dialogue record. Use a supplied topic to resolve
-- collisions. If translation changed the name, only a unique INFO is safe.
local U = require('scripts.wayfinder.logic.utf8x')
local Topics = {}
Topics.__index = Topics

function Topics.new(records, journal)
  return setmetatable({ records = records, journal = journal }, Topics)
end

local function buildIndex(records)
  local index = {}
  for i = 1, #records do
    local record = records[i]
    local infos = record.infos
    local topic = { id = record.id, name = record.name or record.id }
    for j = 1, infos and #infos or 0 do
      local id = tostring(infos[j].id)
      local prev = index[id]
      if not prev then
        index[id] = topic
      elseif prev[1] or prev.id ~= topic.id then
        if not prev[1] then
          prev = { prev }
        end
        prev[#prev + 1] = topic
        index[id] = prev
      end
    end
  end
  return index
end

function Topics:lookup(infoId, expected)
  if not self.index then
    local ok, result = pcall(function()
      return buildIndex(self.records())
    end)
    self.index = ok and result or {}
  end
  local entry = self.index[tostring(infoId)]
  if not entry or entry.id then
    return entry
  end
  if expected then
    local name = U.lower(expected)
    for _, topic in ipairs(entry) do
      if topic.id == name then
        return topic
      end
    end
  end
end

-- A journal entry proves a discussion, not whether the option is available.
function Topics:discussed(infoId, expected)
  local topic = self:lookup(infoId, expected)
  if not topic then
    return nil
  end
  local ok, result = pcall(function()
    local history = self.journal()
    if history and #history > 0 then
      return history[topic.id] ~= nil
    end
  end)
  if ok then
    return result
  end
end

return Topics
