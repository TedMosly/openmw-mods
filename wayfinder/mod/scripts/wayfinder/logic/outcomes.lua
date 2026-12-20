-- Journal and dialogue checks by quest AND actor. A report that someone
-- died is not an instruction to cause it. Keep the report if already true.
-- Never apply this by actor alone (different quests can have opposite goals).
local protect = {
  -- INFO 8316152461540717795 is a rebuke. Ordinary dialogue (31552175137823012)
  -- does not require the death of any Ordinator.
  b8_meetvivec = { ['ordinator_high fane'] = true },
  bm_cursedcaptain_a = { ['geilir the mumbling'] = true },
  bm_meadhall = { ['svenja_outside'] = true },
  bm_missionary = { ['mirisa'] = true },
  bm_morale = { ['antonius nuncius'] = true },
  bm_trial = { ['rigmor halfhand'] = true },
  co_1 = { ['gidar verothan'] = true, ['gamin girith'] = true, ['sabinus oranius'] = true },
  co_12 = { ['falco galenus'] = true },
  co_8 = { ['graring'] = true },
  fg_dissaplamine = { ['teres arothan'] = true },
  fg_elithpalsupply = { ['dangor'] = true },
  fg_nchurdamz = { ['larienna macrina'] = true },
  fg_rathunt = { ['drarayne thelas'] = true },
  fg_suranbandits = { ['avon oran'] = true },
  fg_telasero = { ['sondaale of shimmerene'] = true },
  fg_vas = { ['ulyne henim'] = true },
  hh_disguisedarmor = { ['neminda'] = true },
  hh_guardmerchant = { ['ralen tilvur'] = true },
  hh_indesp1 = { ['aurane frernis'] = true },
  hh_indesp2 = { ['rolasa oren'] = true },
  hh_indesp3 = { ['bivale teneran'] = true },
  hh_theexterminator = { ['yngling half-troll'] = true },
  hr_finddalobar = { ['mathis dalobar'] = true },
  hr_guardguarherds = { ['drulene falen'] = true },
  hr_mudcrabnest = { ['drulene falen'] = true },
  il_damsel = { ['dandsa'] = true },
  il_gnisisblight = { ['kwama queen_gnisis'] = true },
  il_maidentoken = { ['varona nelas'] = true },
  il_protectentius = { ['saprius entius'] = true },
  il_rescuehermit = { ['jocien ancois'] = true },
  il_rescueknight = { ['joncis dalomax'] = true },
  il_rescuepilgrim = { ['madura seran'] = true },
  il_rescueragash = { ['ragash gra-shuzgub'] = true },
  il_smuggler = { ['drinar varyon'] = true, ['vorar helas'] = true },
  mg_apprentice = { ['listien bierles'] = true },
  mg_escortscholar2 = { ['itermerel'] = true },
  ms_barbarianbook = { ['thrud'] = true, ['dilborn'] = true },
  ms_barbarianbookc = { ['thrud'] = true, ['dilborn'] = true },
  ms_crimsonplague = { ['geon auline'] = true, ['athelyn malas'] = true },
  ms_performers = { ['gureryne selvilo'] = true },
  mv_missingcompanion = { ['drerel indaren'] = true },
  mv_monsterdisease = { ['din'] = true },
  mv_poorpilgrim = { ['fonus rathryon'] = true },
  mv_richpilgrim = { ['viatrix petilia'] = true },
  mv_richtrader = { ['teris raledran'] = true, ['guar_rollie_unique'] = true },
  mv_strayedpilgrim = { ['edras oril'] = true, ['thoronor'] = true },
  mv_traderabandoned = { ['pemenie'] = true },
  mv_tradermissed = { ['paur maston'] = true },
  tg_balmoradefenses = { ['hecerinde'] = true },
  tg_bitterbribe = { ['eydis fire-eye'] = true },
  tg_brotherbragor = { ['shadbak gra-burbug'] = true },
  tg_cookbookalchemy = { ['tusamircil'] = true },
  tg_enemyparley = { ['persius mercius'] = true },
  tg_hostage = { ['hrundi'] = true },
  tg_sadrithmoradefenses = { ['arielle phiencel'] = true },
  tg_ss_generosity1 = { ['braynas hlervu'] = true },
  tg_ss_greedyslaver = { ['ilmeni dren'] = true },
  tr_shrinedead = { ['urvel dulni'] = true },
  tt_compassion = { ['bulfim_gra_shugarz'] = true },
  tt_curingtouch = { ['lette'] = true },
  tt_ministryheathen = { ['assantushansar'] = true },
  tt_supplymonk = { ['sendus sathis'] = true },
}

local function checkDeaths(id, n, o, t)
  local protected = protect[id]
  if protected then
    if o.action == 'kill' and protected[t] then
      o.inactive = true
    end
    for _, r in ipairs(o.requires or {}) do
      if r.type == 'dead' and protected[r.id] then
        -- Some stages already prove the death, even for a newly installed tracker.
        if
          (id == 'tr_shrinedead' and n == 70)
          or (id == 'bm_missionary' and n == 120)
          or (id == 'fg_nchurdamz' and n == 60)
        then
          r.confirmed = true
        else
          o.reportDeath = r.id
        end
      end
    end
  end
end

local function fixDialogue(id, n, o, t)
  if id == 'hh_wincamonna' and n == 5 and o.src == 'info:834312189174612450' then
    -- DE and FR omit the Saryoni gate on Vedam's post-death reply.
    -- Keep its death prerequisite behind the same gate as the regular reply.
    for _, req in ipairs(o.requires) do
      if req.type == 'journal' and req.id == 'hh_winsaryoni' then
        return
      end
    end
    table.insert(o.requires, { type = 'journal', id = 'hh_winsaryoni', op = '>=', value = 100 })
  elseif id == 'hr_cowarddisgrace' and n == 50 and o.space == 'vivec, arena' then
    o.space = 'vivec, arena pit'
  elseif id == 'mv_missingcompanion' and n == 25 and t == 'drerel indaren' then
    o.inactive, o.action, o.hintKey = nil, 'talk', 'wf_drerel'
    o.stepKey, o.next = 'drerel_help', 35
  elseif id == 'co_9a' and o.src == 'script:colonywolfkill' then
    -- A later interception, not a way of starting the escort.
    o.inactive = n == 10 or n == 30
  elseif id == 'co_9a' and n == 60 and o.prereq_of and t == 'hroldar the strange_b' then
    o.inactive = true
  elseif id == 'co_9a' and n == 60 and o.next == 90 then
    o.reportDeath = 'hroldar the strange_b'
  end
end

local function fixDeliveries(id, n, o, t)
  if id == 'ms_scrollsales' and o.src == 'info:26583237742411730446' then
    -- The choice is offered by INFO 7723313581324221287 only at index >= 60.
    o.inactive = n == 'start' or n < 60
    o.hintKey = 'wf_elbert'
  elseif id == 'ms_scrollsales' and o.src == 'script:ahniadead' and n == 30 then
    o.action, o.hintKey = 'talk', 'wf_ahnia_talk'
  elseif id == 'tg_dartsjudgement' and t == 'aengoth' then
    if o.action == 'bring' and o.next == 100 then
      for _, r in ipairs(o.requires or {}) do
        if r.id == 'dart_uniq_judgement' then
          r.count = 1
        end
      end
      o.hintKey = 'wf_darts_sell'
    elseif o.next == 105 then
      o.hintKey = 'wf_darts_keep'
    end
  elseif id == 'ic18_silver_staff' and o.src == 'info:28857183391689929682' then
    o.hintKey = 'wf_kaye_staff'
  elseif id == 'co_3a' and o.src == 'info:13777963420716707' then
    o.hintKey = 'wf_picks'
  end
end

local function fixCombat(id, n, o, t)
  if id == 'hh_berosupport' and o.src == 'script:gardingscript' then
    if o.next == 70 then
      o.action, o.hintKey = 'talk', 'wf_garding'
    else
      o.inactive = true
    end
  elseif id == 'hr_billcollect' and o.src == 'script:girasscript' and o.next == 90 then
    -- The duel is only accepted at 70, already covered by the authored objective.
    o.inactive = n ~= 70
    o.action, o.hintKey = 'goto', 'wf_giras'
  elseif id == 'hr_billcollect' and n == 70 and t == 'giras indaram' then
    o.action, o.hintKey = 'goto', 'wf_giras'
  elseif id == 'co_7' and o.src == 'script:colonyseler' and o.next == 70 then
    o.inactive = n == 60
    o.hintKey = 'wf_seler_alt'
  elseif id == 'co_7' and o.src == 'script:colonyseler' and o.next == 50 then
    o.action, o.hintKey = 'goto', 'wf_seler'
  elseif id == 'co_9a' and o.src == 'script:colonyhroldar_b' and o.next == 30 then
    o.inactive = n ~= 20
    o.action, o.hintKey = 'goto', 'wf_hroldar'
  end
end

local function fixScriptedSteps(id, n, o)
  if id == 'mv_fakeslave' and o.src == 'script:tulscript' and o.next == 90 then
    o.inactive = true
  elseif id == 'ms_thief' and o.src == 'script:sadritadera' then
    o.action, o.hintKey, o.corpseTarget = 'activate', 'wf_tadera', true
  elseif id == 'ms_scrollsales' and o.src == 'script:ahnianote' then
    o.inactive = n ~= 40
    o.action, o.targets, o.hintKey = 'activate', { 'bk_ahnia' }, 'wf_ahnia'
  end
  -- Dilborn's script requires all three captors dead, BOTH friends alive.
  -- Keep the ransom option and the original indices of all later steps.
  if
    id == 'ms_barbarianbook'
    and o.src == 'script:dilbornscript'
    and o.next == 160
    and (n == 20 or n == 30 or n == 40)
  then
    o.inactive, o.action, o.hintKey = nil, 'goto', 'wf_dilborn'
    o.targets = { 'drathas nerus', 'melur savil', 'alam merys' }
    o.any, o.livingOnly = true, true
  end
end

return function(id, n, stage)
  if not stage then
    return
  end
  for _, o in ipairs(stage.objectives) do
    local target = o.targets and o.targets[1]
    checkDeaths(id, n, o, target)
    fixDialogue(id, n, o, target)
    fixDeliveries(id, n, o, target)
    fixCombat(id, n, o, target)
    fixScriptedSteps(id, n, o)
  end
end
