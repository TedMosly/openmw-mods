local H = dofile('tests/helper.lua')
local State = require('scripts.wayfinder.logic.state')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Places = require('scripts.wayfinder.logic.places')
local Discover = require('scripts.wayfinder.logic.discover')
local I18n = require('scripts.wayfinder.logic.i18n')
local Data = require('scripts.wayfinder.logic.data')

local data = H.data()
local pl = Places.new(data)
H.ok(pl:enabled(), 'places enabled')

-- area lookup
H.eq(pl:areaOf('@ext', -11330, -70474), 'a:seyda neen', 'exterior cell -> area')
H.eq(pl:areaOf('@ext', -1, -1), nil, 'unknown cell -> nil')
H.eq(pl:areaOf('@ext', 0, 0), 'a:balmora', 'cell 0,0')
H.eq(pl:areaOf('@ext', 8191, 8191), 'a:balmora', 'cell edge stays in cell 0,0')
H.eq(pl:areaOf('@ext', 8192, 8192), nil, 'next cell')
H.eq(pl:areaOf('@ext', -1, 8192 * 1 + 5), nil, 'cell -1,1 unknown')
H.eq(pl:areaOf("seyda neen, fargoth's hut", 1, 2), 'a:seyda neen', 'interior -> space_area')
H.eq(pl:areaOf('nowhere', 1, 2), nil, 'unknown interior')
H.eq(pl:areaName('a:balmora'), 'Balmora', 'area name')
H.eq(pl:regionName('r:west gash region'), 'West Gash', 'region name')
H.eq(pl:regionOf('a:mournhold'), nil, 'region-less area')
H.eq(pl:bucketOf('a:mournhold'), Places.OTHER, 'other bucket')
H.eq(pl:bucketOf(nil), Places.UNKNOWN, 'unknown bucket')

-- grouping order: regions by name, settlements by name, wilderness last, other bucket last
local gs = pl:groups()
H.eq(#gs, 3, 'two regions + other')
H.eq(gs[1].key, 'r:ascadian isles region', 'region order 1')
H.eq(gs[2].key, 'r:west gash region', 'region order 2')
H.eq(gs[3].key, Places.OTHER, 'other last')
H.eq(gs[2].areas[1].name, 'Aaa Town', 'settlement sorted by name')
H.eq(gs[2].areas[2].name, 'Balmora', 'settlement 2')
H.eq(gs[2].areas[3].wild, true, 'wilderness after settlements')

-- missing modules degrade silently
local empty = Data.new({ prefix = 'nonexistent.' })
local pe = Places.new(empty)
H.eq(pe:enabled(), false, 'no places module -> disabled')
H.eq(pe:areaOf('@ext', 0, 0), nil, 'disabled lookup nil')
H.eq(#pe:groups(), 0, 'disabled groups empty')
local se = State.new({ data = empty })
se:resync({})
H.eq(#se:unstartedGroups(), 0, 'no starts -> no unstarted')
H.eq(Discover.new({ data = empty, state = se }):enabled(), false, 'discover disabled')

-- unstarted classification
local st = State.new({ data = data })
st:resync({})
local un = st:unstartedGroups()
H.eq(#un, 2, 'two unstarted groups')
local f, c = st:unstartedGroup('ms_fargothring'), st:unstartedGroup('a1_1_findspymaster')
H.eq(f.status, 'available', 'fargoth available')
H.eq(c.status, 'locked', 'caius locked by fargoth')
H.eq(c.locked[1].name, "Fargoth's Ring", 'locked names the gate quest')
H.eq(f.unstarted, true, 'flag')
H.eq(st:group('ms_fargothring').unstarted, true, 'group() returns pseudo')
H.eq(#st:activeGroups(), 0, 'unstarted are not active')
H.eq(st:isActive(f), false, 'pseudo not active')
H.eq(c.started[2], 'a1_2_antabolisinformant', 'pseudo started = all ids')

-- selection: not auto-picked, but selectable when available
H.eq(st.selected, nil, 'nothing auto-selected')
H.eq(st:select('a1_1_findspymaster'), false, 'locked not selectable')
H.eq(st:select('ms_fargothring'), true, 'available selectable')
H.eq(st:selectedGroup().id, 'ms_fargothring', 'selectedGroup is pseudo')
H.eq(st:selectedGroup().unstarted, true, 'selectedGroup unstarted')
st:resync({})
H.eq(st.selected, 'ms_fargothring', 'selection survives resync')
H.eq(st:cycle(1), nil, 'cycle only cycles started quests')

-- pseudo-group resolve: start objectives
local res = Resolver.new(data)
local ctx = {
  space = '@ext',
  from = { space = '@ext', x = 0, y = 0, z = 0 },
  stageOf = function(id)
    return st:stageOf(id)
  end,
  count = function()
    return 0
  end,
}
local list = res:resolve(st:selectedGroup(), ctx)
H.eq(#list, 1, 'one start objective')
H.eq(list[1].action, 'talk', 'start action')
H.eq(list[1].targets[1].id, 'fargoth', 'start target is the giver')
H.eq(list[1].targets[1].space, '@ext', 'giver location')
H.eq(list[1].stageUsed, 'start', 'resolved from start')

-- when started: same gid becomes a normal group and stays selected
st:resync({ ms_fargothring = { stage = 10, started = true, finished = false } })
H.eq(st.selected, 'ms_fargothring', 'still selected after start')
local g = st:selectedGroup()
H.ok(g and not g.unstarted, 'now a normal group')
H.eq(st:unstartedGroup('ms_fargothring'), nil, 'no longer unstarted')
-- unselected unstarted pseudo is dropped when it vanishes from starts; auto-select picks a started quest
st:select('ms_fargothring')
H.eq(st:unstartedGroup('a1_1_findspymaster').status, 'locked', 'still locked at stage 10')
st:resync({ ms_fargothring = { stage = 100, started = true, finished = true } })
H.eq(st:unstartedGroup('a1_1_findspymaster').status, 'available', 'gate met -> available')
H.eq(st.selected, nil, 'finished selection with nothing active -> none')

-- selection of unstarted does not block auto-switch to started quests
local st2 = State.new({ data = data })
st2:resync({})
st2:select('ms_fargothring')
st2:resync({ a1_1_findspymaster = { stage = 5, started = true, finished = false } })
H.eq(st2.selected, 'ms_fargothring', 'explicit unstarted selection kept')
st2:select('a1_1_findspymaster')
H.eq(st2:cycle(1).id, 'a1_1_findspymaster', 'cycle among started')

-- persistence format unchanged
local sv = st2:save()
H.eq(type(sv.selected), 'string', 'save selected')
local st3 = State.new({ data = data })
st3:load(sv)
st3:resync({ a1_1_findspymaster = { stage = 5, started = true, finished = false } })
H.eq(st3.selected, 'a1_1_findspymaster', 'load selected')

-- summary
local d = Discover.new({ data = data, state = st })
local sm = d:summary()
H.eq(sm.total, 2, 'summary total')
H.eq(sm.done, 1, 'done')
H.eq(sm.notStarted, 1, 'not started')
H.eq(sm.started, 0, 'in progress')

-- places for groups, here filter
local s4 = State.new({ data = data })
s4:resync({})
local d4 = Discover.new({ data = data, state = s4 })
H.eq(d4:placeOf(s4:unstartedGroup('ms_fargothring')), 'a:seyda neen', 'unstarted -> start area')
H.eq(d4:isHere(s4:unstartedGroup('a1_1_findspymaster'), 'a:aaa town'), true, 'secondary start area counts')
H.eq(d4:isHere(s4:unstartedGroup('a1_1_findspymaster'), 'a:seyda neen'), false, 'not here')
H.eq(#d4:hereUnstarted('a:seyda neen', true), 1, 'one here')
H.eq(#d4:hereUnstarted('a:balmora', true), 0, 'locked not counted as available')
H.eq(#d4:hereUnstarted('a:balmora', false), 1, 'locked counted when asked')
H.eq(d4:placeOf(s4:unstartedGroup('a1_1_findspymaster'), 'a:aaa town'), 'a:aaa town', 'here wins in placeOf')
-- active quest: current objective target decides
s4:resync({ a1_1_findspymaster = { stage = 5, started = true, finished = false } })
local ag = s4:group('a1_1_findspymaster')
H.eq(d4:currentAreas(ag).primary, 'a:balmora', 'goto objective area')
H.eq(d4:isHere(ag, 'a:balmora'), true, 'active here')
H.eq(d4:isHere(ag, 'a:seyda neen'), false, 'active not here')
s4:resync({
  a1_1_findspymaster = { stage = 5, started = true, finished = false },
  ms_fargothring = { stage = 10, started = true, finished = false },
})
H.eq(d4:currentAreas(s4:group('ms_fargothring')).primary, 'a:seyda neen', 'talk target area')
-- finished quest: start area
s4:resync({ ms_fargothring = { stage = 100, started = true, finished = true } })
H.eq(d4:placeOf(s4:group('ms_fargothring')), 'a:seyda neen', 'finished -> start area')

-- by-place bucketing
local items = { s4:group('ms_fargothring'), s4:unstartedGroup('a1_1_findspymaster') }
local tree = d4:byPlace(items)
H.eq(#tree, 2, 'two regions')
H.eq(tree[1].name, 'Ascadian Isles', 'region 1')
H.eq(tree[1].areas[1].name, 'Seyda Neen', 'area')
H.eq(tree[1].total, 1, 'region total')
H.eq(tree[1].notDone, 0, 'finished does not count as not done')
H.eq(tree[2].areas[1].items[1].id, 'a1_1_findspymaster', 'quest under balmora')
H.eq(tree[2].notDone, 1, 'not done count')
local fake = { id = 'zz_unknown', name = 'Zed', finished = false }
tree = d4:byPlace({ fake, items[1] })
H.eq(tree[#tree].key, Places.UNKNOWN, 'unknown place bucket last')
tree = d4:byPlace({ fake, s4:group('ms_fargothring') }, 'a:seyda neen')
H.eq(tree[1].key, 'r:ascadian isles region', 'here wins (fake not here)')

-- header counts and the toast count agree
local s5 = State.new({ data = data })
s5:resync({ ms_fargothring = { stage = 10, started = true, finished = false } })
local d5 = Discover.new({ data = data, state = s5 })
local pool = { s5:group('ms_fargothring'), s5:unstartedGroup('a1_1_findspymaster') }
local t5 = d5:byPlace(pool)
H.eq(t5[1].areas[1].counts.active, 1, 'area active count')
H.eq(t5[2].areas[1].counts.locked, 1, 'locked counted separately')
H.eq(t5[2].areas[1].counts.avail, 0, 'locked is not available')
local counts = Discover.counts({ s5:group('ms_fargothring'), s5:unstartedGroup('a1_1_findspymaster') })
H.eq(counts.active, 1, 'counts active')
H.eq(counts.locked, 1, 'counts locked')
s5:resync({ ms_fargothring = { stage = 100, started = true, finished = true } })
local here = d5:hereUnstarted('a:balmora', true)
local t6 = d5:byPlace(s5:unstartedGroups(), 'a:balmora')
local availHdr = 0
for _, r in ipairs(t6) do
  for _, a in ipairs(r.areas) do
    if a.key == 'a:balmora' then
      availHdr = a.counts.avail
    end
  end
end
H.eq(availHdr, #here, 'header available count == toast count')
H.eq(availHdr, 1, 'one available in balmora once gate met')

-- plurals
I18n.configure('ru', 'ru')
H.eq(I18n.plural(1), '1', 'ru 1')
H.eq(I18n.plural(3), '2', 'ru 3')
H.eq(I18n.plural(5), '5', 'ru 5')
H.eq(I18n.plural(11), '5', 'ru 11')
H.eq(I18n.plural(21), '1', 'ru 21')
H.eq(I18n.plural(22), '2', 'ru 22')
H.eq(I18n.plural(112), '5', 'ru 112')
I18n.configure('en', 'en')
H.eq(I18n.plural(1), '1', 'en 1')
H.eq(I18n.plural(2), '5', 'en 2')
H.done('test_discover')
