-- Run against both the base package and the optional locally generated mainland data.
local H = dofile('tests/helper.lua')
local C = require('scripts.wayfinder.logic.categories')
local State = require('scripts.wayfinder.logic.state')
local Data = require('scripts.wayfinder.logic.data')
local Nav = require('scripts.wayfinder.logic.nav')
local Resolver = require('scripts.wayfinder.logic.resolver')
local d = Data.new({ prefix = H.dataPrefix })
H.eq(C.forGroup({ id = 'tr_dbattack' }), 'tribunal', 'Tribunal')
H.eq(C.forGroup({ id = 'tr_example', mainland = true }), 'mainland', 'plugin origin outranks prefix')
H.eq(C.forGroup({ id = 'tr_unindexed', journalOnly = true }), 'journal', 'unknown quest')
local matches = require('scripts.wayfinder.logic.journalgate')
H.ok(matches('==', 100, 100) and not matches('==', 110, 100), 'exact prerequisite')
H.ok(matches('!=', 0, 10) and not matches('!=', 10, 10), 'excluded branch')
H.ok(matches('<', 5, 10) and not matches('<', 10, 10), 'upper bound')
local id = 'tr_m3_oe_breadcrumbtrailjournal'
local gid = d:groupOf(id)
if gid then
  local s = State.new({ data = d })
  s:resync({})
  local g = s:unstartedGroup(gid)
  H.eq(C.forGroup(g), 'mainland', 'unstarted group')
  H.eq(d:starts().headless.giver, 'tr_m4_vm_skull_rilasromavel', 'headless starts at the real activator')
  H.eq(d:starts().headless.space, 'romavel ancestral tomb', 'avoid the dummy room')
  H.eq(d:starts()[gid].cat, 'mainland', 'starter category')
  H.eq(d:starts()[gid].area, 'a:old ebonheart', 'starting town')
  H.eq(s:unstartedGroup('tr_m3_tt_dar_4').status, 'locked', 'prior temple quest needed')
  H.eq(s:unstartedGroup('tr_m1_ht_rathra_q3').status, 'locked', 'exact prerequisite not yet met')
  s:resync({ tr_m1_ht_rathra_q2 = { started = true, stage = 100, finished = true } })
  H.eq(s:unstartedGroup('tr_m1_ht_rathra_q3').status, 'available', 'exact prerequisite met')
  H.eq(d:groupOf('tr_m3_oe_breadcrumbtrail'), gid, 'same quest has multiple journal records')
  H.eq(d:groupOf('ms_nuccius'), 'ms_nuccius', 'original id preserved')
  H.ok(d:groupOf('tr_m4_t_nuccius') ~= 'ms_nuccius', 'same name in a different plugin')
  H.ok(not d:groupInfo('hh_wincamonna').mainland, 'modified base quest keeps its category')
  H.ok(d:name('tr_m3_q_urien_key'), 'locked door key has a readable name')
  if H.locale == 'ru' then
    H.ok(d:places().regions['r:old ebonheart region'].name:find('Эбенгарда'), 'translated region')
  end
  s:resync({
    [id] = { started = true, stage = 10 },
    tr_m3_oe_breadcrumbtrail = { started = true, stage = 30 },
  })
  local from = { space = '@ext', x = 58285, y = -152383, z = 824 }
  H.eq(C.forGroup(s:group(gid)), 'mainland', 'active group')
  H.ok(not s:unstartedGroup(gid), 'not counted twice')
  local obj = Resolver.new(d):resolve(s:group(gid), {
    space = from.space,
    from = from,
    stageOf = function(i)
      return s:stageOf(i)
    end,
    count = function()
      return 0
    end,
  })
  local nav = Nav.new({ world = d:world() })
  H.ok(nav.real, 'real graph')
  local chosen, route = nav:routeFor(from, obj)
  H.eq(chosen.targets[1].id, 'tr_m3_valia vautere', 'correct NPC')
  H.eq(route.steps[1].kind, 'door', 'street to inn')
  H.eq(route.steps[1].to_space, 'old ebonheart, the moth and tiger', 'correct inn')
  local _, far = nav:routeFor(
    { space = '@ext', x = 41406, y = -407071, z = 440 },
    obj,
    { allow_travel = true, allow_teleport = true }
  )
  H.eq(far.steps[1].kind, 'travel', 'transport from Narsis')
  H.eq(far.target.id, route.target.id, 'same destination')
end
H.done('test_mainland')
