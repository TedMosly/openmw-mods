-- Decode only the requested pack. A rule creates fresh targets and requirements
-- for each occurrence, even when multiple stages use the same localized row.
local okFix, fixes = pcall(require, 'scripts.wayfinder.data.objective_fixes')
if not okFix or type(fixes) ~= 'table' then
  fixes = {}
end

-- a stage row named by its rule id, or by { src = 'info:<id>' / 'script:<name>' } (the same in every locale's pack)
local function rowMatches(rules, row, g)
  if type(g) == 'table' then
    return g.src ~= nil and rules[row[1]]().src == g.src
  end
  return row[1] == g
end

-- `first`: the step a stage waits for, which the generator listed last, goes to the front
local function moveFirst(stage, rows, rules, list)
  for k = #(list or {}), 1, -1 do
    for j, index in ipairs(stage.objectives) do
      if rowMatches(rules, rows[index], list[k]) then
        table.remove(stage.objectives, j)
        table.insert(stage.objectives, 1, index)
        break
      end
    end
  end
end

return function(name, rows, quests)
  local rules = require('scripts.wayfinder.data.rules.' .. name)
  local function expand(stage)
    for i, index in ipairs(stage.objectives) do
      local row = rows[index]
      local obj = rules[row[1]]()
      obj.hint, obj.topic, obj.choice, obj.space = row[2], row[3], row[4], row[5]
      local fx = fixes[row[1]]
      if fx then
        if fx.action then
          obj.action = fx.action
        end
        if fx.any ~= nil then
          obj.any = fx.any
        end
        if fx.escortTo then
          obj.escortTo = fx.escortTo
        end
        if fx.targets then
          local t = {}
          for k, v in ipairs(fx.targets) do
            t[k] = v
          end
          obj.targets = t
        end
        -- text only where the pack still has the generated English row: native translations keep their own
        if fx.hintIf and fx.hintIf[obj.hint] then
          obj.hint = fx.hintIf[obj.hint]
        end
      end
      if fx and fx.requires then
        -- fresh tables: requirements are per occurrence (see above)
        local reqs = {}
        for _, r in ipairs(obj.requires or {}) do
          reqs[#reqs + 1] = r
        end
        for _, r in ipairs(fx.requires) do
          local c = {}
          for k, v in pairs(r) do
            c[k] = v
          end
          reqs[#reqs + 1] = c
        end
        obj.requires = reqs
      end
      local disposition = type(fixes.disposition) == 'table' and fixes.disposition[row[1]]
      if disposition then
        obj.disposition = disposition
      end
      stage.objectives[i] = obj
    end
  end
  -- stage additions (data/objective_fixes.lua `stages`): rows of this pack added to stages that miss their target
  local add = fixes.stages
  if type(add) == 'table' then
    local rowOf = {}
    for i, row in ipairs(rows) do
      rowOf[row[1]] = rowOf[row[1]] or i
    end
    for qid, spec in pairs(add) do
      local q = quests[qid]
      if q then
        for _, n in ipairs(spec.at or {}) do
          local stage = q.stages[n]
          if stage then
            local have = {}
            -- only unconditioned rows count: a row gated on another step (e.g. "ritual at 40") is a different step
            for _, index in ipairs(stage.objectives) do
              local r = rules[rows[index][1]]()
              local t = r.targets
              if t and t[1] and #(r.requires or {}) == 0 then
                have[t[1]] = true
              end
            end
            local hashes = {}
            for _, index in ipairs(stage.objectives) do
              hashes[rows[index][1]] = true
            end
            for _, g in ipairs(spec.gated or {}) do
              -- a rule id, or { src = 'info:<id>' }: the same game dialogue in every locale's pack
              local h = g
              if type(g) == 'table' and g.src then
                h = nil
                for _, row in ipairs(rows) do
                  if rules[row[1]]().src == g.src then
                    h = row[1]
                    break
                  end
                end
              end
              if h ~= nil and rowOf[h] and not hashes[h] then
                stage.objectives[#stage.objectives + 1] = rowOf[h]
                hashes[h] = true
              end
            end
            for _, h in ipairs(spec.rows or {}) do
              local i = rowOf[h]
              local t = i and rules[h]().targets
              if i and t and t[1] and not have[t[1]] then
                stage.objectives[#stage.objectives + 1] = i
                have[t[1]] = true
              end
            end
            moveFirst(stage, rows, rules, spec.first)
          end
        end
      end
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
