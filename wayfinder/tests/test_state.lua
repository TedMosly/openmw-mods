local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local data = H.data()

local auto = true
local st = State.new({
  data = data,
  autoSwitch = function()
    return auto
  end,
})

-- nothing started
st:resync({})
H.eq(#st:activeGroups(), 0, 'no active groups')
H.eq(st.selected, nil, 'nothing selected')

-- start Fargoth's ring
local q = { ms_fargothring = { stage = 10, started = true, finished = false } }
local changed, ids = st:resync(q)
H.eq(changed, true, 'changed')
H.eq(ids[1], 'ms_fargothring', 'changed id')
H.eq(#st:activeGroups(), 1, 'one active')
H.eq(st.selected, 'ms_fargothring', 'auto-selected')
H.eq(st:selectedGroup().name, "Fargoth's Ring", 'name from index')
changed = st:resync(q)
H.eq(changed, false, 'unchanged resync')

-- second group with two ids; hidden group; unknown id
q.a1_1_findspymaster = { stage = 5, started = true, finished = false }
q.hidden_thing = { stage = 1, started = true, finished = false }
q.some_mod_quest = { stage = 3, started = true, finished = false }
q.notstarted = { stage = 0, started = false, finished = false }
st:resync(q)
local act = st:activeGroups()
H.eq(#act, 3, 'three active (hidden excluded, unknown included)')
H.eq(st.selected, 'ms_fargothring', 'selection sticks')
local names = {}
for _, g in ipairs(act) do
  names[g.id] = g.name
end
H.eq(names.some_mod_quest, 'Some mod quest', 'unknown group humanized')
H.eq(names.hidden_thing, nil, 'hidden not listed')
H.eq(names.notstarted, nil, 'unstarted not listed')

-- most recently advanced id decides finishing: a1_1 finished (10) but a1_2 started later and unfinished -> active
q.a1_1_findspymaster = { stage = 10, started = true, finished = true }
st:resync(q)
H.eq(st:group('a1_1_findspymaster').finished, true, 'group finished when only id finished')
q.a1_2_antabolisinformant = { stage = 10, started = true, finished = false }
st:resync(q)
local g = st:group('a1_1_findspymaster')
H.eq(g.finished, false, 'group active again: later id unfinished')
H.eq(g.last, 'a1_2_antabolisinformant', 'last advanced id')
H.eq(g.started[1], 'a1_2_antabolisinformant', 'ids newest first')

-- selection switches on finish
st:select('a1_1_findspymaster')
H.eq(st.selected, 'a1_1_findspymaster', 'select')
q.a1_2_antabolisinformant = { stage = 20, started = true, finished = true }
st:resync(q)
H.eq(st:group('a1_1_findspymaster').finished, true, 'now finished')
H.ok(st.selected ~= 'a1_1_findspymaster', 'auto-switched away')
H.ok(st.selected ~= nil, 'something selected')
H.eq(#st:finishedGroups(), 1, 'one finished listed')

-- auto switch off
auto = false
st:select('ms_fargothring')
q.ms_fargothring = { stage = 100, started = true, finished = true }
st:resync(q)
H.eq(st.selected, nil, 'no auto switch -> none selected')
auto = true

-- cycling
q.ms_fargothring = { stage = 10, started = true, finished = false }
q.ms_fargothring.finished = false
st:resync(q)
local n = #st:activeGroups()
H.ok(n >= 2, 'at least two active')
st:select(st:activeGroups()[1].id)
local first = st.selected
local nxt = st:cycle(1)
H.ok(nxt.id ~= first, 'cycle forward moves')
local back = st:cycle(-1)
H.eq(back.id, first, 'cycle back returns')
local wrap = st:cycle(-1)
H.eq(wrap.id, st:activeGroups()[n].id, 'cycle wraps')

-- tracked + persistence
st:toggleTracked('some_mod_quest')
st:select('ms_fargothring')
H.eq(#st:trackedGroups(), 1, 'tracked group listed')
st:setHidden('some_mod_quest', true)
H.eq(st:group('some_mod_quest').hidden, true, 'user hidden')
H.eq(#st:hiddenGroups(), 1, 'hiddenGroups lists user-hidden')
H.eq(st:hiddenGroups()[1].id, 'some_mod_quest', 'hidden id')
st:setHidden('some_mod_quest', false)
H.eq(#st:hiddenGroups(), 0, 'unhidden')
st:setHidden('some_mod_quest', true)
local saved = st:save()
local st2 = State.new({ data = data })
st2:load(saved)
st2:resync(q)
H.eq(st2.selected, 'ms_fargothring', 'selected restored')
H.eq(st2:isTracked('some_mod_quest'), true, 'tracked restored')
H.eq(st2:group('some_mod_quest').hidden, true, 'hidden restored')

-- journal-order seeding: ids seeded oldest->newest
local st3 = State.new({ data = data })
st3:seed({ 'a1_1_findspymaster', 'ms_fargothring' })
st3:resync({
  ms_fargothring = { stage = 10, started = true },
  a1_1_findspymaster = { stage = 5, started = true },
})
H.eq(st3:activeGroups()[1].id, 'ms_fargothring', 'seeded recency')

-- works without any data module
local st4 = State.new({ data = require('scripts.wayfinder.logic.data').new({ prefix = 'nonexistent.' }) })
st4:resync({ foo_bar = { stage = 1, started = true } })
H.eq(#st4:activeGroups(), 1, 'no data: id groups')
H.done('test_state')
