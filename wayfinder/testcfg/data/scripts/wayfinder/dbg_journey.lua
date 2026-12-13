-- Integration test in a fresh profile. Drive the actual journal, inventory,
-- language setting and world transitions. No writes to the user's saves.
local L = require('scripts.wayfinder.dbg_lib')
local I = require('scripts.wayfinder.logic.i18n')
local steps = {}
local function at(t, name, fn)
  steps[#steps + 1] = { at = t, name = name, run = fn }
end
local check = L.check
local ring, report = 'ms_fargothring', 'a1_1_findspymaster'
local lang, alternate, area, topic
local function setting(c, code)
  c.storage.playerSection('SettingsWayfinderDisplay'):set('language', code)
end
local function target(c, id, phase)
  local context = id .. ' from ' .. c.currentSpace() .. (phase or '')
  local p = c.nav.primary
  check(c, p and p.route.target.id == id, 'navigation target ' .. context)
  check(c, p and p.wp and p.wp.space == c.currentSpace(), 'waypoint in current cell for ' .. context)
end
local function enter(c, id)
  local loc = c.state.data:locations(id)[1]
  L.teleport(c, loc[1], loc[2] + 80, loc[3], loc[4])
end
local function inside(c, id)
  local space = c.state.data:locations(id)[1][1]
  local actual = c.currentSpace()
  c.log('Cell ' .. c.self.cell.name .. ' / ' .. actual)
  check(c, actual == space and c.world.spaces[actual], 'interior mapped for ' .. id)
  check(c, c.live.space == space, 'live scan refreshed for ' .. id)
end

at(2, 'starting town', function(c)
  lang = I.lang
  alternate = ({ de = 'fr', fr = 'de', en = 'ru', ru = 'en' })[lang]
  area = c.currentAreaKey()
  local available = {}
  for _, g in ipairs(c.discover:hereUnstarted(area, true)) do
    available[g.id] = true
  end
  check(c, area and available[ring], 'Fargoth available in starting town')
  check(c, not c.state:select('a1_2_antabolisinformant'), 'locked quest cannot be selected')
  check(c, c.state:select(ring), 'unstarted quest selected')
end)
at(3.5, 'begin quest', function(c)
  target(c, 'fargoth', ' before accepting')
  L.start(c, ring, 10)
  L.start(c, report, 5)
end)
at(5, 'journal update', function(c)
  check(c, c.state:stageOf(ring) == 10, 'journal update reached the tracker')
  check(c, c.state:select(ring), 'started quest selected')
  topic = c.state.data:quest(ring).stages[10].objectives[1].topic
end)
at(6.5, 'inventory requirement', function(c)
  target(c, 'ring_keley')
  check(c, c.nav.primary and c.nav.primary.objective.derived, 'missing item takes priority')
  c.core.sendGlobalEvent('WfTestRing', {})
end)
at(9, 'hand-in', function(c)
  check(c, c.types.Actor.inventory(c.self):countOf('ring_keley') == 1, 'ring added to inventory')
  target(c, 'fargoth', ' at hand-in')
  local p = c.nav.primary
  check(
    c,
    p and p.objective.action == 'bring' and p.objective.hint:find(topic, 1, true),
    'translated hand-in topic'
  )
  c.QuestLog.open()
  c.QuestLog.setSearch('___missing___')
  check(c, c.QuestLog.test.snapshot().selected == nil, 'empty search clears selection')
  local query = ({ fr = 'caius cosades', de = 'CAIUS COSADES' })[lang] or c.state.data:groupInfo(report).name
  c.QuestLog.setSearch(query)
  check(c, c.QuestLog.test.snapshot().selected == report, 'search selects Caius')
  c.QuestLog.setGeometry({ x = 10, y = 10, w = 660, h = 580 })
  check(c, c.QuestLog.test.snapshot().stacked, 'narrow journal stacks panes')
  c.QuestLog.close()
  setting(c, alternate)
end)
at(10.5, 'language override', function(c)
  check(c, I.lang == alternate, 'UI follows explicit preference')
  check(c, c.state.data:quest(ring).stages[10].objectives[1].topic == topic, 'data language unchanged')
  setting(c, 'auto')
  L.start(c, ring, 100)
end)
at(12.5, 'completion', function(c)
  check(c, I.lang == lang, 'automatic language restored')
  check(c, c.state:group(ring).finished, 'finished ring quest recognized')
  check(c, c.state.selected == report, 'automatically follows remaining quest')
  target(c, 'caius cosades')
  enter(c, 'caius cosades')
end)
at(16, 'Balmora', function(c)
  inside(c, 'caius cosades')
  check(c, c.currentAreaKey() == 'a:balmora', 'Balmora discovered from inside a house')
  target(c, 'caius cosades')
  check(c, c.nav.primary and c.nav.primary.wp.final, 'final approach inside house')
  L.start(c, 'bm_morale', 10)
end)
at(17.5, 'select Bloodmoon', function(c)
  check(c, c.state:select('bm_morale'), 'Bloodmoon selected')
end)
at(20, 'Solstheim route', function(c)
  target(c, 'falx carius')
  check(
    c,
    L.firstStep(c, function(s)
      return c.world.node_service[s.node] == 'boat'
    end),
    'route includes boat'
  )
  enter(c, 'falx carius')
end)
at(24, 'Fort Frostmoth', function(c)
  inside(c, 'falx carius')
  target(c, 'falx carius')
  check(c, c.nav.primary and c.nav.primary.wp.final, 'final approach inside fort')
  L.start(c, 'tr_mhattack', 10)
end)
at(25.5, 'select Tribunal', function(c)
  check(c, c.state:select('tr_mhattack'), 'Tribunal selected')
end)
at(28, 'Mournhold route', function(c)
  target(c, 'guard_helseth_attack')
  check(
    c,
    L.firstStep(c, function(s)
      return s.kind == 'teleport'
    end),
    'route includes teleport'
  )
  enter(c, 'guard_helseth_attack')
end)
at(32, 'Mournhold', function(c)
  inside(c, 'guard_helseth_attack')
  check(c, next(c.state.data.errors) == nil, 'no missing data modules')
  c.log('scenario JOURNEY complete')
  c.core.quit()
end)
return { steps = steps }
