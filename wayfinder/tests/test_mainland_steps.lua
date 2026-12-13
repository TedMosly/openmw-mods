-- Run in both locales. Test the same group ordering, inventory gates and graph as the player.
local H = dofile('tests/helper.lua')
local Data = require('scripts.wayfinder.logic.data')
local Resolver = require('scripts.wayfinder.logic.resolver')
local Nav = require('scripts.wayfinder.logic.nav')
local State = require('scripts.wayfinder.logic.state')
local d = Data.new({ prefix = H.dataPrefix })
local res = Resolver.new(d)
local from = { space = '@ext', x = 58285, y = -152383, z = 824 }
local nav = Nav.new({ world = d:world() })
local heart = 'tr_m4_tj_heartthief'
local shop = 'tr_m7_wil_longroadtonarsis'
local hat = 'tr_m7_wil_scampandhat'
local burial = 'tr_m4_vm_headless'
local skull = 'tr_m4_vm_skull_rilasromavel'
local fancy = 'tr_m7_q_crattusfancyhat'
local belt = 'tr_m7_wil_beltlightening'
local reply = 'tr_m2_he_deepconvo'

local function step(id, stage, expected, bag, sides, delivered)
  local save = { [id] = { started = true, stage = stage } }
  for side, n in pairs(sides or {}) do
    save[side] = { started = true, stage = n }
  end
  local state = State.new({ data = d })
  state:resync(save)
  local g = state:group(d:groupOf(id))
  local objs, items = res:resolve(g, {
    space = from.space,
    from = from,
    stageOf = function(q)
      return state:stageOf(q)
    end,
    count = function(item)
      return (bag or {})[item] or 0
    end,
    delivered = function(actor, item)
      return delivered and actor == 'tr_m4_tj_seducer' and item == 't_ingcrea_humanheart'
    end,
  })
  local tag = id .. '/' .. stage
  for _, o in ipairs(objs) do
    H.ok(o.action ~= 'kill', tag .. ' no failure objective')
  end
  local o, r = nav:routeFor(from, objs, { allow_travel = true, allow_teleport = true })
  if expected then
    H.eq(r and r.target.id, expected, tag .. ' route')
    H.eq(o and o.hint, objs[1].hint, tag .. ' first step')
  else
    H.eq(r, nil, tag .. ' no false marker')
  end
  return objs, items, r
end

-- A lower-ranked failure and its explicit prerequisite must not become a fallback.
local mock = {
  quest = function()
    return {
      stages = {
        [1] = {
          objectives = {
            {
              action = 'talk',
              failure = true,
              targets = { 'giver' },
              requires = { { type = 'dead', id = 'friend' } },
            },
            { action = 'kill', prereq_of = 1, targets = { 'friend' } },
            { action = 'wait', hint = 'wait' },
          },
        },
      },
    }
  end,
}
function mock:locations()
  return {}
end
local safe = Resolver.new(mock):resolve({ mainland = true, started = { 'example' } }, {
  stageOf = function()
    return 1
  end,
})
H.eq(#safe, 1, 'suppress both failure and prerequisite')
H.eq(safe[1].action, 'wait', 'waiting is valid')

if d:groupOf(heart) then
  local bargain, delivery = 'tr_m1_fw_mg07a', 'tr_m1_fw_mg07'
  H.eq(
    step(delivery, 20, 'tr_m1_fw_mg07_altar')[1].action,
    'activate',
    'offer the gem before speaking to Tatho'
  )
  local normal = step(bargain, 10, 'tr_m1_absolon', nil, { [delivery] = 30 })
  H.eq(normal[1].stageUsed, 10, 'ordinary invitation')
  local function hostileReply(parent)
    return res:resolve({ mainland = true, started = { bargain } }, {
      absolonHostile = true,
      stageOf = function(q)
        return q == bargain and 10 or parent, true, false
      end,
    })
  end
  local hostile = hostileReply(30)
  H.eq(#hostile, 1, 'single delivery route after the hostile reply')
  H.eq(hostile[1].stage, 10, 'keep the actual optional journal index')
  H.eq(hostile[1].stageUsed, 5, 'use the lower journal entry for guidance')
  H.eq(hostile[1].targets[1].id, 'tr_m1_gindaman', 'report the original delivery')
  H.eq(hostileReply(100)[1].action, 'note', 'no second reward')
  step(bargain, 5, nil)
  local ring = 'tr_m7_wil_longwaydown'
  local empty, watch = step(ring, 120, nil)
  H.eq(empty[1].action, 'note', 'no hand-in without ring')
  H.eq(watch[1], 'tr_m7_ring_garil', 'track the inventory through hand-in')
  step(ring, 120, 'tr_m7_llethra barayn', { tr_m7_ring_garil = 1 })
  local keep = 'tr_m3_tt_ruinouskeep'
  step(keep, 30, 'tr_m3_relam_indoran')
  step(keep, 40, 'tr_m3_dilavesaindoran')
  step(keep, 50, 'tr_m3_relam_indoran')
  for _, locked in ipairs({ true, false }) do
    local gate = res:resolve({ mainland = true, started = { keep } }, {
      stageOf = function()
        return 50, true, false
      end,
      isLocked = function(id)
        return id == 'tr_m3_relam_door_jail_01' and locked
      end,
    })
    H.eq(#gate, 1, 'only one step for the current door state')
    H.eq(
      gate[1].targets[1].id,
      locked and 'tr_m3_relam_door_jail_01' or 'tr_m3_relam_indoran',
      'Relam greeting gate'
    )
  end
  local pair = { 'tr_m3_reynard valtienne', 'tr_m3_sabine valtienne' }
  for i, dead in ipairs(pair) do
    local rest = res:resolve({ mainland = true, started = { keep } }, {
      stageOf = function()
        return 60, true, false
      end,
      dead = function(id)
        return id == dead and 1 or 0
      end,
    })
    H.eq(#rest, 1, 'only the survivor remains')
    H.eq(rest[1].targets[1].id, pair[3 - i], 'either order of deaths')
    H.eq(rest[1].deadId, pair[3 - i], 'refresh on death')
    H.ok(rest[1].hint:find(H.locale == 'ru' and 'медальон' or 'locket'), 'explain the locket')
  end
  for id, n in pairs({ [keep] = 71, tr_m1_fw_va_bloodsample = 130, tr_m3_sleepers_llarar = 1 }) do
    local entries = step(id, n, nil)
    H.eq(#entries, 1, id .. ' only one explanation')
    H.eq(entries[1].action, 'note', id .. ' no invented next stage')
    H.ok(#entries[1].hint > 0, id .. ' nonempty hint')
  end
  local _objs, items, r = step(heart, 10, 'tur julan, llathsa house: private quarters')
  H.eq(items[1], 't_ingcrea_humanheart', 'observe the heart')
  H.eq(r.target.x, -514, 'correct instance among many hearts')
  step(heart, 10, 'tr_m4_tj_seducer', { t_ingcrea_humanheart = 1 })
  H.eq(step(heart, 10, 'tr_m4_tj_seducer', nil, nil, true)[1].idx, 2, 'skip acquisition after hand-in')
  local bribe = step('tr_m4_hh_and_reconciliation', 50, 'tr_m4_dreynos_helvi')
  H.ok(bribe[1].hint:find(H.locale == 'ru' and 'Убеждение' or 'Bribe'), 'successful persuasion')
  local pilgrim = d:quest('tr_m2_ic_pilgrim2').start.objectives
  H.eq(#pilgrim, 1, 'unrelated cells do not supply dialogue choices')
  H.eq(pilgrim[1].requires[2].id, 'tr_i2_key_i340_slaves', 'Berantus key')
  local gate = d:quest('tr_m3_mg_oe_q8').start.objectives[1].requires[1]
  H.eq(gate.id, 'tr_m3_mg_oe_q7', 'direct prerequisite')
  H.eq(gate.op, '==', 'strict branch takes priority over inferred chain')
  H.eq(gate.value, 100, 'no inferred 120 threshold')
  local firewatch = d:quest('tr_m1_fg_past').start.objectives[1].requires
  H.eq(#firewatch, 2, 'no unrelated inferred prerequisite')
  H.eq(firewatch[2].op, '!=', 'excluded outcome preserved')
  local gold = 'tr_m1_fw_ic5_sword'
  local moved = res:resolve({ mainland = true, started = { gold } }, {
    stageOf = function()
      return 50, true, false
    end,
  })
  local located = false
  for _, o in ipairs(moved) do
    if o.targets[1] and o.targets[1].id == 'tr_m2_hanmar brave-pot' and o.action == 'bring' then
      H.eq(o.targets[1].space, '@ext', 'PositionCell region is exterior')
      H.eq(o.targets[1].x, 162918, 'Hanmar moved away from the tavern')
      located = true
    end
  end
  H.ok(located, 'moved Hanmar objective')
  local ghosts = d:quest('tr_m3_fg_oe_ghosts')
  for _, st in pairs(ghosts.stages) do
    for _, o in ipairs(st.objectives) do
      H.ok(o.src ~= 'script:tr_m3_oe_fg_q_aureliascr', 'no obsolete Aurelia script objectives')
    end
  end
  local dig = 'tr_m3_kz_ias'
  step(dig, 10, 'tr_m3_d_silmanor')
  local found = { tr_m3_kz_iasa = 10 }
  step(dig, 10, 'tr_m3_d_nun-shei', nil, found)
  found.tr_m3_kz_iasb = 20
  step(dig, 10, 'tr_m3_d_ulvo avethyn', nil, found)
  found.tr_m3_kz_iasc = 10
  step(dig, 10, 'tr_m3_pecunia nummatus', nil, found)
  found.tr_m3_kz_iasd = 10
  step(dig, 10, 'tr_m3_renie cierraise', nil, found)
  step(dig, 50, 'tr_m3_pecunia nummatus')
  step(dig, 50, 'tr_m3_renie cierraise', nil, found)
  step(shop, 10, 'narsis, artalamel: bookseller')
  step(shop, 90, 'tr_m7_artalamel', { bk_arcturianheresy = 4 })
  step('tr_m0_odronomoran', 10, 'tr_m3_galsa sandil', { ['velothian shield'] = 1 })
  step(belt, 10, 'tr_m7_jherima-do')
  H.eq(step(belt, 20, 'tr_m7_orefia', { tr_m7_beltgreatlightening = 1 })[1].idx, 1, 'return the belt')
  H.eq(step(belt, 20, 'tr_m7_orefia')[1].idx, 2, 'cash alternative')
  step(reply, 10, 'tr_m3_darran flavius', { tr_m2_q_deepconvo01 = 1 })
  H.eq(step(reply, 20, nil)[1].action, 'wait', 'timed reply')
  step(reply, 30, 'tr_m3_darran flavius')
  step(reply, 40, 'tr_m2_cyria flavius', { tr_m2_q_deepconvo02 = 1 })
  for _, i in ipairs({ 10, 20, 25, 30 }) do
    step(hat, i, i == 20 and 'tr_m7_crattus varrum' or 'tr_m7_rallabala_scamp')
    step(hat, i, 'tr_m7_crattus varrum', { [fancy] = 1 })
  end
  step(burial, 10, skull)
  step(burial, 10, nil, { [skull] = 1 })
  step(burial, 20, skull)
  step(burial, 20, 'tr_m2_alcus pirilo', { [skull] = 1 }, { tr_m4_vm_headlessnavil = 15 })
  step(burial, 20, 'tr_m2_navil romavel', { [skull] = 1 }, { tr_m4_vm_headlessnavil2 = 20 })
  step(burial, 50, 'romavel ancestral tomb', nil, { tr_m4_vm_headlessnavil = 20 })
  step(burial, 90, 'tr_m4_vm_rilasroma_crea', nil, { tr_m4_vm_headlessnavil = 100 })
  local rite = 'tr_m3_wil_zanammu'
  step(rite, 20, 'tr_m3_nahariba mammat')
  local blocked = step(rite, 30, nil)
  H.eq(blocked[1].action, 'note', 'missing Nirmimmi')
  for _, n in ipairs({ 70, 75 }) do
    local _, _, route = step('tr_m7_ns_mg_arch03', n, 'tr_m7_ysadora bellette')
    H.eq(route.target.space, "narsis, guild of mages: arch-mage's chambers", 'returned to Narsis')
    H.eq(route.target.x, 4319, 'PositionCell X')
    H.eq(route.target.y, 4952, 'PositionCell Y')
    H.eq(route.target.z, 15558, 'PositionCell Z')
  end
  if H.locale == 'ru' then
    step('tr_m3_fg_oe_ghosts', 55, nil)
  end
end
H.done('test_mainland_steps')
