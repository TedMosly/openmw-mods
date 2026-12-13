-- Quest actors missing from their data placement: stale marking, the global-search answer (ctx.found),
-- and the "answer is out of date" check, which in an exterior only applies close to the player.
local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = H.data()
local st = State.new({ data = data })
st:resync({ a1_1_findspymaster = { stage = 5, started = true, finished = false } })
local g = st:group('a1_1_findspymaster')

local HOUSE = "balmora, caius cosades' house"
local function ctx(over)
  local c = {
    space = '@ext', from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id) return st:stageOf(id) end,
    count = function() return 0 end,
    tr = function(key, args) return key .. (args and args.place and ('|' .. args.place) or '') end,
  }
  for k, v in pairs(over or {}) do c[k] = v end
  return c
end
local function talkOf(list)
  for _, o in ipairs(list) do if o.action == 'talk' then return o end end
end

-- 1. player in the house, live scan done, Caius not there -> placement stale, global search requested
local res = Resolver.new(data)
local inHouse = { space = HOUSE, x = 0, y = 0, z = 0 }
local list = res:resolve(g, ctx({ space = HOUSE, from = inHouse, liveSpace = HOUSE, live = function() return nil end }))
local talk = talkOf(list)
H.ok(talk ~= nil, 'talk objective kept')
H.eq(talk.targets[1].stale, true, 'placement marked stale')
H.ok(res.wantSearch and res.wantSearch['caius cosades'], 'global search requested')
H.ok(talk.hint:find('hint_actor_moved', 1, true) ~= nil, 'moved note')
res.wantSearch = nil

-- 2. answer: Caius is outdoors, far from the player who is also outdoors -> route to the answer
local foundFar = { space = '@ext', x = 50000, y = 50000, z = 0, at = 0 }
list = res:resolve(g, ctx({ liveSpace = '@ext', live = function() return nil end,
  found = function(id) return id == 'caius cosades' and foundFar or nil end }))
talk = talkOf(list)
local hasFound = false
for _, t in ipairs(talk.targets) do if t.found and t.x == 50000 then hasFound = true end end
H.ok(hasFound, 'far exterior answer used while the player is outdoors')
H.ok(talk.hint:find('hint_actor_found', 1, true) ~= nil, 'found note')
H.eq(res.wantSearch and res.wantSearch['caius cosades'] or nil, nil, 'no new search for a usable answer')
res.wantSearch = nil

-- 3. answer is a spot right next to the player outdoors, but the live scan doesn't see him -> out of date, ask again
local foundNear = { space = '@ext', x = 300, y = 0, z = 0, at = 0 }
list = res:resolve(g, ctx({ liveSpace = '@ext', live = function() return nil end,
  found = function(id) return id == 'caius cosades' and foundNear or nil end }))
talk = talkOf(list)
hasFound = false
for _, t in ipairs(talk.targets) do if t.found then hasFound = true end end
H.eq(hasFound, false, 'nearby answer not seen by the scan is dropped')
H.ok(res.wantSearch and res.wantSearch['caius cosades'], 'search requested again')
res.wantSearch = nil

-- 4. answer: dead -> note, no route to a corpse elsewhere
list = res:resolve(g, ctx({ liveSpace = '@ext', live = function() return nil end,
  found = function() return { space = '@ext', x = 50000, y = 50000, z = 0, dead = true } end }))
talk = talkOf(list)
H.ok(talk.hint:find('hint_actor_dead', 1, true) ~= nil, 'dead note')

-- 5. Caius back in the house and seen by the scan -> live target, stale flag cleared
list = res:resolve(g, ctx({ space = HOUSE, from = inHouse, liveSpace = HOUSE,
  live = function(id) if id == 'caius cosades' then return { { space = HOUSE, x = 5, y = 6, z = 0 } } end end }))
talk = talkOf(list)
H.eq(talk.targets[1].live, true, 'live target')
H.eq(talk.targets[1].stale, nil, 'not stale')
H.ok(not talk.hint:find('hint_actor', 1, true), 'no moved note')

H.done('test_moved_actor')
