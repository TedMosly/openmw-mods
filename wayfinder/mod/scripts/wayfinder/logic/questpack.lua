-- Decode only the requested pack. A rule creates fresh targets and requirements
-- for each occurrence, even when multiple stages use the same localized row.
local okFix, fixes = pcall(require, 'scripts.wayfinder.data.objective_fixes')
if not okFix or type(fixes) ~= 'table' then fixes = {} end

return function(name, rows, quests)
  local rules = require('scripts.wayfinder.data.rules.' .. name)
  local function expand(stage)
    for i, index in ipairs(stage.objectives) do
      local row = rows[index]
      local obj = rules[row[1]]()
      obj.hint, obj.topic, obj.choice, obj.space = row[2], row[3], row[4], row[5]
      local fx = fixes[row[1]]
      if fx then
        if fx.action then obj.action = fx.action end
        if fx.any ~= nil then obj.any = fx.any end
        if fx.targets then
          local t = {}
          for k, v in ipairs(fx.targets) do t[k] = v end
          obj.targets = t
        end
        -- text only where the pack still has the generated English row: native translations keep their own
        if fx.hintIf and fx.hintIf[obj.hint] then obj.hint = fx.hintIf[obj.hint] end
      end
      if fx and fx.requires then
        -- fresh tables: requirements are per occurrence (see above)
        local reqs = {}
        for _, r in ipairs(obj.requires or {}) do reqs[#reqs + 1] = r end
        for _, r in ipairs(fx.requires) do
          local c = {}
          for k, v in pairs(r) do c[k] = v end
          reqs[#reqs + 1] = c
        end
        obj.requires = reqs
      end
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
