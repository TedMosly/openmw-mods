-- Generated data, not a mocked quest index. Run in EN and RU for each load order.
local H = dofile('tests/helper.lua')
local data = require('scripts.wayfinder.logic.data').new({ prefix = H.dataPrefix })
local state = require('scripts.wayfinder.logic.state').new({ data = data })
local res = require('scripts.wayfinder.logic.resolver').new(data)
local i18n = require('scripts.wayfinder.logic.i18n')
i18n.configure(H.locale)
local function steps(id, stages, stats, dead)
  local save = {}
  for q, n in pairs(stages) do
    save[q] = { stage = n, started = true }
  end
  state:resync(save)
  return res:resolve(state:group(data:groupOf(id)), {
    stageOf = function(q)
      return state:stageOf(q)
    end,
    dead = function(npc)
      return dead and dead[npc] or 0
    end,
    factions = stats,
  })
end
local function target(o)
  o = o and (o[1] or o)
  return o and o.targets[1] and o.targets[1].id
end
local function targets(list)
  local lookup = {}
  for _, o in ipairs(list) do
    local id = target(o)
    if o.action == 'talk' then
      H.ok(id, 'placed actor ' .. o.hint)
    end
    if id then
      H.eq(lookup[id], nil, 'no duplicate ' .. id)
      lookup[id] = true
    end
    H.ok(not o.hint:find('{') and not o.hint:find('^tr_'), 'localized hint')
  end
  return lookup
end
local horse = 'tr_m3_oe_wherehorsegone'
if data:groupOf(horse) then
  H.eq(data:starts()[horse], nil, 'no starter without Hormidac')
  for id, n in pairs({
    [horse] = 50,
    tr_m3_at_literacy = 110,
    tr_m3_dar_reprus = 150,
    tr_m1_fw_atighterfit = 25,
    tr_m3_do_delivery = 60,
    tr_m7_ai_sweetwaterdreugh = 105,
  }) do
    local list = steps(id, { [id] = n })
    H.eq(#list, 1, id)
    H.eq(list[1].action, 'note', id)
    H.eq(target(list[1]), nil, id)
    H.ok(#list[1].hint > 15, id)
  end
end
local b8 = 'b8_meetvivec'
local s = {
  [b8] = 1,
  b5_redoranhort = 50,
  b6_hlaaluhort = 50,
  b7_telvannihort = 50,
  b1_unifyurshilaku = 50,
  b2_ahemmusasafe = 50,
}
local ish, ob = 'tr_m4_ish_nerevarine', 'tr_m4_ob_ancestral_guidance'
local a = 'tr_b7_aryonhort'
H.eq(target(steps(b8, s, false)), 'kaushad', 'vanilla opt-out')
if data:groupOf(a) then
  local m = 'tr_m4_mibdinahaz'
  local musa = 'tr_m4_musa ashadallit'
  local danso = 'danso indules'
  local list = targets(steps(b8, s))
  H.ok(list[m] and list[musa] and list.kaushad and list.manirai, 'four remaining options')
  s[ish], s[ob] = 100, 100
  H.eq(target(steps(b8, s)), danso, 'two mainland + two island')
  for _, n in ipairs({ 150, 155, 200 }) do
    s[ish] = n
    local left = targets(steps(b8, s))
    H.ok(left.kaushad and not left[m] and not left[danso], 'failed Ishanuran ' .. n)
  end
  s[ob] = 200
  H.eq(targets(steps(b8, s))[musa], nil, 'failed Obainat')
  H.eq(target(steps(b8, s, { tribes = 4 })), danso, 'global threshold')
  s.b5_redoranhort = nil
  H.eq(target(steps(b8, s, { tribes = 4 })), 'athyn sarethi', 'still needs Redoran')
  s.b5_redoranhort, s.b3_zainabbride, s.b4_killwarlovers = 50, 50, 55
  s[ish], s[ob] = nil, nil
  H.eq(target(steps(b8, s, { tribes = 3 })), m, 'global overrides journal estimate')
  s.b8_all_nerevarine = 50
  H.eq(target(steps(b8, s, { tribes = 3 })), danso, 'already recognized')
  s[b8] = 5
  H.ok(not targets(steps(b8, s))[m], 'later vanilla stage')
  local v = { [a] = 10 }
  H.eq(data:groupOf(a), data:groupOf('b7_telvannihort'), 'one council group')
  local votes = steps(a, v, { votes = 11 })
  H.eq(#votes, 11, 'Baladas not on council')
  H.eq(target(votes[1]), 'aryon', 'advice does not count')
  local all = targets(votes)
  H.ok(all.tr_m1_t_malvas_relvani and all.tr_m2_master_vaerin and all.tr_m1_t_eldale, 'mainland councillors')
  v.b7_aryonhort, v.ht_baladasally, v.tr_b7_vaerinhort, v.tr_b7_rathrahort = 50, 100, 31, 31
  local pending = steps(a, v, { votes = 11 }, { tr_m1_t_rilvin_dral = 1 })
  local rest = targets(pending)
  H.ok(rest['baladas demnevanni'] and not rest.aryon and not rest.tr_m1_t_malvas_relvani, 'conditional slots')
  H.eq(pending[#pending].action, 'note', 'refusal')
  H.eq(pending[#pending - 1].action, 'note', 'second refusal')
  H.eq(target(steps(a, v, { votes = 12 })), 'aryon', 'completion')
  H.eq(target(steps(a, v, { votes = 12 }, { aryon = 1 })), 'tr_m1_t_mithras', 'alternate speaker')
  v.b7_telvannihort = 50
  H.eq(#steps(a, v, { votes = 12 }), 0, 'no duplicate final marker')
end
H.done('test_factions')
