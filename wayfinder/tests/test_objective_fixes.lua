-- data/objective_fixes.lua against the generated data: a Skaal stone whose ritual is done is no longer offered.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') or not data:groupOf('bm_stones') then
  print('test_objective_fixes: no generated Bloodmoon data, skipped')
  return
end

local function stonesOffered(stages)
  local st = State.new({ data = data })
  local quests = {}
  for id, n in pairs(stages) do
    quests[id] = { stage = n, started = true, finished = false }
  end
  st:resync(quests)
  local res = Resolver.new(data)
  local list = res:resolve(st:group('bm_stones'), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
  })
  local out = {}
  for _, o in ipairs(list) do
    for _, t in ipairs(o.targets or {}) do
      local stone = type(t.id) == 'string' and t.id:match('^act_bm_stone_(%a+)_')
      if stone and o.action == 'activate' then
        out[stone] = true
      end
    end
  end
  return out
end

-- the reported save: stage 66, Ritual of Beasts closed (100), Sun not started
local s = stonesOffered({ bm_stones = 66, bm_beasts = 100 })
H.eq(s.beast, nil, 'stage 66, beasts done: Beast Stone not offered')
H.ok(s.sun, 'stage 66: Sun Stone still offered')

-- before the fix this stone showed: the same stage while the ritual is still open keeps it
s = stonesOffered({ bm_stones = 66, bm_beasts = 50 })
H.ok(s.beast, 'stage 66, beasts at 50 (not registered yet): Beast Stone offered')

-- every stone with its ritual closed disappears at the stages that list it
local rituals = {
  beast = 'bm_beasts',
  earth = 'bm_earth',
  tree = 'bm_trees',
  sun = 'bm_sun',
  wind = 'bm_wind',
  water = 'bm_water',
}
for _, stage in ipairs({ 60, 62, 64, 66, 68, 70 }) do
  local open = stonesOffered({ bm_stones = stage })
  for stone, ritual in pairs(rituals) do
    if open[stone] then
      local done = stonesOffered({ bm_stones = stage, [ritual] = 100 })
      H.eq(done[stone], nil, string.format('stage %d: %s stone hidden once %s is 100', stage, stone, ritual))
    end
  end
end

-- Ritual of the Sun: the ice wall breaks only at BM_Sun 30 with the Flaming Eye (icewallScript)
local function sunActions(stage, eye)
  local st = State.new({ data = data })
  st:resync({ bm_sun = { stage = stage, started = true, finished = false } })
  local list = Resolver.new(data):resolve(st:group('bm_sun'), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function(id)
      return id == 'ingred_eyeball_unique' and eye or 0
    end,
  })
  local wall, getEye = false, false
  for _, o in ipairs(list) do
    for _, t in ipairs(o.targets or {}) do
      if t.id == 'bm_ice_wall' then
        wall = true
      end
    end
    if o.action == 'get' then
      getEye = true
    end
  end
  return wall, getEye
end
if data:groupOf('bm_sun') then
  local wall, getEye = sunActions(10, 0)
  H.eq(wall, false, 'Sun 10: ice wall not offered yet')
  wall = sunActions(20, 0)
  H.eq(wall, false, 'Sun 20: ice wall not offered yet')
  wall, getEye = sunActions(30, 0)
  H.ok(wall and getEye, 'Sun 30 without the eye: get the eye, then the wall')
  wall, getEye = sunActions(30, 1)
  H.ok(wall and not getEye, 'Sun 30 with the eye: the wall only')
end

-- script conditions on another quest: shrines of the Four Corners, Hlaalu writs
local function objectivesOf(gid, stages)
  local st = State.new({ data = data })
  local quests = {}
  for id, n in pairs(stages) do
    quests[id] = { stage = n, started = true, finished = n >= 100 }
  end
  st:resync(quests)
  local list = Resolver.new(data):resolve(st:group(gid), {
    space = '@ext',
    from = { space = '@ext', x = 0, y = 0, z = 0 },
    stageOf = function(id)
      return st:stageOf(id)
    end,
    count = function()
      return 0
    end,
  })
  local targets = {}
  for _, o in ipairs(list) do
    for _, t in ipairs(o.targets or {}) do
      targets[t.id] = true
    end
  end
  return targets, list
end
if data:groupOf('tt_aldsotha') then
  local t = objectivesOf('tt_aldsotha', { tt_aldsotha = 10 })
  H.eq(t.active_dae_mehrunes_as, nil, 'Ald Sotha before Dagon Fel: statue not offered as a step')
  t = objectivesOf('tt_aldsotha', { tt_aldsotha = 10, tt_dagonfel = 100 })
  H.ok(t.active_dae_mehrunes_as, 'Ald Sotha after Dagon Fel: statue offered')
  t = objectivesOf('tt_balur', { tt_balur = 10, tt_dagonfel = 100 })
  H.eq(t.active_dae_molagbal2, nil, 'Bal Ur before Ald Sotha: statue not offered as a step')
  t = objectivesOf('tt_balur', { tt_balur = 10, tt_dagonfel = 100, tt_aldsotha = 100 })
  H.ok(t.active_dae_molagbal2, 'Bal Ur after both: statue offered')
end

-- Ritual of Earth, stages 10/20: the hint names the cave as the game's map does (cell "Cave of Hidden Music"; the
-- German, French and Russian games show their own cell names)
if data:groupOf('bm_earth') then
  local cave = {
    en = 'Cave of Hidden Music.',
    de = 'Höhle der verborgenen Melodie',
    fr = 'caverne de la Musique cachée',
    ru = 'Пещера Скрытой Музыки',
  }
  for _, stage in ipairs({ 10, 20 }) do
    local _, list = objectivesOf('bm_earth', { bm_earth = stage })
    local want = cave[H.locale]
    H.ok(want, 'cave name known for ' .. H.locale)
    local hint = ''
    for _, o in ipairs(list or {}) do
      hint = hint .. ' | ' .. (o.hint or '')
    end
    H.ok(hint:lower():find(want:lower(), 1, true), 'Earth ' .. stage .. ': hint names the cave: ' .. hint)
  end
end

-- Ritual of Earth: both strike orders point at the three hollow stalagmites, not the music loop
if data:groupOf('bm_earth') then
  for _, stage in ipairs({ 30, 40 }) do
    local t, list = objectivesOf('bm_earth', { bm_earth = stage })
    H.ok(
      t.act_bm_pipe_01 and t.act_bm_pipe_02 and t.act_bm_pipe_03,
      'Earth ' .. stage .. ': the three stalagmites'
    )
    H.eq(t.act_bm_pipe_05, nil, 'Earth ' .. stage .. ': not the invisible music loop')
    if H.locale == 'en' then
      H.ok(
        (list[1].hint or ''):find(
          stage == 30 and 'middle, north, south, north' or 'south, north, middle, south',
          1,
          true
        ),
        'Earth ' .. stage .. ': the strike order is in the hint'
      )
    end
  end
end

-- Skaal stones, every stage 60-70 x every set of done rituals: each open stone listed exactly once, done ones never
do
  local ritualOf = {
    beast = 'bm_beasts',
    earth = 'bm_earth',
    tree = 'bm_trees',
    sun = 'bm_sun',
    wind = 'bm_wind',
    water = 'bm_water',
  }
  local names = { 'beast', 'earth', 'tree', 'sun', 'wind', 'water' }
  local bad = {}
  for _, stage in ipairs({ 60, 62, 64, 66, 68, 70 }) do
    for mask = 0, 63 do
      local stages = { bm_stones = stage }
      for b, n in ipairs(names) do
        if math.floor(mask / 2 ^ (b - 1)) % 2 == 1 then
          stages[ritualOf[n]] = 100
        end
      end
      local st = State.new({ data = data })
      local quests = {}
      for id, n in pairs(stages) do
        quests[id] = { stage = n, started = true, finished = n >= 100 }
      end
      st:resync(quests)
      local list = Resolver.new(data):resolve(st:group('bm_stones'), {
        space = '@ext',
        from = { space = '@ext', x = 0, y = 0, z = 0 },
        stageOf = function(id)
          return st:stageOf(id)
        end,
        count = function()
          return 0
        end,
      })
      local seen = {}
      for _, o in ipairs(list) do
        for _, t in ipairs(o.targets or {}) do
          local stone = type(t.id) == 'string' and t.id:match('^act_bm_stone_(%a+)_')
          if stone and o.action == 'activate' then
            seen[stone] = (seen[stone] or 0) + 1
          end
        end
      end
      for _, n in ipairs(names) do
        local want = stages[ritualOf[n]] == 100 and 0 or 1
        if (seen[n] or 0) ~= want then
          bad[#bad + 1] = string.format('%d/%02d %s=%d', stage, mask, n, seen[n] or 0)
        end
      end
    end
  end
  H.eq(
    #bad,
    0,
    'stones at every stage and every combination: ' .. table.concat(bad, ' ', 1, math.min(#bad, 8))
  )
end

-- Dead ends stay without a step: at Bal Molagmer 60 Stacey's ==60 INFO (no result) answers before the one that writes
-- 100, and Danso refuses at 60 too; at Ahnassi 90 the "share a gift" INFO for >= 90 answers before the robe ones.
-- Adding the dialogue row there sent the player to an NPC with nothing to say.
for _, c in ipairs({
  { 'tg_ss_churchpolice', 60, 'info:12110311893013414604' },
  { 'romance_ahnassi', 90, 'info:26858293782045022526' },
}) do
  if data:groupOf(c[1]) then
    local shown = 0
    for _, o in ipairs(data:quest(c[1]).stages[c[2]].objectives or {}) do
      if o.src == c[3] then
        shown = shown + 1
      end
    end
    H.eq(shown, 0, c[1] .. ' ' .. c[2] .. ': the unanswerable dialogue is not offered')
  end
end

-- The Ritual of Earth rows name the cave and the strike orders in every locale, never the record ids
if data:groupOf('bm_earth') then
  local q = data:quest('bm_earth')
  local hints = {}
  for _, n in ipairs({ 10, 20, 30, 40 }) do
    for _, o in ipairs(q.stages[n].objectives) do
      H.ok(not (o.hint or ''):find('act_bm_pipe', 1, true), 'bm_earth ' .. n .. ': no record id in the hint')
      H.ok(not (o.hint or ''):find('stalreset', 1, true), 'bm_earth ' .. n .. ': no reset id in the hint')
      if n >= 30 then
        hints[n] = o.hint
      end
    end
  end
  H.ok(hints[30] and hints[40] and hints[30] ~= hints[40], 'bm_earth: the two strike orders read differently')
end

-- Every fix must find its row in every locale's packs: rule ids hash the locale's own texts, so a fix keyed by the id of
-- one locale reaches the other locales through the equivalent rule (logic/questpack.lua). A key that hits nothing here
-- is a fix that silently does nothing.
do
  local fixes = require('scripts.wayfinder.data.objective_fixes')
  local questpack = require('scripts.wayfinder.logic.questpack')
  local hits = questpack.hits
  for _, info in pairs(data:index().groups) do
    for _, qid in ipairs(info.ids or {}) do
      data:quest(qid)
    end
  end
  -- variants of a2_2_6thhouse -> 5 (Caius' report) that the French pack has under another confidence only
  local noVariant = { fr = { ['07112c806c5767a5'] = true, ['31ce55052e647bbd'] = true } }
  local lost = {}
  local function check(label, tbl)
    for k in pairs(tbl) do
      if k:match('^%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x$') and not (hits[tbl] and hits[tbl][k]) then
        -- a locale whose game files lack the dialogue altogether (another edition's INFO ids) has nothing to fix
        if questpack.seenSrc[questpack.keySrc[k]] and not (noVariant[H.locale] or {})[k] then
          lost[#lost + 1] = label .. k
        end
      end
    end
  end
  check('', fixes)
  check('disposition ', fixes.disposition)
  table.sort(lost)
  H.eq(#lost, 0, 'fix keys that match no row in this locale: ' .. table.concat(lost, ' '))
end

-- Listed fix keys that are the same game rule (same rule signature, see logic/questpack.lua) are merged for the
-- locales that have another id; they must not contradict each other, or the winner would depend on pairs() order.
do
  local fixes = require('scripts.wayfinder.data.objective_fixes')
  local questpack = require('scripts.wayfinder.logic.questpack')
  local merged, conflicts = 0, {}
  local ls = io.popen('ls mod/scripts/wayfinder/data/rules')
  for file in ls:lines() do
    local name = file:match('^(.+)%.lua$')
    local rules = name and require('scripts.wayfinder.data.rules.' .. name)
    for label, tbl in pairs({ fixes = fixes, disposition = fixes.disposition }) do
      for _, keys in pairs(rules and questpack.listedBySig(rules, tbl) or {}) do
        if #keys > 1 then
          merged = merged + 1
          if questpack.groupFix(tbl, keys) == nil then
            conflicts[#conflicts + 1] = label .. ':' .. table.concat(keys, '/')
          end
        end
      end
    end
  end
  ls:close()
  table.sort(conflicts)
  H.ok(merged > 0, 'the Yagrum fixes share a signature')
  H.eq(
    #conflicts,
    0,
    'listed fix keys with one signature but conflicting fixes: ' .. table.concat(conflicts, ' ')
  )
  local a = { hintIf = { x = 'y' } }
  H.ok(
    questpack.groupFix({ a = a, b = { hintIf = { z = 'w' } } }, { 'a', 'b' }),
    'disjoint hint rewrites merge'
  )
  H.eq(
    questpack.groupFix({ a = a, b = { hintIf = { x = 'other' } } }, { 'a', 'b' }),
    nil,
    'conflicting rewrites fail'
  )
  H.eq(
    questpack.groupFix({ a = a, b = { action = 'kill' } }, { 'a', 'b' }) ~= nil,
    true,
    'extra fields merge'
  )
  H.eq(
    questpack.groupFix({ a = { action = 'talk' }, b = { action = 'kill' } }, { 'a', 'b' }),
    nil,
    'clash fails'
  )
  -- nested conditions are compared by content, not by table address
  local sigA = questpack.sigOf({ requires = { { type = 'journal', id = 'a', value = { 1, 2 } } } })
  local sigB = questpack.sigOf({ requires = { { type = 'journal', id = 'a', value = { 1, 2 } } } })
  H.eq(sigA, sigB, 'signature of nested tables does not depend on table addresses')
end

-- Guard for regenerated data: an "activate" row with no condition next to the same activation gated on another
-- quest's step (the Skaal stone pattern) must carry a fix. Talk rows are left out on purpose: the same speaker
-- often has a gated topic and an unrelated one, and hiding the second would be wrong.
local function key(o)
  return (o.action or '') .. '|' .. table.concat(o.targets or {}, ',')
end
local uncovered = {}
for _, info in pairs(data:index().groups) do
  for _, qid in ipairs(info.ids or {}) do
    local q = data:quest(qid)
    if q then
      local gated = {}
      local stages = { q.start }
      for _, st in pairs(q.stages) do
        stages[#stages + 1] = st
      end
      for _, st in ipairs(stages) do
        for _, o in ipairs(st.objectives or {}) do
          for _, r in ipairs(o.requires or {}) do
            if
              o.action == 'activate'
              and r.type == 'journal'
              and r.id ~= qid
              and (r.op == '==' or r.op == '=')
            then
              gated[key(o)] = true
            end
          end
        end
      end
      for _, st in ipairs(stages) do
        for _, o in ipairs(st.objectives or {}) do
          if gated[key(o)] and #(o.requires or {}) == 0 then
            uncovered[#uncovered + 1] = qid .. ' ' .. key(o)
          end
        end
      end
    end
  end
end
H.eq(#uncovered, 0, 'no unconditioned activation beside a gated one: ' .. table.concat(uncovered, '; '))

-- Hircine's Hunt: with Carius following, the Glowing Key that opens the maze gate is the first step
if data:groupOf('bm_wildhunt') then
  for _, stage in ipairs({ 42, 49 }) do
    local _, list = objectivesOf('bm_wildhunt', { bm_wildhunt = stage })
    local first = list[1]
    H.eq(first and first.action, 'get', 'Hunt ' .. stage .. ': first step is a pick-up')
    H.eq(
      first and first.targets[1] and first.targets[1].id,
      'key_hircine1',
      'Hunt ' .. stage .. ': the Glowing Key'
    )
  end
end

H.done('test_objective_fixes')
