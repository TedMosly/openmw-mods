-- Razing the Forest: the escort leads to the roots, and Unel Lloran is then looked for in the mine shaft.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local ActorPlaces = require('scripts.wayfinder.logic.actorplaces')
local data = Data.new({ prefix = H.dataPrefix })

local merged = ActorPlaces.merge({ a = { 'x' } }, { a = { 'x', 'y' }, b = { 'z' } })
H.eq(#merged.a, 2, 'places merge without duplicates')
H.eq(merged.b and merged.b[1], 'z', 'new actors are added')
local fixes = require('scripts.wayfinder.data.actor_place_fixes')
H.eq(
  fixes['unel lloran'] and fixes['unel lloran'][1],
  'raven rock, abandoned mine shaft',
  'Unel waits in the mine'
)

if not data:load('quests_index') or not data:groupOf('co_10') then
  print('test_moved_after_escort: no generated Bloodmoon data, skipped')
  return
end
local function stepsAt(stage, unelAt)
  local st = State.new({ data = data })
  st:resync({ co_10 = { stage = stage, started = true, finished = false } })
  local r = Resolver.new(data)
  r.altPlaces = ActorPlaces.merge(data:load('actor_places'), fixes)
  return r:resolve(st:group('co_10'), {
    space = 'raven rock, abandoned mine shaft',
    liveSpace = 'raven rock, abandoned mine shaft',
    from = { space = 'raven rock, abandoned mine shaft', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
    live = function(id)
      if id == 'unel lloran' and unelAt then
        return { { space = 'raven rock, abandoned mine shaft', x = unelAt[1], y = unelAt[2], z = 0 } }
      end
      return {}
    end,
  })
end
local function escort(list)
  for _, o in ipairs(list) do
    if o.action == 'escort' then
      return o
    end
  end
end
local o = escort(stepsAt(60, { 100, 50 }))
local t = o and o.targets and o.targets[1]
H.eq(t and t.id, 'act_ex_colony_root_3', 'Unel beside the player: the escort leads to the roots')
o = escort(stepsAt(60, nil))
t = o and o.targets and o.targets[1]
H.eq(t and t.id, 'unel lloran', 'Unel not seen: the escort leads back to him')
-- escorts read from their scripts: a cell to enter, an NPC to reach, or a place to leave
local function escortAt(q, stage, space, companion)
  if not data:groupOf(q) then
    return nil
  end
  local st = State.new({ data = data })
  st:resync({ [q] = { stage = stage, started = true, finished = false } })
  local list = Resolver.new(data):resolve(st:group(q), {
    space = space,
    liveSpace = space,
    from = { space = space, x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
    live = function(id)
      if id == companion then
        return { { space = space, x = 50, y = 50, z = 0 } }
      end
      return {}
    end,
  })
  return escort(list)
end
-- the quest data is there, so its escort step must be too (no silent skip)
local function escortOf(q, stage, space, companion)
  local found = escortAt(q, stage, space, companion)
  H.ok(found, q .. ' ' .. stage .. ': an escort step is shown')
  return found or { targets = {} }
end
local e = escortOf('hr_finddalobar', 50, '@ext', 'mathis dalobar')
H.eq(e.targets[1] and e.targets[1].space, 'maar gan, shrine', 'Mathis Dalobar: led to the Maar Gan shrine')
e = escortOf('hr_rescuesarethi', 50, 'ald-ruhn, sarethi manor', 'varvur sarethi')
H.eq(e.targets[1] and e.targets[1].id, 'athyn sarethi', 'Varvur Sarethi: led to his father')
e = escortOf('il_damsel', 10, 'abernanit', 'dandsa')
H.eq(e.targets[1] and e.targets[1].id, 'dandsa', 'Dandsa: no destination inside Abernanit')
if H.locale == 'en' then
  H.eq(e.hint, 'Escort Dandsa out of Abernanit.', 'Dandsa: the escort leads out of Abernanit')
end
H.ok(
  fixes['mathis dalobar'] and fixes['mathis dalobar'][1] == 'maar gan, shrine',
  'Mathis is looked for where the escort ends'
)

H.done('test_moved_after_escort')
