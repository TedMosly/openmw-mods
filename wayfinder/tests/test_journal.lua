local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local Cats = require('scripts.wayfinder.logic.categories')
local Discover = require('scripts.wayfinder.logic.discover')
local data = H.data()
local tr = 'tr_m3_oe_breadcrumbtrailjournal'
local st = State.new({
  data = data,
  journalTitle = function(id)
    if id == tr then
      return 'A Breadcrumb Trail'
    end
    if id == 'internal_counter' then
      return '  '
    end
    error('unexpected lookup: ' .. id)
  end,
})
local live = { [tr] = { started = true, stage = 10 }, internal_counter = { started = true, stage = 1 } }
st:resync(live)
local g = st:group(tr)
H.eq(g.name, 'A Breadcrumb Trail', 'engine name')
H.eq(Cats.forGroup(g), 'journal', 'TR addon not classified as Tribunal')
H.eq(Cats.forGroup({ id = 'tr_dbattack' }), 'tribunal', 'Tribunal still has its own category')
H.eq(#st:activeGroups(), 1, 'suppress untitled bookkeeping records')
H.eq(st.selected, nil, 'no auto navigation for journal')
H.eq(st:cycle(1), nil, 'no route to cycle to')
H.eq(st:select(tr), false, 'reject explicit navigation')
H.eq(st:toggleTracked(tr), false, 'reject compass tracking')
live.ms_fargothring = { started = true, stage = 10 }
st:resync(live)
H.eq(st.selected, 'ms_fargothring', 'supported route remains available')
H.eq(st:cycle(-1).id, 'ms_fargothring', 'cycle skips journal')
st:setHidden(tr, true)
H.eq(#st:activeGroups(), 1, 'hide')
st:setHidden(tr, false)
H.eq(#st:activeGroups(), 2, 'unhide')
live[tr].finished = true
st:resync(live)
H.eq(st:finishedGroups()[1].name, g.name, 'completed quest retains live name')
local summary = Discover.new({ data = data, state = st }):summary()
H.eq(summary.total, 2, 'base total unchanged')
H.eq(summary.done, 0, 'mod completion excluded')
H.eq(summary.started, 1, 'only indexed quests counted')
H.done('test_journal')
