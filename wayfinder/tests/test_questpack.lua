local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local data = Data.new({ prefix = H.dataPrefix })
local q = data:quest('ms_fargothring')
local first = q.stages[10].objectives[1]
local duplicate
for _, obj in ipairs(q.start.objectives) do
  if obj.hint == first.hint and obj.action == first.action then
    duplicate = obj
  end
end
H.ok(duplicate, 'same objective occurs at start and at stage 10')
H.ok(first ~= duplicate, 'occurrences have independent state')
H.ok(first.targets ~= duplicate.targets, 'independent targets')
H.ok(first.requires[1] ~= duplicate.requires[1], 'independent nested conditions')
local loaded = 0
for name in pairs(data.cache) do
  if name:match('^quests%.') then
    loaded = loaded + 1
  end
end
H.eq(loaded, 1, 'looking up one quest loads only its pack')
H.done('test_questpack')
