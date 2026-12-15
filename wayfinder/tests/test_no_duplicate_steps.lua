-- No stage shows the same step twice (same action, text and targets): several game sources often produce the same
-- step, and the copy used to appear under "other options".
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') then
  print('test_no_duplicate_steps: no generated data, skipped')
  return
end
local dups, stages = {}, 0
for _, info in pairs(data:index().groups) do
  for _, qid in ipairs(info.ids or {}) do
    local q = data:quest(qid)
    for n, st in pairs(q and q.stages or {}) do
      if not st.finished and #st.objectives > 1 then
        local S = State.new({ data = data })
        S:resync({ [qid] = { stage = n, started = true, finished = false } })
        local g = S:group(qid)
        if g then
          stages = stages + 1
          local list = Resolver.new(data):resolve(g, {
            space = '@ext',
            from = { space = '@ext', x = 0, y = 0, z = 0 },
            stageOf = function(id)
              return S:stageOf(id)
            end,
            count = function()
              return 0
            end,
          })
          local seen = {}
          for _, e in ipairs(list) do
            local ids = {}
            for _, t in ipairs(e.targets or {}) do
              ids[#ids + 1] = tostring(t.id) .. '@' .. tostring(t.space)
            end
            table.sort(ids)
            local k = (e.action or '') .. '|' .. (e.hint or '') .. '|' .. table.concat(ids, ',')
            if seen[k] then
              dups[#dups + 1] = qid .. ' ' .. n .. ': ' .. (e.hint or '')
            end
            seen[k] = true
          end
        end
      end
    end
  end
end
H.ok(stages > 100, 'stages checked: ' .. stages)
H.eq(#dups, 0, 'no step listed twice: ' .. table.concat(dups, '; ', 1, math.min(#dups, 5)))
H.done('test_no_duplicate_steps')
