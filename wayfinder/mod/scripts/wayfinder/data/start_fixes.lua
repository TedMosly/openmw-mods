-- Start-gate corrections applied at load time for every locale (merged into data/<locale>/starts.lua by Data:starts).
-- The generator keeps only journal conditions; these quests are gated on a global variable in their starting INFO.
--   gates      : added to the entry's gates (all must hold)
--   resetGates : true = drop the generated gates of the entry first (they came from one of several starting lines
--                and wrongly lock the others); the fix's own `gates` then apply alone
--   gatesAny   : like gates, but one of them is enough (locked while none holds)
--   excludedBy : the quest can no longer be started once one holds ({id, op, value}, or a quest id = "started")
--   requireFaction : the player must belong to it; not a member -> locked (named after the faction)
--   requireRank    : with requireFaction, the minimum rank the starting INFO asks for (counted from 0, as in
--                    the dialogue filter and GetPCRank); a member below it -> locked (named after the rank)
--   excludeIfFaction : factions; the quest is not offered while the player belongs to one of them,
--                      unless the player also belongs to `unlessFaction`
--   hintIf     : { [generated English hint] = better hint }, applied only while the entry still has that text
--   hintScript, hintText : in every locale, a generated hint that names this script id ("unknown trigger") is
--                replaced by hintText[locale] (hintText.en when the locale has none)
--   requireGlobals : mwscript globals the starting INFO requires ({global, op, value}); read in game through the
--                    GLOBAL script globals.lua. Not met -> the quest is not listed; value unknown -> no effect.
--
-- East Empire Company (Bloodmoon): the starting INFOs require the global ColonySide (1 = Falco Galenus, 2 = Carnius
-- Magius). "Making a Choice" sets it together with the journal: Journal CO_Choice 40 + ColonySide 1 (Falco),
-- Journal CO_Choice 50 + ColonySide 2 (Carnius). Read from the INFO conditions of Bloodmoon.esm.
local afterChoice = { { id = 'co_choice', op = '>=', value = 40 } }
local falco = { gates = afterChoice, excludedBy = { { id = 'co_choice', op = '==', value = 50 } } }
local carnius = {
  gates = { { id = 'co_choice', op = '>=', value = 50 } },
  excludedBy = { { id = 'co_choice', op = '==', value = 40 } },
}
local either = { gates = afterChoice }
local function g(name, op, value)
  return { requireGlobals = { { global = name, op = op, value = value } } }
end
local function with(t, name, op, value)
  local out = {}
  for k, v in pairs(t) do
    out[k] = v
  end
  out.requireGlobals = { { global = name, op = op, value = value } }
  return out
end
-- Bloodmoon werewolf quests: WereChangeScript (BMStartUpScript -> WereCheckScript -> WereChangeScript) runs only
-- while PCWerewolf == 1 and writes them from the dream played at each change into wolf form (a night's first
-- change or a sleeping one) once BM_SkaalAttack >= 30. The generated hint named another script (werechange2script).
-- These fixes state the script's whole condition, so the generated gates are dropped (the TR editions' data infers
-- bm_bearhunt2 from bm_ceremony2 alone and would lock the dream after the Skaal Ceremony).
local werewolfHint = {
  en = 'As a werewolf, sleep: Hircine calls you in a dream.',
  de = 'Schlafe als Werwolf: Hircine ruft dich im Traum.',
  fr = 'En loup-garou, dormez : Hircine vous appelle en rêve.',
  it = 'Da lupo mannaro, dormi: Hircine ti chiamerà in sogno.',
  ru = 'Станьте оборотнем и поспите: задание продолжится во сне.',
}
local SKAAL_ATTACK = { { id = 'bm_skaalattack', op = '>=', value = 30 } }
local function werewolf(extra)
  local fx = {
    requireGlobals = { { global = 'pcwerewolf', op = '==', value = 1 } },
    resetGates = true,
    hintScript = 'werechange2script',
    hintText = werewolfHint,
  }
  for k, v in pairs(extra or {}) do
    fx[k] = v
  end
  return fx
end
-- Great Houses: the INFOs that start these quests require the player to belong to that house (PC faction), and the
-- three houses exclude each other, so a member of a rival house can never start them (UESP: only one house, except
-- an exploitable glitch that allows Hlaalu plus Redoran or Telvanni; hence `unlessFaction`).
local houses = {
  hlaalu = {
    'hh_bankfraud',
    'hh_eggmine',
    'hh_indesp1',
    'hh_indesp2',
    'hh_odirniran',
    'hh_retaliation',
    'hh_stronghold',
    'hh_winsaryoni',
  },
  redoran = {
    'hr_archmaster',
    'hr_attackrethan',
    'hr_attackuvirith',
    'hr_calderacorrupt',
    'hr_clearsarethi',
    'hr_courier',
    'hr_finddalobar',
    'hr_findgiladren',
    'hr_foundershelm',
    'hr_guardsarethi',
    'hr_honorchallenge',
    'hr_koalcave',
    'hr_mudcrabnest',
    'hr_oldbluefin',
    'hr_shurinbaal',
    'hr_sixthhousebase',
    'hr_stronghold',
    'hr_taxcollector',
  },
  telvanni = {
    'ht_attackindarys',
    'ht_attackrethan',
    'ht_baladasally',
    'ht_blackjinx',
    'ht_dahrkmezalf',
    'ht_fleshamulet',
    'ht_muck',
    'ht_odirniran',
    'ht_recruiteddie',
    'ht_silverdawn',
    'ht_slaverebellion',
    'ht_sloadsoap',
    'ht_spybaladas',
    'ht_stronghold',
    'ht_theranaclothes',
  },
}
-- Quest starts whose starting INFOs all require the player to belong to a faction (PC faction), read from the
-- dialogue of Morrowind/Tribunal/Bloodmoon.esm. Not a member (factions known) -> listed as locked, with the faction.
local requireFaction = {
  ['east empire company'] = { 'co_1', 'co_2', 'co_6' },
  ['fighters guild'] = {
    'fg_beneranbounty',
    'fg_bigbosses',
    'fg_debtstoine',
    'fg_deseledebt',
    'fg_dissaplamine',
    'fg_duniraisupply',
    'fg_egg_poachers',
    'fg_elithpalsupply',
    'fg_engaerbounty',
    'fg_khajiitbounty',
    'fg_killbosses',
    'fg_killcronies',
    'fg_nchurdamz',
    'fg_orcbounty',
    'fg_silencetaxgirl',
    'fg_sottilde',
    'fg_suranbandits',
    'fg_vas',
  },
  ['hlaalu'] = {
    'hh_bankfraud',
    'hh_eggmine',
    'hh_indesp1',
    'hh_indesp2',
    'hh_odirniran',
    'hh_retaliation',
    'hh_stronghold',
    'hh_winsaryoni',
  },
  ['imperial cult'] = { 'ic28_urjorad' },
  ['imperial legion'] = {
    'il_courtesy',
    'il_damsel',
    'il_knightshield',
    'il_scrapmetal',
    'il_smuggler',
    'il_talostreason',
    'il_widowland',
  },
  ['mages guild'] = {
    'mg_bcshrooms',
    'mg_bethamez',
    'mg_flowers',
    'mg_guildmaster',
    'mg_joinus',
    'mg_killnecro1',
    'mg_killtelvanni',
    'mg_mzuleft',
    'mg_paydues',
    'mg_potion',
    'mg_returnbook',
    'mg_sabotage',
    'mg_soulgem2',
    'mg_staffmagnus',
    'mg_stolenreport',
    'mg_stopcompetition',
    'mg_vampvol2',
    'mg_warlocksring',
    'mg_wisewoman',
  },
  ['morag tong'] = {
    'mt_grandmaster',
    'mt_writbaladas',
    'mt_writbero',
    'mt_writtherana',
    'mt_writvarro',
  },
  ['redoran'] = {
    'hr_archmaster',
    'hr_attackrethan',
    'hr_attackuvirith',
    'hr_calderacorrupt',
    'hr_clearsarethi',
    'hr_courier',
    'hr_finddalobar',
    'hr_findgiladren',
    'hr_foundershelm',
    'hr_guardsarethi',
    'hr_honorchallenge',
    'hr_koalcave',
    'hr_mudcrabnest',
    'hr_oldbluefin',
    'hr_shurinbaal',
    'hr_sixthhousebase',
    'hr_stronghold',
    'hr_taxcollector',
  },
  ['telvanni'] = {
    'ht_attackindarys',
    'ht_attackrethan',
    'ht_baladasally',
    'ht_blackjinx',
    'ht_dahrkmezalf',
    'ht_fleshamulet',
    'ht_muck',
    'ht_odirniran',
    'ht_recruiteddie',
    'ht_silverdawn',
    'ht_slaverebellion',
    'ht_sloadsoap',
    'ht_spybaladas',
    'ht_stronghold',
    'ht_theranaclothes',
  },
  ['temple'] = { 'tt_assarnibibi', 'tt_felmscleaver', 'tt_mountkand', 'tt_staralor' },
  ['thieves guild'] = {
    'tg_aldruhndefenses',
    'tg_bitterbribe',
    'tg_brotherbragor',
    'tg_brotherthief',
    'tg_dartsjudgement',
    'tg_diamonds',
    'tg_enemyparley',
    'tg_hostage',
    'tg_killhardheart',
    'tg_killienith',
    'tg_manorkey',
    'tg_masterhelm',
    'tg_overduepayments',
    'tg_ss_churchpolice',
    'tg_ss_enamor',
    'tg_ss_generosity2',
    'tg_ss_plutocrats',
    'tg_ss_yngling',
    'tg_withershins',
  },
}
-- Globals read from the conditions shared by every INFO that starts the quest (Morrowind/Tribunal/Bloodmoon.esm).
local fixes = {
  -- Berwen (Tel Mora) offers it to anyone: his greeting teaches the topic and the choice INFO writes stage 1. The
  -- generated gate comes from Hrundi's line (FG_DissaplaMine 100, Fighters Guild only), the other way to start.
  fg_corprusstalker = { resetGates = true },
  -- Tholer Saryoni's "Four Corners" INFO has no conditions and the topic is taught by generic INFOs. The generated
  -- gate (TT_StAralor 100) belongs to Endryn Llethan's "duties" line, which also needs Temple rank 7.
  tt_dagonfel = { resetGates = true },
  -- mt_db_contact: Miun-Gei's "Dark Brotherhood" INFO has no conditions and writes MT_DB_Contact 50; only Eno
  -- Hlaalu's line (stage 10) needs Morag Tong rank 2. So it is in no faction list.
  -- Order of the dreams in WereChangeScript, all inside `if BM_SkaalAttack >= 30` (so all three need that stage):
  -- the Ceremony dream only while BM_Ceremony1 is untouched; the bear hunt dream after either Ceremony part
  -- is done (BM_Ceremony2 100 in the same dream sequence, or BM_Ceremony1 100 when first dreaming); the frost giant
  -- dream after either bear hunt part. The script also asks BM_BearHunt1 == 0 / BM_FrostGiant1 == 0, but only on
  -- the Skaal path (nothing dreamed yet); once the previous dream was played (dreamcount 1 or 2) the next quest
  -- starts without it, so those checks would hide a quest that can still start and are not used.
  bm_ceremony2 = werewolf({
    excludedBy = { 'bm_ceremony1' },
    gates = SKAAL_ATTACK,
  }),
  bm_bearhunt2 = werewolf({
    gates = SKAAL_ATTACK,
    gatesAny = {
      { id = 'bm_ceremony2', op = '>=', value = 100 },
      { id = 'bm_ceremony1', op = '>=', value = 100 },
    },
  }),
  bm_frostgiant2 = werewolf({
    gates = SKAAL_ATTACK,
    gatesAny = {
      { id = 'bm_bearhunt2', op = '>=', value = 100 },
      { id = 'bm_bearhunt1', op = '>=', value = 100 },
    },
  }),
  -- Thirsk/Skaal rumor INFOs and OddRumorScript require actual lycanthropy.
  rite_of_the_wolf_giver = {
    requireGlobals = { { global = 'pcwerewolf', op = '==', value = 1, strict = true } },
    noFixedGiver = true,
  },
  -- The Mournhold attack: fab_attack_1 starts it once Almalexia has the Mazed Band (TR_MazedBand 100) and a day
  -- has passed; the generated hint says so but had no gate.
  tr_mhattack = { gates = { { id = 'tr_mazedband', op = '>=', value = 100 } } },
  -- Faral Retheran names Dagoth Tanis only in his duties after the Duel of Honor (and the topic is taught nowhere
  -- else), so the quest cannot start before it.
  hr_dagothtanis = { gates = { { id = 'hr_cowarddisgrace', op = '>=', value = 100 } } },
  -- The separate rescue start is unavailable once Thrud's quest has begun.
  ms_barbarianbook_b = { excludedBy = { 'ms_barbarianbook', 'ms_barbarianbookc' } },
  -- vampire clan quests: only for a vampire of that clan (VampClan 1 = Aundae, 2 = Berne)
  va_vamphunter = g('vampclan', '==', 1),
  va_vampcountess = g('vampclan', '==', 2),
  -- Jobasha offers it once more than 30 slaves were freed
  ms_jobashaabolitionist = g('freedslavescounter', '>', 30),
  -- Bloodmoon: the Skaal guard's greeting once the attack on the village is under way
  bm_skaalattack = g('skaalattack', '==', 1),
  -- Raven Rock colony stages
  co_2 = g('colonystate', '==', 2),
  -- either side, after the choice
  co_4 = either,
  co_5 = either,
  co_7 = either,
  co_10 = either,
  co_11 = either,
  -- Falco Galenus only (ColonySide == 1)
  co_6 = falco,
  co_9 = falco,
  co_12 = falco,
  -- Falco's greeting needs ColonyState == 21, the "Skaal attack" topic line >= 21: the looser one, so it is never hidden
  co_13 = with(falco, 'colonystate', '>=', 21),
  -- Carnius Magius only (ColonySide == 2)
  co_6a = carnius,
  -- Stop the Messenger: Carnius gives it (his "messenger" line, Journal CO_9a 10); Race Against the Clock (co_9)
  -- is Falco's version of the same events
  co_9a = carnius,
  co_12a = carnius,
  co_13a = carnius,
}
-- Prerequisites the generator missed: every line that can start the quest (directly, through the choice
-- that leads to it, or through every line that teaches its topic) needs these journal stages, with and without
-- Patch for Purists. Only those not already implied by the quest's other gates.
local prerequisites = {
  bm_airship_c = { { id = 'bm_airship_a', op = '>=', value = 10 } },
  bm_cursedcaptain_a = { { id = 'bm_cursedcaptain', op = '==', value = 30 } },
  bm_meadhall_a = { { id = 'bm_meadhall', op = '>=', value = 100 } },
  bm_meadhall_b = { { id = 'bm_meadhall', op = '>=', value = 70 } },
  bm_meadhall_c = { { id = 'bm_meadhall', op = '>=', value = 70 } },
  eb_clients = { { id = 'eb_express', op = '>=', value = 50 }, { id = 'eb_pest', op = '>=', value = 40 } },
  ht_minecure = { { id = 'ht_baladasally', op = '>=', value = 100 } },
  ms_gold_kanet_flower = { { id = 'eb_false', op = '>=', value = 60 } },
  mt_db_assernerairan = { { id = 'mt_db_carecalmo', op = '>=', value = 100 } },
  tt_hairshirt = { { id = 'tt_supplymonk', op = '>=', value = 100 } },
}
-- minimum faction rank (from 0) of the dialogue that starts the quest. Kept only where every INFO that writes
-- the journal needs that rank (in its own filter, through the choice that leads to it, or through every line
-- that teaches its topic) or an already started quest, no script writes it, and the same holds with Patch for
-- Purists loaded. Membership is implied: these quests also get requireFaction.
local minRank = {
  ['fighters guild'] = {
    fg_killbosses = 7,
    fg_killcronies = 7,
    fg_killhardheart = 7,
  },
  ['hlaalu'] = {
    hh_bankfraud = 4,
    hh_crassius = 3,
    hh_literacycampaign = 4,
    hh_winsaryoni = 7,
  },
  ['imperial cult'] = {
    ic28_urjorad = 3,
  },
  ['mages guild'] = {
    mg_bethamez = 4,
    mg_joinus = 2,
    mg_mzuleft = 4,
    mg_soulgem2 = 7,
    mg_staffmagnus = 6,
    mg_stopcompetition = 2,
    mg_warlocksring = 6,
  },
  ['morag tong'] = {
    mt_db_assernerairan = 7, -- the topic is only taught at rank 7 (Eno's "special duties"); rank 2 needs it started
    mt_db_carecalmo = 2,
    mt_writbaladas = 9,
    mt_writbero = 9,
    mt_writtherana = 9,
    mt_writvarro = 9,
  },
  ['redoran'] = {
    hr_dagothtanis = 6,
    hr_guardsarethi = 3,
  },
  ['telvanni'] = {
    ht_archmagister = 6,
    ht_baladasally = 3,
    ht_dahrkmezalf = 4,
    ht_eddieamulet = 6,
    ht_eddiering = 6,
    ht_minecure = 4,
    ht_recruiteddie = 5,
    ht_wizardspells = 4,
  },
  ['temple'] = {
    tt_felmscleaver = 5,
    tt_hairshirt = 4,
    tt_llothiscrosier = 4,
  },
}
-- The entries above share helper tables (falco, carnius, either, ...): the loops below write into entries, so give
-- every entry its own table first (gates/excludedBy lists are only read, never changed).
for q, fx in pairs(fixes) do
  local own = {}
  for k, v in pairs(fx) do
    own[k] = v
  end
  fixes[q] = own
end
for faction, ids in pairs(requireFaction) do
  for _, q in ipairs(ids) do
    fixes[q] = fixes[q] or {}
    fixes[q].requireFaction = faction
  end
end
for q, gates in pairs(prerequisites) do
  fixes[q] = fixes[q] or {}
  fixes[q].gates = gates
end
for faction, ranks in pairs(minRank) do
  for q, rank in pairs(ranks) do
    fixes[q] = fixes[q] or {}
    fixes[q].requireFaction = faction
    fixes[q].requireRank = rank
  end
end
for house, ids in pairs(houses) do
  local rivals = {}
  for other in pairs(houses) do
    if other ~= house then
      rivals[#rivals + 1] = other
    end
  end
  table.sort(rivals)
  for _, q in ipairs(ids) do
    fixes[q] = fixes[q] or {}
    fixes[q].excludeIfFaction = rivals
    -- a known glitch lets a player join Hlaalu and Redoran or Telvanni: a member of the quest's own house keeps it
    fixes[q].unlessFaction = house
  end
end
return fixes
