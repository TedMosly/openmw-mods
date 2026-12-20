-- kill tracking state, dead/gold/item-alternative requirements, prereq_of, finished-id objectives, manual mark-done, declutter
local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Declutter = require('scripts.wayfinder.logic.declutter')

-- synthetic data ---------------------------------------------------------------------------------------------
local function obj(t)
  t.targets = t.targets or {}
  t.requires = t.requires or {}
  t.hint = t.hint or ''
  t.action = t.action or 'talk'
  return t
end
local quests = {
  rats = {
    stages = {
      [50] = {
        finished = false,
        objectives = {
          obj({ action = 'kill', targets = { 'rat' }, hint = 'Kill Rat (3).', prereq_of = 2 }),
          obj({
            action = 'talk',
            targets = { 'giver' },
            hint = 'Talk to Giver.',
            requires = { { type = 'dead', id = 'rat', count = 3 } },
          }),
        },
      },
      [60] = {
        finished = false,
        objectives = { -- dead require without an explicit kill objective
          obj({
            action = 'talk',
            targets = { 'giver' },
            hint = 'Report.',
            requires = { { type = 'dead', id = 'rat', count = 2 } },
          }),
        },
      },
    },
  },
  gold = {
    stages = {
      [10] = {
        finished = false,
        objectives = {
          obj({
            action = 'talk',
            targets = { 'giver' },
            hint = 'Pay.',
            requires = { { type = 'gold', count = 500 } },
          }),
        },
      },
    },
  },
  alt = {
    stages = {
      [10] = {
        finished = false,
        objectives = {
          obj({
            action = 'talk',
            targets = { 'giver' },
            hint = 'Hand over.',
            requires = {
              {
                type = 'item',
                id = 'amulet_a',
                ids = { 'amulet_a', 'amulet_b', 'amulet_c', 'amulet_d' },
                count = 1,
              },
            },
          }),
        },
      },
    },
  },
  note = {
    stages = {
      [10] = {
        finished = false,
        objectives = {
          obj({ action = 'wait', hint = 'Wait for a day.' }),
          obj({ action = 'talk', targets = { 'giver' }, hint = 'Talk later.' }),
        },
      },
    },
  },
  vote1 = {
    stages = {
      [100] = {
        finished = true,
        objectives = { obj({ action = 'talk', targets = { 'giver' }, hint = 'Vote with the council.' }) },
      },
    },
  },
  vote2 = {
    stages = {
      [10] = {
        finished = false,
        objectives = { obj({ action = 'talk', targets = { 'giver' }, hint = 'Next vote.' }) },
      },
    },
  },
  nostage = {
    stages = {
      [10] = {
        finished = false,
        objectives = { obj({ action = 'talk', targets = { 'giver' }, hint = 'Ten.' }) },
      },
      [30] = {
        finished = false,
        no_text = true,
        objectives = { obj({ action = 'talk', targets = { 'giver' }, hint = 'Thirty (no text).' }) },
      },
    },
  },
}
local locs = {
  rat = { { '@ext', 100, 100, 0 } },
  giver = { { '@ext', 500, 0, 0 } },
  amulet_a = { { '@ext', 1, 1, 0 } },
  amulet_b = { { '@ext', 2, 2, 0 } },
  amulet_c = { { '@ext', 3, 3, 0 } },
  amulet_d = { { '@ext', 4, 4, 0 } },
}
local names = {
  rat = 'Cave Rat',
  giver = 'Giver',
  amulet_a = 'Amulet A',
  amulet_b = 'Amulet B',
  amulet_c = 'Amulet C',
  amulet_d = 'Amulet D',
}
local data = {
  quest = function(_, id)
    return quests[id]
  end,
  locations = function(_, id)
    return locs[id]
  end,
  name = function(_, id)
    return names[id]
  end,
  groupOf = function(_, id)
    return id
  end,
  groupInfo = function(_, gid)
    return { name = gid, unobtainable = (gid == 'cut') }
  end,
}
local res = Resolver.new(data)

local function ctx(o)
  local c = {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    count = function()
      return 0
    end,
  }
  for k, v in pairs(o or {}) do
    c[k] = v
  end
  return c
end
local function group(id, _stage, extra)
  local g = { id = id, started = { id }, finished = false }
  for k, v in pairs(extra or {}) do
    g[k] = v
  end
  return g
end
local function stageOf(map)
  return function(id)
    return map[id] or 0, map[id] ~= nil, false
  end
end

-- explicit kill objective with prereq_of: not duplicated, listed before the parent, hidden once the count is met
local list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 50 }),
    dead = function()
      return 1
    end,
  })
)
H.eq(#list, 2, 'kill + talk, no derived duplicate')
H.eq(list[1].action, 'kill', 'explicit kill first')
H.eq(list[1].prereqOf, 2, 'prereqOf kept')
H.eq(list[2].waiting, true, 'parent waits for the kill')
H.eq(list[2].action, 'talk', 'parent second')
H.eq(list[1].hint, 'Kill Cave Rat (1/3).', 'explicit kill shows n/N')
H.eq(list[1].parentKey, 'rats:50:2', 'explicit step retains its parent')
H.eq(list[1].markKey, 'rats:50:2:req:1', 'mark only this requirement')
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 50 }),
    dead = function()
      return 3
    end,
  })
)
H.eq(#list, 1, 'kill objective hidden once the count is met')
H.eq(list[1].action, 'talk', 'only the talk remains')
H.eq(list[1].waiting, nil, 'no longer waiting')

-- A manual kill override must leave a second requirement pending.
do
  local stage = quests.rats.stages[50]
  local reqs = stage.objectives[2].requires
  reqs[2] = { type = 'item', id = 'amulet_a', count = 1 }
  local function marked(key)
    local c = ctx({ stageOf = stageOf({ rats = 50 }) })
    c.manual = function(k)
      return k == key
    end
    return res:resolve(group('rats'), c)
  end
  local steps = marked('rats:50:2:req:1')
  H.eq(#steps, 2, 'still need to collect the amulet and report')
  H.eq(steps[1].markKey, 'rats:50:2:req:2', 'remaining item keeps its own key')
  H.eq(steps[2].waiting, true, 'parent waits for the remaining item')
  H.eq(steps.manualUndos[1].key, 'rats:50:2:req:1', 'the kill override can be undone')
  local legacy = marked('rats:50:2')
  H.eq(#legacy, 1, 'existing parent-level marks still satisfy both requirements')
  H.eq(legacy[1].markedDone, true, 'a legacy mark can still be undone')
  reqs[2] = nil
end

-- dead require without explicit kill: derived kill sub-objective with n/N progress
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 60 }),
    dead = function()
      return 1
    end,
  })
)
H.eq(#list, 2, 'derived kill + talk')
H.eq(list[1].action, 'kill', 'derived kill first')
H.eq(list[1].deadId, 'rat', 'deadId')
H.eq(list[1].derived, true, 'derived')
H.ok(list[1].hint:find('1/2', 1, true), 'progress in hint')
H.eq(list[1].progress.have, 1, 'progress have')
H.eq(list[1].progress.need, 2, 'progress need')
H.eq(list[1].targets[1].x, 100, 'kill points at the rat location')
H.eq(list[2].waiting, true, 'talk waits')
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 60 }),
    dead = function()
      return 2
    end,
  })
)
H.eq(#list, 1, 'met -> straight to the talk')
H.eq(list[1].waiting, nil, 'not waiting')
-- live position replaces the location
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 60 }),
    dead = function()
      return 0
    end,
    live = function(id)
      if id == 'rat' then
        return { { x = 7, y = 8, z = 9 } }
      end
    end,
  })
)
H.eq(list[1].targets[1].x, 7, 'live position used')
H.eq(list[1].targets[1].live, true, 'flagged live')

-- manual mark-done satisfies the requirement for that stage only
local key = 'rats:60:1'
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 60 }),
    dead = function()
      return 0
    end,
    manual = function(k)
      return k == key
    end,
  })
)
H.eq(#list, 1, 'marked done: no sub-objective')
H.eq(list[1].markedDone, true, 'flagged marked')
H.eq(list[1].waiting, nil, 'not waiting')
list = res:resolve(
  group('rats'),
  ctx({
    stageOf = stageOf({ rats = 50 }),
    dead = function()
      return 0
    end,
    manual = function(k)
      return k == key
    end,
  })
)
H.eq(list[#list].waiting, true, 'other stage unaffected')

-- gold: no marker, a note sub-line, parent keeps pointing at its target
list = res:resolve(
  group('gold'),
  ctx({
    stageOf = stageOf({ gold = 10 }),
    gold = function()
      return 120
    end,
  })
)
H.eq(#list, 2, 'gold note + talk')
H.eq(list[1].gold, true, 'gold flagged')
H.eq(#list[1].targets, 0, 'gold has no targets (never a marker)')
H.ok(list[1].hint:find('500', 1, true) and list[1].hint:find('120', 1, true), 'need/have text')
H.eq(list[1].action, 'note', 'note action')
H.eq(list[2].waiting, nil, 'parent not waiting on gold')
H.eq(#list[2].targets, 1, 'parent keeps its target')
list = res:resolve(
  group('gold'),
  ctx({
    stageOf = stageOf({ gold = 10 }),
    gold = function()
      return 500
    end,
  })
)
H.eq(#list, 1, 'enough gold -> no note')

-- item alternatives: any one id meets the count; unmet -> union of locations, truncated text
list = res:resolve(
  group('alt'),
  ctx({
    stageOf = stageOf({ alt = 10 }),
    count = function(id)
      return id == 'amulet_c' and 1 or 0
    end,
  })
)
H.eq(#list, 1, 'any one alternative satisfies')
H.eq(list[1].waiting, nil, 'not waiting')
list = res:resolve(group('alt'), ctx({ stageOf = stageOf({ alt = 10 }) }))
H.eq(#list, 2, 'get + talk')
H.eq(#list[1].targets, 4, 'union of all alternative locations')
H.ok(list[1].hint:find('any of:', 1, true), 'any-of text')
H.ok(list[1].hint:find('...', 1, true), 'long alternative list truncated')
H.ok(not list[1].hint:find('Amulet D', 1, true), 'fourth name not shown')

-- wait / note objective listed normally with no targets; a later objective keeps its target
list = res:resolve(group('note'), ctx({ stageOf = stageOf({ note = 10 }) }))
H.eq(list[1].action, 'wait', 'wait first')
H.eq(#list[1].targets, 0, 'no marker for wait')
H.eq(#list[2].targets, 1, 'later objective has a target')

-- finished ids keep objectives while the group is not finished (vote-style groups); finished group shows nothing
local vg = { id = 'vote', started = { 'vote2', 'vote1' }, finished = false }
local function vstage(id)
  if id == 'vote1' then
    return 100, true, true
  end
  return 10, true, false
end
list = res:resolve(vg, ctx({ stageOf = vstage }))
H.eq(#list, 2, 'objectives of the finished id AND the open id')
H.eq(list[1].quest, 'vote2', 'open id first')
H.eq(list[2].quest, 'vote1', 'finished id kept')
vg.finished = true
list = res:resolve(vg, ctx({ stageOf = vstage }))
H.eq(#list, 1, 'finished group: finished id contributes nothing (open id still listed)')
list = res:resolve({ id = 'vote', started = { 'vote1' }, finished = true }, ctx({ stageOf = vstage }))
H.eq(#list, 0, 'fully finished group has no objectives')

-- stage fallback: exact stage wins (also with no_text), else highest defined below
list = res:resolve(group('nostage'), ctx({ stageOf = stageOf({ nostage = 30 }) }))
H.eq(list[1].hint, 'Thirty (no text).', 'exact no_text stage used')
list = res:resolve(group('nostage'), ctx({ stageOf = stageOf({ nostage = 25 }) }))
H.eq(list[1].hint, 'Ten.', 'fallback to highest stage <= current')
list = res:resolve(group('nostage'), ctx({ stageOf = stageOf({ nostage = 5 }) }))
H.eq(#list, 0, 'no stage defined below -> nothing, no crash')

-- state: kill tracking, dedup, persistence, manual, unobtainable ------------------------------------------------
local st = State.new({ data = data })
H.eq(st:noteDeath('Rat', '0x1'), true, 'first death counted')
H.eq(st:noteDeath('rat', '0x1'), false, 'same ref not counted twice (event + corpse)')
H.eq(st:noteDeath('rat', '0x2'), true, 'other ref counted')
H.eq(st:killCount('RAT'), 2, 'case-insensitive count')
st:setManual('rats:60:1', true)
local saved = st:save()
local st2 = State.new({ data = data })
st2:load(saved)
H.eq(st2:killCount('rat'), 2, 'kills persist')
H.eq(st2:isManual('rats:60:1'), true, 'manual persists')
H.eq(st2:noteDeath('rat', '0x1'), false, 'dedup persists')
st2:setManual('rats:60:1', false)
H.eq(st2:isManual('rats:60:1'), false, 'manual can be undone')
st2:load({ kills = 'garbage', manual = 5 })
H.eq(st2:killCount('rat'), 0, 'bad save data tolerated')

local st3 = State.new({ data = data })
st3:resync({
  cut = { stage = 10, started = true, finished = false },
  rats = { stage = 50, started = true, finished = false },
})
H.ok(st3:group('cut').unobtainable, 'unobtainable flag on the group')
H.eq(st3.selected, 'rats', 'unobtainable group is never auto-selected')
H.eq(st3:cycle(1).id, 'rats', 'cycle skips unobtainable groups')

-- declutter ------------------------------------------------------------------------------------------------------
local r = Declutter.group({})
H.eq(r.primary, nil, 'empty list: no primary')
local o = {
  { derived = true, hint = 'sub1', key = 's1' },
  { prereqOf = 3, hint = 'kill', key = 'k' },
  { hint = 'main', key = 'm' },
  { hint = 'Go', action = 'goto', targetName = 'X', key = 'a1' },
  { hint = 'Go', action = 'goto', targetName = 'X', key = 'a2' },
  { hint = 'Talk', action = 'talk', targetName = 'Y', key = 'a3' },
  { derived = true, hint = 'skipped', key = 'd' },
  { hint = 'Z', action = 'talk', targetName = 'Z', key = 'a4' },
  { hint = 'W', action = 'talk', targetName = 'W', key = 'a5' },
}
r = Declutter.group(o)
H.eq(r.primary.key, 'm', 'primary = first main objective')
H.eq(#r.subs, 2, 'its prerequisites are sub-lines')
H.eq(r.subs[1].key, 's1', 'sub order kept')
H.eq(#r.alts, 4, 'identical target+hint merged, derived entries of alternatives omitted')
H.eq(r.alts[1].key, 'a1', 'first duplicate wins')
local vis, more = Declutter.visibleAlts(r.alts, false, 3)
H.eq(#vis, 3, 'capped at 3')
H.eq(more, 1, 'one more behind show-all')
vis, more = Declutter.visibleAlts(r.alts, true, 3)
H.eq(#vis, 4, 'show all')
H.eq(more, 0, 'nothing hidden')
H.done('test_requires')
