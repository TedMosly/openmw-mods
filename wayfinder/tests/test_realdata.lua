-- Smoke test against the generated data (skipped when data/ is absent).
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Nav = require('scripts.wayfinder.logic.nav')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') then
  print('test_realdata: no generated data, skipped')
  return
end
local t0 = os.clock()
local world = data:world()
local nav = Nav.new({ world = world })
print(
  string.format(
    'groups=%d world=%s router=%s load=%.2fs',
    data:groupCount(),
    tostring(world ~= nil),
    nav.real and 'real' or 'fallback',
    os.clock() - t0
  )
)
local st = State.new({ data = data })
local res = Resolver.new(data)
local id = 'ms_fargothring'
st:resync({ [id] = { stage = 10, started = true, finished = false } })
local g = st:group(id)
H.ok(g, 'group exists')
local list = res:resolve(g, {
  space = '@ext',
  from = { space = '@ext', x = 0, y = 0, z = 0 },
  stageOf = function(i)
    return st:stageOf(i)
  end,
  count = function()
    return 0
  end,
})
print('objectives:', #list)
for i, o in ipairs(list) do
  print(i, o.action, o.hint, #o.targets, o.targets[1] and o.targets[1].space)
end
-- run the resolver over EVERY quest at every defined stage: must never error
local n, errors = 0, 0
for gid, info in pairs(data:index().groups) do
  for _, qid in ipairs(info.ids) do
    local q = data:quest(qid)
    if q then
      for stage in pairs(q.stages or {}) do
        local s2 = State.new({ data = data })
        s2:resync({ [qid] = { stage = stage, started = true, finished = false } })
        local ok, err = pcall(res.resolve, res, s2:group(gid) or s2:group(qid), {
          space = '@ext',
          stageOf = function(i)
            return s2:stageOf(i)
          end,
          count = function()
            return 0
          end,
        })
        n = n + 1
        if not ok then
          errors = errors + 1
          if errors < 5 then
            print('ERR', qid, stage, err)
          end
        end
      end
    end
  end
end
print(string.format('resolved %d quest stages, %d errors, %.2fs', n, errors, os.clock() - t0))
H.eq(errors, 0, 'no resolver errors on real data')
H.done('test_realdata')
