-- Under Siege: Falco takes the Tattered Note only once all ten Nords in Raven Rock Mine are dead.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('co_13') then
  print('test_colony_nords: no generated Bloodmoon data, skipped')
  return
end

local function steps(deadSet)
  local st = State.new({ data = data })
  st:resync({ co_13 = { stage = 10, started = true, finished = false } })
  return Resolver.new(data):resolve(st:group('co_13'), {
    space = '@ext',
    liveSpace = '@ext',
    from = { space = '@ext', x = -197000, y = 160000, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function(id)
      return id == 'bk_colony_toralf' and 1 or 0
    end,
    dead = function(id)
      return deadSet[id] and 1 or 0
    end,
    live = function()
      return {}
    end,
  })
end

local function kills(list)
  local out = {}
  for _, o in ipairs(list) do
    if o.action == 'kill' and o.deadId then
      out[o.deadId] = true
    end
  end
  return out
end

local list = steps({ toralf_b = true, audmund_b = true })
local k = kills(list)
H.ok(k.vigunn and k.balfring and k.alfbrand_b, 'Nords still alive are listed to kill')
H.ok(not k.toralf_b and not k.audmund_b, 'dead Nords are not listed')
local n = 0
for _ in pairs(k) do
  n = n + 1
end
H.eq(n, 8, 'eight Nords left')

local all = {}
for _, id in ipairs({
  'alfbrand_b',
  'audmund_b',
  'balfring',
  'bryngrim_b',
  'eifid',
  'fjorkvar',
  'ormvard_b',
  'toralf_b',
  'valgeir_b',
  'vigunn',
}) do
  all[id] = true
end
list = steps(all)
H.eq(next(kills(list)), nil, 'all ten dead: no kill step left')
local bring
for _, o in ipairs(list) do
  if o.action == 'bring' then
    bring = o
  end
end
H.ok(bring ~= nil and not bring.waiting, 'all ten dead: hand the note to Falco')

H.done('test_colony_nords')
