-- data/start_fixes.lua against the generated data: East Empire Company quests gated on the Raven Rock choice.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.data.start_fixes') and require('scripts.wayfinder.logic.data')
local State = require('scripts.wayfinder.logic.state')
local data = Data.new({ prefix = H.dataPrefix })
if not data:load('quests_index') then
  print('test_start_fixes: no generated data, skipped')
  return
end

local fixes = require('scripts.wayfinder.data.start_fixes')
local starts = data:starts()
for gid in pairs(fixes) do
  H.ok(starts[gid], 'start entry exists: ' .. gid)
end

local function status(quests)
  local st = State.new({ data = data })
  st:resync(quests)
  local out = {}
  for _, g in ipairs(st:unstartedGroups()) do
    out[g.id] = g.status
  end
  return out
end
local function q(stage)
  return { stage = stage, started = true, finished = stage >= 40 }
end

-- before the choice: both sides' quests wait for "Making a Choice"
local s = status({ co_choice = q(25) })
H.eq(s.co_6a, 'locked', 'Carnius quest locked before the choice')
H.eq(s.co_6, 'locked', 'Falco quest locked before the choice')
H.eq(s.co_4, 'locked', 'either-side quest locked before the choice')

-- sided with Carnius (CO_Choice 50): his quests open, Falco's are gone
s = status({ co_choice = q(50) })
H.eq(s.co_6a, 'available', 'Carnius quest available after siding with him')
H.ok(s.co_9a ~= nil, 'Stop the Messenger offered after siding with Carnius')
H.eq(s.co_6, nil, 'Falco quest gone after siding with Carnius')
H.eq(s.co_12, nil, 'Falco quest gone after siding with Carnius (co_12)')
H.eq(s.co_4, 'available', 'either-side quest available')

-- sided with Falco (CO_Choice 40): the other way round
s = status({ co_choice = q(40) })
H.eq(s.co_12, 'available', 'Falco quest available after siding with him (co_12)')
H.eq(s.co_6, 'locked', 'co_6 still waits for its own generated gate (co_5 done)')
H.eq(s.co_6a, nil, 'Carnius quest gone after siding with Falco')
H.eq(s.co_13a, nil, 'Carnius quest gone after siding with Falco (co_13a)')
H.eq(s.co_9a, nil, 'Stop the Messenger gone after siding with Falco')

-- generated gates are kept, the fix only adds to them
local co10 = starts.co_10
local hasOwn, hasFix = false, false
for _, g in ipairs(co10.gates) do
  if g.id == 'co_9a' then
    hasOwn = true
  end
  if g.id == 'co_choice' then
    hasFix = true
  end
end
H.ok(hasOwn and hasFix, 'co_10 keeps its generated gate and gets the choice gate')
-- merged once only
local n = #data:starts().co_10.gates
H.eq(#data:starts().co_10.gates, n, 'fixes merged once')

-- mwscript globals (requireGlobals): unknown -> as before; not met -> not offered; met -> offered as usual
local function statusG(quests, globals)
  local st = State.new({ data = data })
  st:resync(quests)
  if globals then
    st:setGlobals(globals)
  end
  local out = {}
  for _, gg in ipairs(st:unstartedGroups()) do
    out[gg.id] = gg.status
  end
  return out, st
end
local base = statusG({})
H.ok(
  base.va_vamphunter ~= nil and base.va_vampcountess ~= nil,
  'globals not read yet: vampire quests listed as before'
)
local sg, stg = statusG({}, { vampclan = 0, freedslavescounter = 3, skaalattack = 0, colonystate = 0 })
H.eq(sg.va_vamphunter, nil, 'not a vampire: Aundae quest hidden')
H.eq(sg.va_vampcountess, nil, 'not a vampire: Berne quest hidden')
H.eq(sg.ms_jobashaabolitionist, nil, '3 slaves freed: abolitionist quest hidden')
H.eq(sg.bm_skaalattack, nil, 'Skaal attack not under way: hidden')
sg = statusG({}, { vampclan = 2, freedslavescounter = 31 })
H.eq(sg.va_vamphunter, nil, 'Berne vampire: Aundae quest hidden')
H.ok(sg.va_vampcountess ~= nil, 'Berne vampire: Berne quest listed')
H.ok(sg.ms_jobashaabolitionist ~= nil, '31 slaves freed: abolitionist quest listed')
local names = stg:globalNames()
H.eq(
  table.concat(names, ','),
  'colonystate,freedslavescounter,pcwerewolf,skaalattack,vampclan',
  'globals the player script asks for'
)
H.eq(stg:setGlobals({ vampclan = 0 }), false, 'same value: no change, no revision bump')
H.eq(stg:setGlobals({ vampclan = 1 }), true, 'new value: change reported')

local _, pending = statusG({})
H.ok(pending:select('ms_jobashaabolitionist'), 'select before first global reply')
pending:setGlobals({ freedslavescounter = 0 })
H.eq(pending.selected, nil, 'clear selection when the reply excludes the quest')

-- werewolf quests only for a werewolf; the Mournhold attack only after the Mazed Band
do
  local function st(quests, globals)
    local S = State.new({ data = data })
    S:resync(quests)
    if globals then
      S:setGlobals(globals)
    end
    local out = {}
    for _, g in ipairs(S:unstartedGroups()) do
      out[g.id] = g.status
    end
    return out
  end
  local s0 = st({}, { pcwerewolf = 0 })
  H.eq(s0.bm_ceremony2, nil, 'not a werewolf: Hircine quest hidden')
  local s1 = st({}, { pcwerewolf = 1 })
  H.ok(s1.bm_ceremony2 ~= nil, 'werewolf: Hircine quest listed')
  -- the generated hint of every locale names the script; the fix replaces it in that language
  local raw = require(H.dataPrefix .. 'starts')
  for _, id in ipairs({ 'bm_ceremony2', 'bm_bearhunt2', 'bm_frostgiant2' }) do
    H.ok(raw[id].hint:find('werechange2script', 1, true), id .. ': generated hint names the script')
    local want = fixes[id].hintText[H.locale]
    H.ok(want, id .. ': fix has a hint for ' .. H.locale)
    H.eq(data:starts()[id].hint, want, id .. ': hint replaced in ' .. H.locale)
  end
  H.eq(st({}).tr_mhattack, 'locked', 'Mournhold attack locked before the Mazed Band')
  H.eq(
    st({ tr_mazedband = { stage = 100, started = true, finished = true } }).tr_mhattack,
    'available',
    'Mournhold attack available after the Mazed Band'
  )
end

-- werewolf dreams come in order: Ceremony (only while BM_Ceremony1 is untouched), bear hunt, frost giant
do
  local function st(stages)
    local S = State.new({ data = data })
    local quests = {}
    for id, stage in pairs(stages) do
      quests[id] = { stage = stage, started = true, finished = stage >= 100 }
    end
    S:resync(quests)
    S:setGlobals({ pcwerewolf = 1 })
    local out = {}
    for _, g in ipairs(S:unstartedGroups()) do
      out[g.id] = g.status
    end
    return out
  end
  local s0 = st({ bm_skaalattack = 30 })
  H.eq(s0.bm_ceremony2, 'available', 'werewolf: Ceremony dream available')
  H.eq(s0.bm_bearhunt2, 'locked', 'bear hunt dream waits for the Ceremony')
  H.eq(s0.bm_frostgiant2, 'locked', 'frost giant dream waits for the bear hunt')
  -- WereChangeScript plays the quest dreams only once BM_SkaalAttack >= 30
  H.eq(st({ bm_skaalattack = 20 }).bm_ceremony2, 'locked', 'Ceremony dream locked before BM_SkaalAttack 30')
  H.eq(
    st({ bm_ceremony2 = 100, bm_skaalattack = 20 }).bm_bearhunt2,
    'locked',
    'bear hunt dream: Skaal attack gate'
  )
  H.eq(
    st({ bm_bearhunt2 = 100, bm_skaalattack = 20 }).bm_frostgiant2,
    'locked',
    'frost giant dream: Skaal gate'
  )
  H.eq(
    st({ bm_ceremony1 = 10, bm_skaalattack = 30 }).bm_ceremony2,
    nil,
    'Ceremony dream gone once the Skaal Ceremony began'
  )
  H.eq(
    st({ bm_ceremony2 = 100, bm_skaalattack = 30 }).bm_bearhunt2,
    'available',
    'bear hunt dream after the Ceremony dream'
  )
  H.eq(
    st({ bm_ceremony1 = 100, bm_skaalattack = 30 }).bm_bearhunt2,
    'available',
    'bear hunt dream after the Skaal Ceremony'
  )
  H.eq(
    st({ bm_bearhunt2 = 100, bm_skaalattack = 30 }).bm_frostgiant2,
    'available',
    'frost giant dream after the bear hunt dream'
  )
  H.eq(
    st({ bm_bearhunt1 = 100, bm_skaalattack = 30 }).bm_frostgiant2,
    'available',
    'frost giant dream after the Skaal bear hunt'
  )
  -- the werewolf fixes carry the script's whole condition: generated gates (TR data adds some) must not stack on it
  for _, id in ipairs({ 'bm_ceremony2', 'bm_bearhunt2', 'bm_frostgiant2' }) do
    H.ok(fixes[id] and fixes[id].resetGates, id .. ' drops generated gates')
  end
end

-- rival Great Houses: a member of one never sees the others' quests; nothing hidden before factions are read
do
  local function st(factions)
    local S = State.new({ data = data })
    S:resync({})
    if factions then
      S:setFactions(factions)
    end
    local out = {}
    for _, g in ipairs(S:unstartedGroups()) do
      out[g.id] = g.status
    end
    return out
  end
  local none = st(nil)
  H.ok(
    none.hr_mudcrabnest ~= nil and none.hh_eggmine ~= nil and none.ht_muck ~= nil,
    'factions unknown: all houses listed'
  )
  local red = st({ 'Redoran', 'Fighters Guild' })
  H.ok(red.hr_mudcrabnest ~= nil, 'Redoran member: Redoran quest listed')
  H.eq(red.hh_eggmine, nil, 'Redoran member: Hlaalu quest hidden')
  H.eq(red.ht_muck, nil, 'Redoran member: Telvanni quest hidden')
  local both = st({ 'Hlaalu', 'Redoran' })
  H.ok(
    both.hh_eggmine ~= nil and both.hr_mudcrabnest ~= nil,
    'Hlaalu and Redoran (glitch): both houses listed'
  )
  H.eq(both.ht_muck, nil, 'Hlaalu and Redoran (glitch): Telvanni hidden')
  local guild = st({ 'Mages Guild' })
  H.ok(guild.hh_eggmine ~= nil and guild.ht_muck ~= nil, 'no house yet: every house quest listed')
  local S = State.new({ data = data })
  H.eq(S:setFactions({ 'Hlaalu' }), true, 'first read: change')
  H.eq(S:setFactions({ 'hlaalu' }), false, 'same set: no change')
end

-- faction quests: locked for a non-member (named after the faction), available for a member, untouched while unknown
do
  local function st(factions)
    local S = State.new({ data = data })
    S.factionName = function(id)
      return id == 'fighters guild' and 'Gilda dei Guerrieri' or nil
    end
    S:resync({})
    if factions then
      S:setFactions(factions)
    end
    local m = {}
    for _, g in ipairs(S:unstartedGroups()) do
      m[g.id] = g
    end
    return m
  end
  local g = st(nil)['fg_bigbosses']
  H.eq(g and g.status, 'available', 'factions unknown: guild quest as before')
  g = st({ 'Mages Guild' })['fg_bigbosses']
  H.eq(g and g.status, 'locked', 'not in the Fighters Guild: guild quest locked')
  H.eq(g and g.locked[1] and g.locked[1].name, 'Gilda dei Guerrieri', 'locked reason names the faction')
  g = st({ 'Fighters Guild' })['fg_bigbosses']
  H.eq(g and g.status, 'available', 'Fighters Guild member: guild quest available')
  -- quests with a start that needs no faction: Berwen (Tel Mora) and Tholer Saryoni offer them to anyone
  for _, id in ipairs({ 'fg_corprusstalker', 'tt_dagonfel', 'mt_db_contact' }) do
    local o = st({ 'Mages Guild' })[id]
    H.eq(o and o.status, 'available', id .. ': a non-member can start it')
    H.eq(#data:starts()[id].gates, 0, id .. ': no gate left from the other start line')
  end
  local h = st({ 'Mages Guild' }).hr_mudcrabnest
  H.eq(h and h.status, 'locked', 'no house yet: house quest locked until joining')
end

-- expelled: getFactions still lists the faction, the starting dialogue refuses the player; unknown -> no effect
do
  local function st(expelled)
    local S = State.new({ data = data })
    S.factionName = function(id)
      return id == 'fighters guild' and 'Gilda dei Guerrieri' or nil
    end
    S.expelledName = function(_, name)
      return name .. ' (espulso)'
    end
    S:resync({})
    S:setFactions({ 'Fighters Guild' }, { ['Fighters Guild'] = 8 }, expelled)
    for _, g in ipairs(S:unstartedGroups()) do
      if g.id == 'fg_bigbosses' then
        return g, S
      end
    end
  end
  local g = st(nil)
  H.eq(g and g.status, 'available', 'expulsions unknown: member as before')
  g = st({})
  H.eq(g and g.status, 'available', 'not expelled: guild quest available')
  g = st({ 'fighters guild' })
  H.eq(g and g.status, 'locked', 'expelled from the Fighters Guild: guild quest locked')
  H.eq(g and g.locked[1] and g.locked[1].name, 'Gilda dei Guerrieri (espulso)', 'reason names the faction')
  local S = State.new({ data = data })
  H.eq(S:setFactions({ 'Fighters Guild' }, {}, {}), true, 'first read: change')
  H.eq(S:setFactions({ 'Fighters Guild' }, {}, {}), false, 'same: no change')
  H.eq(S:setFactions({ 'Fighters Guild' }, {}, { 'Fighters Guild' }), true, 'expulsion is a change')
  H.eq(S:setFactions({ 'Fighters Guild' }, {}, { 'fighters guild' }), false, 'same expulsion: no change')
  H.eq(S:setFactions({ 'Fighters Guild' }, {}, {}), true, 'readmitted is a change')
end

-- minimum rank: a member below it sees the quest locked (named after the rank); unknown rank changes nothing
do
  local function st(factions, ranks)
    local S = State.new({ data = data })
    S.factionName = function(id)
      return id == 'mages guild' and 'Gilda dei Maghi' or nil
    end
    S.factionRankName = function(id, r)
      return id == 'mages guild' and r == 2 and 'Gilda dei Maghi: Evocatore' or nil
    end
    S:resync({})
    if factions then
      S:setFactions(factions, ranks)
    end
    local m = {}
    for _, g in ipairs(S:unstartedGroups()) do
      m[g.id] = g
    end
    return m.mg_joinus
  end
  local unread = st({ 'Mages Guild' })
  H.eq(unread and unread.status, 'available', 'rank unknown: guild quest as before')
  local g = st({ 'Mages Guild' }, { ['Mages Guild'] = 1 })
  H.eq(g and g.status, 'locked', 'Mages Guild rank 1 (from 0): rank-2 quest locked')
  H.eq(g and g.locked[1] and g.locked[1].name, 'Gilda dei Maghi: Evocatore', 'locked reason names the rank')
  g = st({ 'Mages Guild' }, { ['Mages Guild'] = 2 })
  H.eq(g and g.status, 'available', 'Mages Guild rank 2: quest available')
  g = st({ 'Mages Guild' }, { ['Mages Guild'] = 5 })
  H.eq(g and g.status, 'available', 'higher rank: quest available')
  g = st({ 'Fighters Guild' }, { ['Fighters Guild'] = 9 })
  H.eq(g and g.locked[1] and g.locked[1].name, 'Gilda dei Maghi', 'not a member: still the faction lock')
  local S = State.new({ data = data })
  H.eq(S:setFactions({ 'Mages Guild' }, { ['Mages Guild'] = 1 }), true, 'ranks: first read')
  H.eq(S:setFactions({ 'mages guild' }, { ['mages guild'] = 1 }), false, 'ranks: same rank, no change')
  H.eq(S:setFactions({ 'Mages Guild' }, { ['Mages Guild'] = 2 }), true, 'ranks: promotion is a change')
  local fx = require('scripts.wayfinder.data.start_fixes')
  local ranked = 0
  for _, e in pairs(fx) do
    if type(e) == 'table' and e.requireRank then
      ranked = ranked + 1
      H.ok(e.requireFaction ~= nil, 'a rank always comes with its faction')
    end
  end
  H.eq(ranked, 34, 'thirty-four quests with a minimum rank')
end

-- rank taught through the topic: Faral Retheran names Dagoth Tanis only to a House Brother, after the Duel of Honor
do
  local function st(stages, rank)
    local S = State.new({ data = data })
    S.factionName = function(id)
      return id == 'redoran' and 'Grande Casata Redoran' or nil
    end
    local quests = {}
    for id, stage in pairs(stages) do
      quests[id] = { stage = stage, started = true, finished = stage >= 100 }
    end
    S:resync(quests)
    S:setFactions({ 'Redoran', 'Telvanni' }, { Redoran = rank, Telvanni = 5 })
    for _, g in ipairs(S:unstartedGroups()) do
      if g.id == 'hr_dagothtanis' then
        return g
      end
    end
  end
  local g = st({ hr_cowarddisgrace = 100 }, 6)
  H.eq(g and g.status, 'available', 'Dagoth Tanis: House Brother after the duel')
  g = st({ hr_cowarddisgrace = 100 }, 0)
  H.eq(g and g.status, 'locked', 'Dagoth Tanis: Hireling is too low')
  g = st({}, 6)
  H.eq(g and g.status, 'locked', 'Dagoth Tanis: not before the Duel of Honor')
end

-- no two fix entries share a table (the faction/rank loops write into them): co_6 needs the company, co_9 and
-- co_12 (same helper table) do not
do
  local seen = {}
  for gid, fx in pairs(fixes) do
    H.ok(not seen[fx], gid .. ': own fix table')
    seen[fx] = true
  end
  H.eq(fixes.co_6.requireFaction, 'east empire company', 'co_6 requires the company')
  H.eq(fixes.co_9.requireFaction, nil, 'co_9 requires no faction')
  H.eq(fixes.co_12.requireFaction, nil, 'co_12 requires no faction')
  H.eq(data:starts().co_9.requireFaction, nil, 'co_9 start entry: no faction lock')
end

-- ranks read from the starting INFOs (PC rank counted from 0): Cleaver of St. Felms 5, Archmagister 6, Assernerairan 7
do
  local function st(qid, stages, faction, rank)
    local S = State.new({ data = data })
    local quests = {}
    for id, stage in pairs(stages) do
      quests[id] = { stage = stage, started = true, finished = stage >= 100 }
    end
    S:resync(quests)
    S:setFactions({ faction }, { [faction] = rank })
    for _, g in ipairs(S:unstartedGroups()) do
      if g.id == qid then
        return g.status
      end
    end
  end
  local function edge(qid, stages, faction, need)
    H.eq(data:starts()[qid].requireRank, need, qid .. ': rank ' .. need)
    H.eq(st(qid, stages, faction, need - 1), 'locked', qid .. ': one rank below is locked')
    H.eq(st(qid, stages, faction, need), 'available', qid .. ': at the rank it is offered')
  end
  edge('tt_felmscleaver', { tt_hairshirt = 100 }, 'Temple', 5)
  edge('ht_archmagister', { ht_baladasally = 100 }, 'Telvanni', 6)
  edge('mt_db_assernerairan', { mt_db_carecalmo = 100, mt_s_sublime = 100 }, 'Morag Tong', 7)
end

-- Falco's CO_13 greeting needs ColonyState == 21, the topic line >= 21: later states keep the quest listed
do
  local S = State.new({ data = data })
  S:resync({ co_choice = q(40) })
  S:setGlobals({ colonystate = 22 })
  local listed
  for _, g in ipairs(S:unstartedGroups()) do
    listed = listed or g.id == 'co_13'
  end
  H.ok(listed, 'co_13 stays listed at ColonyState 22')
end

-- prerequisites taught by the starting dialogue: locked before them, offered once every gate holds
do
  local allStarts = data:starts()
  local function offerOf(qid, done)
    local S = State.new({ data = data })
    local quests = {}
    if done then
      for _, g in ipairs(allStarts[qid].gates or {}) do
        quests[g.id] = { stage = g.value, started = true, finished = g.value >= 100 }
      end
    end
    S:resync(quests)
    for _, g in ipairs(S:unstartedGroups()) do
      if g.id == qid then
        return g.status
      end
    end
  end
  local prereq = {
    bm_airship_c = 'bm_airship_a',
    eb_clients = 'eb_pest',
    ht_minecure = 'ht_baladasally',
    tt_hairshirt = 'tt_supplymonk',
    mt_db_assernerairan = 'mt_db_carecalmo',
  }
  for qid, need in pairs(prereq) do
    if allStarts[qid] then
      local has = false
      for _, g in ipairs(allStarts[qid].gates or {}) do
        has = has or g.id == need
      end
      H.ok(has, qid .. ': gated on ' .. need)
      H.eq(offerOf(qid, false), 'locked', qid .. ': locked before its prerequisites')
      H.eq(offerOf(qid, true), 'available', qid .. ': offered once they are done')
    end
  end
end

H.done('test_start_fixes')
