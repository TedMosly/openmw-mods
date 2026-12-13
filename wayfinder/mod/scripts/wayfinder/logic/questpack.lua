-- Decode only the requested pack. A rule creates fresh targets and requirements
-- for each occurrence, even when multiple stages use the same localized row.
return function(name, rows, quests)
  local rules = require('scripts.wayfinder.data.rules.' .. name)
  local function expand(stage)
    for i, index in ipairs(stage.objectives) do
      local row = rows[index]
      local obj = rules[row[1]]()
      obj.hint, obj.topic, obj.choice, obj.space = row[2], row[3], row[4], row[5]
      stage.objectives[i] = obj
    end
  end
  for _, q in pairs(quests) do
    expand(q.start)
    for _, stage in pairs(q.stages) do
      expand(stage)
    end
  end
  return quests
end
