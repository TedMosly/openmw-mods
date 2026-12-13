-- Verify actual generated data in the active locale. The optional ESP does
-- not change the destinations of these mainland quests.
local H = dofile('tests/helper.lua')
local data = require('scripts.wayfinder.logic.data').new({ prefix = H.dataPrefix })
local resolver = require('scripts.wayfinder.logic.resolver').new(data)
local state = require('scripts.wayfinder.logic.state').new({ data = data })
require('scripts.wayfinder.logic.i18n').configure(H.locale)
local shrine = 'tr_m1_sanguine_shrine'
local party = 'tr_m1_da_sanguine'
local guide = 'tr_m7_ho_guide'
local fire = 'tr_m1_fw_outoforder'
local tour = 'tr_m7_beldros rethelius'
local function check(id, n, expected, ctx, other)
  local journal = { [id] = { started = true, stage = n } }
  for q, s in pairs(other or {}) do
    journal[q] = { started = true, stage = s }
  end
  state:resync(journal)
  ctx = ctx or {}
  ctx.stageOf = function(q)
    return state:stageOf(q)
  end
  local list = resolver:resolve(state:group(data:groupOf(id)), ctx)
  local t = list[1] and list[1].targets[1]
  H.eq(t and t.id, expected, id .. ' ' .. n)
  H.ok(list[1] and #list[1].hint > 5, id .. ' hint')
  return t, list
end
if data:groupOf(party) then
  -- Aftermath, inventory and dialogue handoffs (TR 26.11.19).
  check('tr_m1_fw_ic2_taxes', 90, 'tr_m1_tarom')
  check('tr_m1_go_4', 105, 'tr_m1_himnatis')
  check('tr_m1_gs_mq_2', 70, 'tr_m1_melie')
  check('tr_m1_ht_dr2', 45, 'tr_m1_t_malvas_relvani')
  check('tr_m1_ht_va1', 31, 'tr_m1_t_norahin_darys')
  check('tr_m1_il_fauna2', 40, 'tr_m1_vycius_pitio')
  check('tr_m1_pt_slavetrade', 30, 'tr_m1_ptdresnobleslaver')
  check('tr_m2_fg_amiro3', 240, 'tr_m2_laalalvo_irano')
  check('tr_m2_fg_hartise_rethyn', 70, 'tr_m2_hartise')
  check('tr_m2_nm_vorith', 10, 'tr_m3_emeni udani')
  check('tr_m3_oe_ohwhatcustoms', 10, 'tr_m3_porcilla dythos')
  check('tr_m3_ord_watch3', 90, 'tr_m3_tovas lythandas')
  check('tr_m3_ord_watch3', 30, 'tr_m3_telyn_verelnim')
  check('tr_m3_tg_fentus4', 55, 'tr_m3_capn fentus')
  check('tr_m4_arv_stolencargo', 70, 'tr_m4_armas tyravel')
  check('tr_m4_hh_and_caravanransom', 120, 'tr_m4_dreynos_helvi')
  check('tr_m4_hh_and_caravanransom', 130, 'tr_m4_dreynos_helvi')
  check('tr_m4_hh_ulvo1', 90, 'tr_m4_ulvo hlaari')
  check('tr_m4_mg_ando_2', 90, 'tr_m4_ethalvora')
  check('tr_m4_mg_ando_7', 120, 'tr_m4_ethalvora')
  check('tr_m7_ai_ornadabtd', 75, 'tr_m7_draren oril')
  check('tr_m7_il_hl_q4', 110, 'tr_m7_antonius rato')
  check('tr_m7_ns_ic6', 90, 'tr_m7_plutus ceno')
  check('tr_m7_ns_tt_orvayn3', 80, 'tr_m7_milara orvayn')
  check('tr_m7_oth_hh_5', 95, 'tr_m7_artisa rethan')
  check('tr_m1_go_6', 30, '@ext')
  check('tr_m1_go_6', 20, '@ext')
  check('tr_m2_ht_vaerin_q5', 10, 'tr_m3_q_teleportstaff')
  check('tr_m2_ht_vaerin_q5', 10, 'tr_m2_master_vaerin', {
    count = function(id)
      return id == 'tr_m3_q_teleportstaff' and 1 or 0
    end,
  })
  check('tr_m2_wil_therift', 110, 'ald volos')
  check('tr_m3_at_deed', 145, nil)
  check('tr_m3_tt_bloodstone', 70, 'tr_m3_q_bloodstone_actv')
  check('tr_m3_tt_bloodstone', 70, 'tr_furn_shrine_bloodstone', {
    count = function(id)
      return id == 'tr_m3_q_bloodstone' and 1 or 0
    end,
  })
  check('tr_m4_tg_sheiadv', 125, nil)
  check('tr_m7_ns_piousandpersecuted', 100, 'tr_m7_paryl utheron')
  check('tr_m2_fg_irano1', 80, 'tr_m2_laalalvo_irano', nil, { tr_m2_fg_amiro3 = 100 })
  check('tr_m2_fg_irano1', 85, 'tr_m2_laalalvo_irano', nil, { tr_m2_fg_amiro3 = 100 })
  check('tr_m3_ord_doc1', 30, 'tr_m3_irilyn aran')
  check('tr_m3_ord_watch2', 10, 'tr_m3_tynachos')
  check('tr_m4_and_incthreat', 60, 'tr_m4_nolus_atrius')
  check('tr_m4_bd_lost_in_transit_a', 30, 'tr_m4_fendel_moryn')
  check('tr_m4_wil_immetarca', 20, 'tr_m3_garrick usald')
  check('tr_m7_ai_tt_q6', 50, 'tr_m7_hleras selaro')
  check('tr_necmq_destroyer', 50, nil)
  check('tr_necmq_destroyer', 85, nil)
  check('tr_necmq_destroyer', 70, 'theras ancestral tomb')
  check('tr_necmq_destroyer', 75, 'theras ancestral tomb')
  check('tr_necmq_destroyer', 90, 'tr_necmq_therastomburn')
  check('tr_necmq_destroyer', 95, 'tr_necmq_therastomburn')
  check('tr_necmq_madman', 40, 'tr_necmq_sovor sadus')
  for _, n in ipairs({ 38, 39 }) do
    local face = 'tr_m3_tt_fs_facest_7'
    local _, absent = check('tr_m3_tt_facestealer', n, nil)
    H.eq(absent[1].liveIds[1], face, 'request a nearby scan for the last form')
    local actor, present = check('tr_m3_tt_facestealer', n, face, {
      live = function(id)
        if id == face then
          return { { space = '@ext', x = 123, y = 456, z = 0 } }
        end
      end,
    })
    H.ok(actor and actor.live, 'spawned Face Stealer')
    local signature = require('scripts.wayfinder.logic.resolver').signature
    H.ok(signature(absent) ~= signature(present), 'spawn invalidates the empty route')
    local first = signature(present)
    actor.x = 456
    H.eq(signature(present), first, 'movement preserves the route cache')
  end
  -- End of dialogue handoffs.
  do
    local _, objectives = check('tr_m3_at_mg01', 10, 'tr_m3_tynachos')
    H.eq(objectives[1].action, 'talk', 'tr_m3_at_mg01 action')
  end
  do
    local _, objectives = check('tr_m7_hh_alvynu_2', 40, 'tr_m7_hh_alvynu2_desk')
    H.eq(objectives[1].action, 'activate', 'tr_m7_hh_alvynu_2 action')
  end
  check('tr_m7_hh_raran2', 30, 'tr_m7_kausha risannu')
  check('tr_m7_hh_raran2', 50, 'tr_m7_adovan sathus')
  check('tr_m7_hh_raran2', 70, 'tr_m7_telaen')
  check('tr_m7_hh_raran2', 90, 'tr_m7_drabashti')
  check('tr_m7_fg_hl_q2', 50, 'tr_m7_corter')
  check('tr_m7_fg_hl_q6', 50, 'tr_m7_corter')
  check('tr_m7_hh_firstfamily_1', 40, 'tr_m7_tereldyn hlaalu')
  check('tr_m7_hr_wm_ep', 5, 'tr_m7_delis_llethri')
  check('tr_m7_ns_mg_des', 20, "tr_m7_dro'jaaban")
  check('tr_m7_oth_hh_2', 20, 'tr_m7_idros rothrano')
  check('tr_m7_ho_tt_07', 120, 'tr_m7_nivis serethran')
  check('tr_m7_ho_tt_07', 131, 'tr_m7_nivis serethran')
  check('tr_m7_ho_tt_07', 132, 'tr_m7_nivis serethran')
  check('tr_m3_sa_thevoice', 115, 'tr_m3_veradul_delvas')
  check('tr_m4_il_giveledger', 5, 'tr_m3_mette black-briar')
  check('tr_m1_sp_sickstrider', 60, 'tr_m1_neroy_assahin')
  do
    local _, objectives = check('tr_m3_mg_oe_q3b', 20, 'old ebonheart, the moth and tiger')
    H.eq(objectives[1].action, 'goto', 'tr_m3_mg_oe_q3b action')
  end
  do
    local _, objectives = check('tr_m3_oth_tt_3', 10, 'tr_m4_tt_shrineolmsreflct')
    H.eq(objectives[1].action, 'activate', 'tr_m3_oth_tt_3 action')
  end
  check('tr_m3_oth_tt_3', 10, 'tr_m3_maryl sevenas', nil, { tr_m4_tt_shrineolmsrest = 10 })
  local chest = 'tr_m2_q_6_felchest'
  check('tr_m2_ba_smiler', 10, chest)
  check('tr_m2_ba_smiler', 20, 'tr_m2_telis zamra', {
    count = function(i)
      return i == 'tr_m2_q_6_goodshovel' and 1 or 0
    end,
  })
  check('tr_m1_ht_el2', 10, 'tr_m1_bal-gernak')
  check('tr_m2_ito_literary_critic', 10, nil)
  check('tr_m4_and_alchemists_3', 70, 'tr_m4_ando_nevusabarrel')
  local noble = 'tr_m2_fg_irano2'
  for _, row in ipairs({ { 20, 'tr_m2_q_29_2_assassin2', -126 }, { 25, 'tr_m2_q_29_2_assassin3', 167 } }) do
    local t, list = check(noble, row[1], row[2])
    H.eq(t and t.z, row[3], 'manor floor')
    H.eq(#list, 1, 'stay in the manor')
  end
  check(noble, 95, 'tr_m2_laalalvo_irano')
  check(noble, 105, nil)
  check(noble, 110, 'tr_m2_laalalvo_irano')
  local path = 'tr_m4_om_remnantspath3'
  check(path, 10, 'tr_m4_om_ancientbowl')
  check(path, 20, 'tr_m4_q_indoril_rathes')
  for _, n in ipairs({ 30, 31 }) do
    check(path, n, 'tr_m4_llayno_erendi')
  end
  local crystal = 'tr_m4_aa_sehutumastercrystal'
  local errand = 'tr_m4_wil_belbetu1'
  check(errand, 10, 'tr_m4_vildaryn terano')
  for _, n in ipairs({ 20, 30, 55, 60 }) do
    check(errand, n, crystal)
  end
  local moved = check(errand, 50, 'tr_m4_vildaryn terano')
  H.eq(moved and moved.space, 'sehutu, sanctum of souls', 'Terano moved to the sanctum')
  local rod = check('tr_m4_wil_belbetu2', 50, 'tr_m4_aa_sehuturod01')
  H.eq(rod and rod.space, 'sehutu, tabernacle', 'repair the connector, not the mummy')
  check('tr_m4_wil_belbetu2', 70, crystal)
  local _, sisters = check('tr_m4_wil_belbetu3', 10, 'tr_m4_agarinnu')
  H.eq(#sisters[1].targets, 3, 'all three sisters in Volenfaryon')
  local _, returnTrip = check('tr_m4_wil_belbetu3', 30, crystal)
  local nav = require('scripts.wayfinder.logic.nav').new({ world = data:world() })
  local _, route = nav:routeFor(
    { space = 'sehutu', x = 4394, y = 3706, z = 14651 },
    returnTrip,
    { allow_travel = false, allow_teleport = false }
  )
  local win = false
  for _, s in ipairs(route and route.steps or {}) do
    if s.ref == 'tr_m4-313_door_conceal_win' and s.to_space == 'sehutu, sanctum of souls' then
      win = true
    end
    H.ok(s.ref ~= 'tr_m4-313_door_conceal_lose', 'avoid scripted reset')
  end
  H.ok(win, 'use the scripted door into the sanctum')
  local arch = 'tr_m7_ns_mg_arch03'
  local boss = 'tr_m7_ns_mg_lichboss'
  check(arch, 10, nil, { space = 'alta vathor, shrine' })
  for _, where in ipairs({ 'outer caverns', 'inner caverns' }) do
    local _, objs = check(arch, 10, boss, { space = 'the space gone missing, ' .. where })
    H.eq(objs[1].stage, 10, 'unchanged journal in caverns')
  end
  check(arch, 20, boss)
  check(arch, 50, nil)
  H.eq(data:starts()[party].giver, shrine, 'Sanguine discovery')
  H.eq(data:starts().tr_m7_shisha_sense.giver, 'tr_m7_broldor', 'Broldor')
  H.eq(data:starts().tr_m7_hr_aldiuval_q5.giver, 'tr_m7_felmaru llendu', 'Felmaru')
  check(party, 20, "m'aiq")
  check(party, 30, 'tr_m3_varilus amphanox')
  local _, low = check(party, 40, 'potion_ancient_brandy', {
    count = function()
      return 3
    end,
  })
  H.eq(low[1].progress.need, 4, 'installed script requires four')
  check(party, 40, 'tr_m3_varilus amphanox', {
    count = function()
      return 4
    end,
  })
  check(party, 60, shrine)
  for _, row in ipairs({
    { 10, tour, 'hlan oek, temple', 3465, 4620, 15823 },
    { 20, tour, '@ext', 15998, -238359, 968 },
    { 30, tour, '@ext', 44310, -259550, 600 },
    { 40, 'tr_m7_lysenia rethelius', '@ext', 44172, -259441, 580 },
  }) do
    local t = check(guide, row[1], row[2])
    for i, v in ipairs({ 'space', 'x', 'y', 'z' }) do
      H.eq(t[v], row[i + 2], v .. ' stage ' .. row[1])
    end
  end
  local function observed(space, x, y)
    return {
      live = function()
        return { { space = space, x = x, y = y, z = 0 } }
      end,
    }
  end
  H.eq(check(guide, 20, tour, observed('hlan oek, temple', 3462, 4619)).space, '@ext', 'leave the temple')
  H.eq(check(guide, 30, tour, observed('@ext', 15998, -238359)).x, 44310, 'leave the mural')
  H.eq(check(guide, 30, tour, observed('@ext', 44307, -259550)).x, 44307, 'local movement in ruins')
  local sen = 'tr_m1_senillos_tulnus'
  for _, n in ipairs({ 15, 20, 40, 75 }) do
    H.eq(check(fire, n, sen, { atBeacon = true }).x, 141405, 'beacon')
    H.eq(check(fire, n, sen, { atBeacon = false }).space, 'firewatch, ember keep: great hall', 'hall')
    H.eq(check(fire, n, sen, { atBeacon = true }).space, '@ext', 'cached move survives')
  end
  check('tr_m4_wil_emmurbalpitu', 50, 'tr_m4_llorissa faali')
  H.eq(check('tr_m4_wil_emmurbalpitu', 55, 'tr_m4_llorissa faali').x, 4592, 'shrine')
  check('tr_m4_wil_emmurbalpitu', 80, nil)
  check('tr_m7_hr_aldiuval_q5', 70, nil)
  check('tr_m7_fg_narsismaster_rescue', 11, 'tr_m7_auctinius votepor')
  check('tr_m1_fg_codaliastalkeralt', 50, 'tr_m1_permil_danconis')
  check('tr_m3_oe_courtwizard_s', 40, 'tr_m3_caros cocceius', nil, { tr_m3_oe_courtwizard = 70 })
  check('tr_m3_tt_rip_2', 170, 'tr_m3_garvs ovav')
  check('tr_m4_fg_ushukur4b', 75, 'tr_m4_gelvu andas')
  check('tr_m4_tg_threeeyes2d', 75, 'tr_m4_vals_varano')
else
  H.eq(data:groupOf(guide), nil, 'base stays independent')
end
H.done('test_mainland_review')
