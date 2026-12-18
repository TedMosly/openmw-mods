-- An item carried by an NPC who is not at a loaded spot (a disabled copy of the NPC) is looked for at its other
-- places: Bereditte Jastal carries Sovngarde, a Reexamination; her outdoor copy is disabled, the real one is in Thirsk.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('bm_brodirgrove') then
  print('test_holder_absent: no generated Bloodmoon data, skipped')
  return
end
local spots = data:locations('bk_sovngarde') or {}
local outdoor, indoor
for _, l in ipairs(spots) do
  if l[1] == '@ext' then
    outdoor = l
  elseif l[5] then
    indoor = l
  end
end
if not (outdoor and indoor and outdoor[5]) then
  print('test_holder_absent: book carriers not in this data, skipped')
  return
end

local function bookTarget(scanned)
  local st = State.new({ data = data })
  st:resync({ bm_brodirgrove = { stage = 20, started = true, finished = false } })
  local list = Resolver.new(data):resolve(st:group(data:groupOf('bm_brodirgrove')), {
    space = '@ext',
    liveSpace = '@ext',
    from = { space = '@ext', x = outdoor[2] + 300, y = outdoor[3], z = outdoor[4] },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
    live = function()
      return {}
    end,
    scannedActor = function()
      return scanned
    end,
  })
  for _, o in ipairs(list) do
    for _, t in ipairs(o.targets or {}) do
      if t.holder then
        return t
      end
    end
  end
end

local t = bookTarget(true)
H.ok(t ~= nil, 'the book step has a carrier target')
H.eq(t and t.space, indoor[1], 'carrier missing at the loaded outdoor spot: go to the other one')
t = bookTarget(false)
H.eq(t and t.space, '@ext', 'nothing scanned yet: the nearest spot stays')

H.done('test_holder_absent')
