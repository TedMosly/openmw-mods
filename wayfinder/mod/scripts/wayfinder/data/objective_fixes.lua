-- Objective corrections applied when quest packs are decoded, for every locale (logic/questpack.lua).
-- Keyed by objective rule id (the hash shared by data/rules and data/<locale>/quests). The id of one locale is enough:
-- the other locales' rows of the same game rule (same dialogue, stage, targets) get the fix too (logic/questpack.lua).
--   requires : added to the objective's requirements (all must hold)
--   action, any, targets : replace the generated ones
--   hintIf : { [generated English hint] = better hint }; applied only when the row still has that text, so native
--            translations keep theirs (overlay locales translate the new text in data/<locale>/extra.lua)
--
-- The Skaal Test of Loyalty (bm_stones): each stage lists the stones still to visit, but the generic "Activate the
-- <X> Stone" rows carry no condition, so a stone whose ritual is done kept being offered (e.g. stage 66 after the
-- Ritual of Beasts). A stone counts as done once its ritual quest reaches 100 (bm_beasts also 105). The rows that
-- already require the ritual's last step (== 40/50) are left alone.
-- The Ritual of the Sun (bm_sun): icewallScript breaks the wall only at BM_Sun 30 and only while the player carries
-- ingred_eyeball_unique (the Flaming Eye, dropped by Grahl the Lightkeeper, BM_ice_troll_sun, in the Halls of
-- Penumbra); before that the wall just says it is impenetrable. The row was offered from stage 10 with no condition.
local iceWall = {
  requires = {
    { type = 'journal', id = 'bm_sun', op = '==', value = 30 },
    { type = 'item', id = 'ingred_eyeball_unique', count = 1 },
  },
}
-- Script conditions on another quest, read from the scripts that write the journal step:
-- Pilgrimages of the Four Corners (shrinealdsotha, vampiremolag): Ald Sotha counts only after Dagon Fel (Malacath),
-- Bal Ur only after both; UESP lists the same order (Malacath -> Mehrunes Dagon -> Molag Bal of the House of Troubles).
-- House Hlaalu writs (writalen, writberano, writhloggar): the kill is logged only once TR08_Hlaalu is at 70 or later.
local function journalAtLeast(...)
  local r = {}
  for i = 1, select('#', ...), 2 do
    r[#r + 1] = { type = 'journal', id = select(i, ...), op = '>=', value = select(i + 1, ...) }
  end
  return { requires = r }
end
-- The Ritual of Earth (bm_earth): stalresetScript checks two strike orders on the hollow stalagmites
-- (Act_BM_pipe_02, _03, _01, _03, then _01, _03, _02, _01). UESP names them by position: middle, north, south, north,
-- then south, north, middle, south. Stage 30 (author override) and stage 40 pointed at Act_BM_pipe_05, the
-- invisible music loop, with no order; stage 40 also showed the record id.
-- Packs carry each locale's generated text for the row, so hintIf lists those texts (they differ per locale and never
-- clash); the Italian edition translates the English result in data/it/extra.lua.
local stalagmites = { 'act_bm_pipe_01', 'act_bm_pipe_02', 'act_bm_pipe_03' }
local earthFirst = {
  action = 'activate',
  any = true,
  targets = stalagmites,
  hintIf = {
    ['Strike the hollow stalagmites to repeat the notes.'] = 'Strike the hollow stalagmites in this order: middle, north, south, north.',
    ['Die Tonfolge auf den hohlen Stalagmiten nachspielen.'] = 'Die hohlen Stalagmiten in dieser Reihenfolge anschlagen: Mitte, Nord, Süd, Nord.',
    ['Reproduire les notes en frappant les stalagmites creuses.'] = 'Frapper les stalagmites creuses dans cet ordre : milieu, nord, sud, nord.',
    ['Ударять по пустым сталагмитам, чтобы повторить ноты.'] = 'Ударять по пустым сталагмитам в таком порядке: средний, северный, южный, северный.',
  },
}
local earthSecond = {
  action = 'activate',
  any = true,
  targets = stalagmites,
  hintIf = {
    ['Go to act_bm_pipe_05.'] = 'Strike the hollow stalagmites in the new order: south, north, middle, south.',
    ['act_bm_pipe_05 aufsuchen'] = 'Die hohlen Stalagmiten in der neuen Reihenfolge anschlagen: Süd, Nord, Mitte, Süd.',
    ['Rejoindre act_bm_pipe_05'] = 'Frapper les stalagmites creuses dans le nouvel ordre : sud, nord, milieu, sud.',
    ['Идти: act_bm_pipe_05'] = 'Ударять по пустым сталагмитам в новом порядке: южный, северный, средний, южный.',
  },
  requires = { { type = 'journal', id = 'bm_earth', op = '==', value = 40 } },
}
-- Stages 10 and 20 send the player to the cave: the rows name the music loop and the reset activator (both in the
-- Chamber of Song), so both point at the loop with one readable text, and the duplicate is merged.
local earthCave = {
  targets = { 'act_bm_pipe_05' },
  hintIf = {
    ['Go to act_bm_pipe_05.'] = 'Go to the Cave of Hidden Music.',
    ['Go to active_bm_stalreset.'] = 'Go to the Cave of Hidden Music.',
    ['act_bm_pipe_05 aufsuchen'] = 'Höhle der verborgenen Melodie aufsuchen',
    ['active_bm_stalreset aufsuchen'] = 'Höhle der verborgenen Melodie aufsuchen',
    ['Rejoindre act_bm_pipe_05'] = 'Rejoindre la caverne de la Musique cachée',
    ['Rejoindre active_bm_stalreset'] = 'Rejoindre la caverne de la Musique cachée',
    ['Идти: act_bm_pipe_05'] = 'Идти: Пещера Скрытой Музыки',
    ['Идти: active_bm_stalreset'] = 'Идти: Пещера Скрытой Музыки',
  },
}
-- `closing`: the ritual step at which the stone's own gated row ("ritual at 40/50 -> activate the stone") takes over;
-- the generic row steps aside there so the stone is not listed twice.
local function ritualOpen(id, closing)
  local r = { { type = 'journal', id = id, op = '<', value = 100 } }
  if closing then
    r[2] = { type = 'journal', id = id, op = '~=', value = closing }
  end
  return { requires = r }
end
-- Stage additions: `stages = { [quest] = { at = { stages }, rows = { rule ids }, gated = { rule ids } } }` adds a pack
-- row to a stage: `rows` when no unconditioned row there has the same first target, `gated` when that exact row is
-- missing (a rule id, or { src = 'info:<id>' } to find the row of that dialogue in any locale's pack). Each stone script sets BM_Stones to a fixed stage (Water 60, Earth 62, Trees 64,
-- Beasts 66, Sun 68, Wind 70), so the stage only says which stone was done last; the generated stages list only some
-- stones (stage 62 has no Water). Every stage 60-70 gets all six, each shown while its ritual is open (see above).
-- Under Siege (co_13): Falco takes the Tattered Note only once ColonyNord is 10, i.e. all ten fake Skaal in Raven
-- Rock Mine are dead (his INFO checks the global before the note; UESP 'Bloodmoon:Under Siege' lists them). Before
-- that he keeps repeating "go into the mine" even with the note in hand. Six of them are the mine's _b copies; the
-- plain records stand outside for Drastic Measures (co_13a).
local colonyNords = {}
for _, nord in ipairs({
  'alfbrand_b',
  'audmund_b',
  'balfring',
  'bryngrim_b',
  'eifid',
  'fjorkvar',
  'ormvard_b',
  'toralf_b',
  'valgeir_b',
  'vigunn',
}) do
  colonyNords[#colonyNords + 1] = { type = 'dead', id = nord, count = 1 }
end
-- Steps whose dialogue needs a script counter or a wait the generated rule does not show (the INFO checks a global or
-- one of the speaker's local variables): the hint says what is still needed, so the step no longer sends the player to
-- an NPC who has nothing to say yet.
local function hintOnly(old, new)
  return { hintIf = { [old] = new } }
end
local function needs(...)
  local r = {}
  for i = 1, select('#', ...) do
    local g = select(i, ...)
    r[#r + 1] = { type = 'journal', id = g[1], op = g[2], value = g[3] }
  end
  return { requires = r }
end
local fixes = {
  ['aefc20458a37439e'] = ritualOpen('bm_beasts', 50),
  ['6fb366b2c6fd34d7'] = ritualOpen('bm_beasts', 50),
  ['265ef52066bfb10f'] = ritualOpen('bm_earth', 50),
  ['d0ede4d5d21ba7a8'] = ritualOpen('bm_earth', 50),
  ['bff01028cedc12fa'] = ritualOpen('bm_trees', 40),
  ['845133be77aa7b09'] = ritualOpen('bm_sun', 40),
  ['bec87a0533b8cb93'] = ritualOpen('bm_sun', 40),
  ['75dcf5bd3e3ca008'] = ritualOpen('bm_wind', 50),
  ['fd25031c54891542'] = ritualOpen('bm_wind', 50),
  ['23cd44e250370560'] = ritualOpen('bm_water'),
  ['dfa21b80d1e9d41d'] = iceWall,
  ['8490346c54bdd0da'] = earthFirst,
  ['f65debdf56235f32'] = earthSecond,
  ['ea6be2ead7ba0c2a'] = earthCave,
  ['39aad6daa4f5488a'] = earthCave,
  ['d8910ad142115d2a'] = earthCave,
  -- Razing the Forest: Unel Lloran is led to the roots in the abandoned mine shaft (colonyUnel); the rule has no
  -- destination of its own
  ['d104d96aa9a937f2'] = { escortTo = 'act_ex_colony_root_3' },
  ['1a2396948c5d9ac1'] = { requires = colonyNords },
  ['12eff33fc265e7cc'] = { requires = colonyNords },
  -- the French edition's own dialogue ids
  ['e83a310e387f8cf1'] = { requires = colonyNords },
  ['4e414ba150e63d40'] = { requires = colonyNords },
  -- Escorts the generated rules give no destination: the cell whose GetPCCell check ends the escort, or the NPC
  -- the companion must reach (GetDistance), read from each escort script
  ['18bab392b74b2008'] = { escortTo = { cell = 'koal cave' } },
  ['53ea513aeff63b13'] = { escortTo = { cell = 'koal cave' } },
  ['f8f586e13bdac990'] = { escortTo = { cell = 'ebonheart, hawkmoth legion garrison' } },
  ['871dbf40c13beb0c'] = { escortTo = { cell = 'pelagiad, halfway tavern' } },
  ['4cc8435e5ebea51c'] = { escortTo = { cell = 'fort frostmoth, imperial cult shrine' } },
  ['7cdd57e187d883a3'] = { escortTo = { cell = 'fort frostmoth, imperial cult shrine' } },
  ['9a62a4672dbd0a6b'] = { escortTo = { cell = 'ebonheart, argonian mission' } },
  ['d68089e3652b33c9'] = { escortTo = { cell = "balmora, vorar helas' house" } },
  ['710f470532a8fd9a'] = { escortTo = { cell = "vivec, jobasha's rare books" } },
  ['0ed51b4bce1dcdbb'] = { escortTo = { cell = "zainab camp, ashkhan's yurt" } },
  ['fe956338d027a541'] = { escortTo = { cell = "zainab camp, ashkhan's yurt" } },
  ['c3e56af98b0c8464'] = { escortTo = { cell = 'maar gan, shrine' } },
  ['087046fab9fb48e3'] = { escortTo = { cell = 'ald velothi, outpost' } },
  ['2adeec28fc95da8c'] = { escortTo = { cell = 'ald velothi, outpost' } },
  ['5d21b88d415f13ed'] = { escortTo = { cell = "sterdecan's farmhouse" } },
  ['ac9db6dcb02e71cb'] = { escortTo = { cell = "sterdecan's farmhouse" } },
  ['e40ce005c47927d1'] = { escortTo = { cell = 'pelagiad, halfway tavern' } },
  ['e52348588000f7fd'] = { escortTo = { cell = 'pelagiad, halfway tavern' } },
  ['4af0af10386b73bd'] = { escortTo = 'novor drethan' },
  ['891c727bd129ad66'] = { escortTo = 'novor drethan' },
  ['4e7a238e756098b3'] = { escortTo = 'athyn sarethi' },
  ['51e6e4584c1fdf5f'] = { escortTo = 'remasa othril' },
  ['c30f75860301f6a6'] = { escortTo = 'galyn arvel' },
  ['d2195f9c64151459'] = { escortTo = 'galyn arvel' },
  -- these scripts end the escort once the player is no longer in the cell: lead the companion out of it
  ['604b15c634ac12a9'] = { hintIf = { ['Escort Dandsa to Abernanit.'] = 'Escort Dandsa out of Abernanit.' } },
  ['0fe7aaabe86684c0'] = {
    hintIf = {
      ['Escort Hannat Zainsubani to Mamaea, Sanctum of Awakening.'] = 'Escort Hannat Zainsubani out of Mamaea.',
    },
  },
  ['0f249f34bbeb151c'] = {
    hintIf = {
      ['Escort Ragash gra-Shuzgub to Gnisis, Arvs-Drelen.'] = 'Escort Ragash gra-Shuzgub out of Arvs-Drelen.',
    },
  },
  ['1d6e09e864deb069'] = {
    hintIf = {
      ['Escort Frelene Acques to Vivec, Hlaalu Prison Cells.'] = 'Escort Frelene Acques out of the Hlaalu Prison Cells in Vivec.',
    },
  },
  ['795614bd888ba10f'] = {
    hintIf = {
      ['Escort Frelene Acques to Vivec, Hlaalu Prison Cells.'] = 'Escort Frelene Acques out of the Hlaalu Prison Cells in Vivec.',
    },
  },
  ['10a022ecc106170f'] = {
    hintIf = {
      ['Escort Sondaale of Shimmerene to Telasero, Lower Level.'] = 'Escort Sondaale of Shimmerene out of Telasero.',
    },
  },
  ['7ff50a19d1c7949f'] = {
    hintIf = {
      ['Escort Sondaale of Shimmerene to Telasero, Lower Level.'] = 'Escort Sondaale of Shimmerene out of Telasero.',
    },
  },
  -- Jobasha's thanks (FreedSlavesCounter > 30, counted by the slave scripts when a slave is freed)
  ['1273438b82645eab'] = hintOnly(
    'Talk to Jobasha about "Twin Lamps".',
    'Free more than 30 slaves, then talk to Jobasha about "Twin Lamps".'
  ),
  -- Arnsa Thendas sells the Droth Dagger for 600 gold (PCGold >= 600, removed in the result)
  ['c947bb2f1ee2a258'] = { requires = { { type = 'gold', count = 600 } } },
  -- Svenja reports the mead and the pelts after 7 and 5 days (localdaysPassed)
  ['d2d09a72efc330d1'] = hintOnly(
    'Talk to Svenja Snow-Song about "mead hall business" (choose: "Order mead from Skyrim").',
    'Wait 7 days, then talk to Svenja Snow-Song about "mead hall business" (choose: "Order mead from Skyrim").'
  ),
  ['14541668323a3a7f'] = hintOnly(
    'Talk to Svenja Snow-Song about "mead hall business" (choose: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").',
    'Wait 5 days, then talk to Svenja Snow-Song about "mead hall business" (choose: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").'
  ),
  -- Yagrum Bagarn needs a day with the artifact (dayspassed >= 1)
  ['efb950b11b2ded4b'] = hintOnly(
    'Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").',
    'Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").'
  ),
  ['1c49f8f2a522acea'] = hintOnly(
    'Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").',
    'Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").'
  ),
  ['5e64dacdd235ad1b'] = hintOnly(
    'Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").',
    'Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").'
  ),
  ['7565bc0483228d56'] = hintOnly(
    'Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").',
    'Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").'
  ),
  -- Nibani Maesa judges you only on a later day: her day counter (localdaysPassed) must reach 2
  ['844933ecb0d9f13c'] = hintOnly(
    'Talk to Nibani Maesa about "My judgement" (choose: "Continue > Tell how I got corprus disease and was cured").',
    'Come back another day, then talk to Nibani Maesa about "My judgement" (choose: "Continue > Tell how I got corprus disease and was cured").'
  ),
  -- Krish opens the way upstairs only once the eight grahls are dead (trollsdead == 8)
  ['99105bb130696283'] = hintOnly(
    'Talk to Krish.',
    'Kill all eight grahls in the Caverns of Karstaag, then talk to Krish.'
  ),
  ['8833776d59d929cf'] = hintOnly(
    'Talk to Krish about "get upstairs".',
    'Kill all eight grahls in the Caverns of Karstaag, then talk to Krish about "get upstairs".'
  ),
  -- Crassius Curio promotes you only with nothing on (his INFO checks PCClothingModifier <= 0)
  ['7ff83c1ae6e72f72'] = hintOnly(
    'Talk to Crassius Curio.',
    'Take off all your clothes and armor, then talk to Crassius Curio.'
  ),
  -- Steps whose every dialogue variant needs another quest's stage, which the generated rule left out: the step is
  -- now shown as locked behind that quest instead of sending the player to an NPC who does not answer yet.
  ['74cb5f7a41ea6697'] = needs({ 'a1_v_vivecinformants', '>=', 1 }), -- a1_7huleeyainformant -> 2
  ['b7bc5d0cb878b478'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 2
  ['07112c806c5767a5'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 5
  ['21ba597087a61a40'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 5
  ['31ce55052e647bbd'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 5
  ['cf3f15aeee3e17d4'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 5
  ['8dc8de3165a3c9c3'] = needs({ 'a2_1_meetsulmatuul', '>=', 60 }), -- a2_2_6thhouse -> 7
  ['ca223d7500e315c1'] = needs({ 'a2_3_corpruscure', '>=', 10 }), -- a2_3_corprussafe -> 100
  ['05b63b4946903bca'] = needs({ 'a2_6_incarnate', '>=', 1 }), -- b1_unifyurshilaku -> 5
  ['97ef566e196bedba'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b3_zainabbride -> 4
  ['79c9c9afc145abe2'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b3_zainabbride -> 5
  ['516db9ab4f21ee45'] = needs(
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_heartfire -> 5
  ['65a71c0647c2fabe'] = needs(
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_heartfire -> 5
  ['a7cde4e9d60f60a8'] = needs(
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_heartfire -> 5
  ['071c014297e915d4'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_robe -> 5
  ['0f564989d635d25f'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_robe -> 5
  ['8e360867d8258732'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_waraxe', '>=', 1 }
  ), -- b4_robe -> 5
  ['8a5042fed0968dbe'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 }
  ), -- b4_waraxe -> 5
  ['c97aa92eba8a1861'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 }
  ), -- b4_waraxe -> 5
  ['ccf19354b1c9d118'] = needs(
    { 'b4_heartfire', '>=', 1 },
    { 'b4_killwarlovers', '>=', 5 },
    { 'b4_robe', '>=', 1 }
  ), -- b4_waraxe -> 5
  ['774e813a60a97f60'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_arobarhort -> 10
  ['48fac9b7446d3607'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_arobarhort -> 50
  ['6a1b50e4283ef37e'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_arobarhort -> 50
  ['03cb4389d23e68fa'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_llethrihort -> 10
  ['0d1122cd310e5954'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_llethrihort -> 50
  ['8a575f4306c0869d'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_llethrihort -> 50
  ['bae706f2cd01df0c'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_morvaynhort -> 10
  ['dcfd212f639fc86f'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_morvaynhort -> 50
  ['e5d08ababb77b217'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_morvaynhort -> 50
  ['9a998519f726ed54'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_ramoranhort -> 10
  ['0790c37a610213a4'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_ramoranhort -> 50
  ['db33bbb73d95d157'] = needs({ 'b5_sarethihort', '>=', 50 }), -- b5_ramoranhort -> 50
  ['51566cf07c49d094'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_sarethihort -> 10
  ['e41c4ca262ebad91'] = needs({ 'a2_6_incarnate', '>=', 50 }), -- b5_sarethihort -> 25
  ['10b346b6bd52ceff'] = needs(
    { 'b5_arobarhort', '>=', 50 },
    { 'b5_llethrihort', '>=', 50 },
    { 'b5_morvaynhort', '>=', 50 },
    { 'b5_ramoranhort', '>=', 50 },
    { 'b5_sarethihort', '>=', 50 }
  ), -- b5_venimhort -> 30
  ['a60ae18b29f36c2c'] = needs({ 'bm_wolfgiver_a', '==', 10 }), -- bm_wolfgiver -> 80
  ['7668c4ba3826f34f'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }), -- ht_dwemerlaw -> 110
  ['cfb2f402491a3657'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }), -- ht_dwemerlaw -> 110 (fr)
  ['a0f4a8cece050940'] = needs({ 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 120
  ['72099bd050dd88a0'] = needs({ 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 120 (fr)
  ['9076162b803cb530'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }, { 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 130
  ['ce80e1810941cb16'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }, { 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 130 (fr)
  ['bb73517422cb91cc'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }, { 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 130
  ['a48004dd6a239e31'] = needs({ 'ht_chroniclesnchuleft', '>=', 100 }, { 'ht_fireandfaith', '>=', 100 }), -- ht_dwemerlaw -> 130 (fr)
  ['72cd652d05dcd600'] = needs({ 'ic12_dinner', '>=', 1 }), -- ic12_benunius -> 5
  ['6f6197553c58f628'] = needs({ 'ic15_missing_not', '~=', 1 }), -- ic15_missing_limeware -> 50
  ['73ad9b8dd0fd8ac2'] = needs({ 'ic15_missing_not', '~=', 1 }), -- ic15_missing_limeware -> 50 (fr)
  ['6fb95683cb548293'] = needs({ 'ic15_missing_not', '~=', 1 }), -- ic15_missing_limeware -> 50
  ['732ea26deffd9405'] = needs({ 'ic15_missing_not', '~=', 1 }), -- ic15_missing_limeware -> 50 (fr)
  ['2068e886fb35539f'] = needs({ 'ic16_haunting_not', '~=', 1 }), -- ic16_haunting -> 50
  ['aef3fc884a55edee'] = needs({ 'ic16_haunting_not', '~=', 1 }), -- ic16_haunting -> 50
  ['fbb8e0fa9d9a9019'] = needs({ 'ic17_witch_not', '~=', 1 }), -- ic17_witch -> 50
  ['71cc55932c8e070e'] = needs({ 'ic19_restless_not', '~=', 1 }), -- ic19_restless_spirit -> 50
  ['75eab63ed51444d1'] = needs({ 'ic26_amanin_free', '>=', 5 }), -- ic26_amanin -> 60
  ['8d2f1cc6c4b6236a'] = needs({ 'ic26_amanin_free', '>=', 5 }), -- ic26_amanin -> 60
  ['54d70f62376c001c'] = needs({ 'ic27_oracle', '>=', 1 }), -- ic27_oracle_a -> 40
  ['8f153eb777ae04eb'] = needs({ 'ic27_oracle', '>=', 1 }), -- ic27_oracle_a -> 45
  ['1fb64f4307a90808'] = needs({ 'il_scrapmetal', '>=', 100 }), -- il_damsel -> 200
  ['5487e8729cc0ba4f'] = needs({ 'il_scrapmetal', '>=', 100 }), -- il_damsel -> 200 (fr)
  ['94951d63ee395e48'] = needs({ 'ms_bouncer_galms', '>=', 50 }), -- ms_bouncer -> 120
  ['ffb508a933798b48'] = needs({ 'ms_bouncer_galms', '>=', 50 }), -- ms_bouncer -> 120
  ['5a7f6600dd6e83fe'] = needs({ 'tg_ss_enamor', '>=', 100 }), -- tg_ss_greedyslaver -> 10
  ['8648b9917d018af7'] = needs({ 'tg_ss_enamor', '>=', 100 }), -- tg_ss_greedyslaver -> 10 (fr)
  ['28b2fd1578706a45'] = needs({ 'town_tel_vos', '>=', 10 }), -- town_tel_vos_ashur -> 5
  ['366398bd9d6a62bf'] = needs(
    { 'tr08_hlaalu_alen', '>=', 1 },
    { 'tr08_hlaalu_berano', '>=', 1 },
    { 'tr08_hlaalu_hloggar', '>=', 1 }
  ), -- tr08_hlaalu -> 100
  ['dcc10df65c7a27da'] = needs(
    { 'tr08_hlaalu_alen_a', '>=', 1 },
    { 'tr08_hlaalu_berano', '>=', 1 },
    { 'tr08_hlaalu_hloggar', '>=', 1 }
  ), -- tr08_hlaalu -> 110
  ['7b65b23b2f9dbdc5'] = needs({ 'tr09_gee-pop', '>=', 10 }), -- tr09_granny -> 20
  ['928d490f5d60432a'] = journalAtLeast('tt_dagonfel', 100),
  ['ae13ea9528b1abf4'] = journalAtLeast('tt_dagonfel', 100, 'tt_aldsotha', 100),
  ['594c93124ea5b86f'] = journalAtLeast('tr08_hlaalu', 70),
  ['6f42ce7ddd53b238'] = journalAtLeast('tr08_hlaalu', 70),
  ['a3e96773764e9896'] = journalAtLeast('tr08_hlaalu', 70),
}
-- Lowest disposition the speaker needs for every dialogue variant that writes the step's next stage (INFO data, 50 or
-- more): the step says so, since below it the NPC just does not answer the topic (persuade or bribe first).
fixes.disposition = {
  ['a77bf62e2aec0936'] = 50, -- a2_3_corpruscure -> 20
  ['02387a59b89b5db8'] = 50, -- a2_3_corpruscure -> 25
  ['20266daa9a32c938'] = 50, -- a2_3_corpruscure -> 25
  ['7e6db5dbd8c5a028'] = 50, -- a2_3_corpruscure -> 25
  ['a6e112d11f096940'] = 50, -- a2_3_corpruscure -> 25
  ['e6725ccbc87874ac'] = 50, -- a2_3_corpruscure -> 46
  ['e6a86d69dd011569'] = 50, -- a2_3_corpruscure -> 46
  ['e7d9c1b8e61becde'] = 50, -- a2_3_corpruscure -> 46
  ['f21cfe0ea1c116c4'] = 50, -- a2_3_corpruscure -> 46
  ['9c2922e5fe4345b6'] = 50, -- a2_3_corpruscure -> 50
  ['a4226ffedaab7b46'] = 50, -- a2_3_corpruscure -> 50
  ['b580f366479cdb8a'] = 50, -- a2_3_corpruscure -> 50
  ['a1517537bc3b890c'] = 70, -- a2_3_corpruskiller -> 30
  ['516db9ab4f21ee45'] = 90, -- b4_heartfire -> 5
  ['65a71c0647c2fabe'] = 90, -- b4_heartfire -> 5
  ['a7cde4e9d60f60a8'] = 90, -- b4_heartfire -> 5
  ['1478609f79dda7b8'] = 50, -- b4_killwarlovers -> 35
  ['17a87e6763632599'] = 50, -- b4_killwarlovers -> 35
  ['a4638c4dab9b797f'] = 50, -- b4_killwarlovers -> 35
  ['071c014297e915d4'] = 90, -- b4_robe -> 5
  ['0f564989d635d25f'] = 90, -- b4_robe -> 5
  ['8e360867d8258732'] = 90, -- b4_robe -> 5
  ['8a5042fed0968dbe'] = 90, -- b4_waraxe -> 5
  ['c97aa92eba8a1861'] = 90, -- b4_waraxe -> 5
  ['ccf19354b1c9d118'] = 90, -- b4_waraxe -> 5
  ['232b8976f412af5a'] = 50, -- b5_arobarhort -> 20
  ['4215a274518ddac6'] = 70, -- b5_morvaynhort -> 20
  ['cab94a58562ddfc6'] = 80, -- b5_ramoranhort -> 20
  ['831b50cad9d0e3b9'] = 70, -- b7_nelothhort -> 50
  ['7a4f8c1b9b03dd7d'] = 60, -- bm_morale -> 60
  ['aac2a4b34c2a7a8c'] = 60, -- bm_morale -> 60
  ['ca1d4a46817d5488'] = 60, -- bm_morale -> 60
  ['3200b3f49d28b301'] = 90, -- bm_retribution -> 50
  ['cffe2bb1347ff571'] = 70, -- fg_sottilde -> 50
  ['ce7b332e90bb102f'] = 50, -- fg_tenimbounty -> 60
  ['6b62002446fe7c2d'] = 70, -- fg_vas -> 85
  ['e7221076658cce9c'] = 90, -- hr_stronghold -> 231
  ['5b1ca0b3eab293da'] = 90, -- ht_cureblight -> 40
  ['8e8363d8b10c9bbf'] = 70, -- ht_spybaladas -> 61
  ['f04a232914ac7693'] = 70, -- ht_spybaladas -> 61 (fr)
  ['f5e7a2cd44cccb8a'] = 70, -- ht_spybaladas -> 61
  ['ee45cc5d76b27e7c'] = 70, -- ht_spybaladas -> 61 (fr)
  ['24ae5f1fcbc47795'] = 80, -- ht_spybaladas -> 71
  ['0ca27f03fa80c63c'] = 80, -- ht_spybaladas -> 71 (fr)
  ['f00f89e8c656a789'] = 80, -- ht_spybaladas -> 71
  ['bd733bb90ad48325'] = 80, -- ht_spybaladas -> 71 (fr)
  ['ead0d03b5c453a9a'] = 80, -- ic11_shirt -> 10
  ['72cd652d05dcd600'] = 70, -- ic12_benunius -> 5
  ['7442f63ba5ecbf70'] = 50, -- ic9_argonian_alms -> 10
  ['3640605e355a1f5a'] = 80, -- ic9_argonian_alms -> 20
  ['6dddd0e7bc3f9d61'] = 70, -- il_maidentoken -> 50
  ['8d481393b9f1d9db'] = 70, -- mg_joinus -> 30
  ['bf85a64a0eb02d07'] = 80, -- ms_barbarianbook -> 40
  ['e2b7d43c6ca94c52'] = 80, -- ms_barbarianbook -> 40
  ['d4baa17ee0dd0e1d'] = 75, -- ms_bouncer -> 20
  ['59f9286fb73605dd'] = 80, -- ms_estatesale -> 35
  ['c947bb2f1ee2a258'] = 70, -- ms_estatesale -> 50
  ['6a639d1ed72f1d4a'] = 80, -- ms_hentuspants -> 50
  ['d8f40a22e792c325'] = 75, -- ms_holyelf -> 150
  ['1273438b82645eab'] = 70, -- ms_jobashaabolitionist -> 100
  ['a4048fc007394a4f'] = 70, -- mt_db_contact -> 60
  ['62870873bf9f06a7'] = 90, -- mt_db_contact -> 70
  ['f2cb23e1014857a8'] = 50, -- mv_angrytrader -> 10
  ['c7f806b1c4ee4318'] = 50, -- mv_bountyhunter -> 50
  ['e8aa7386da13629b'] = 50, -- mv_bountyhunter -> 50
  ['cf0a4b0f8969c95a'] = 60, -- mv_bountyhunter -> 60
  ['e165dcf5084bd576'] = 60, -- mv_bountyhunter -> 60
  ['c62079583472f5dc'] = 50, -- mv_runawayslave -> 20
  ['40ca1e26d216215c'] = 50, -- romance_ahnassi -> 75
  ['7b53b2b35160e3b5'] = 50, -- romance_ahnassi -> 75
  ['50e78feee6ee175d'] = 60, -- tg_enemyparley -> 50
  ['dfa276bb67ce689f'] = 70, -- tg_manorkey -> 30
  ['a4aec30e2c21928b'] = 95, -- tg_redorancookbook -> 30
  ['28b2fd1578706a45'] = 50, -- town_tel_vos_ashur -> 5
  ['347f5fa4e7197e51'] = 70, -- tr05_people -> 50
  ['3c42c3cbccc13182'] = 70, -- tr05_people -> 50
  ['e011f76614331a5d'] = 70, -- tr05_people -> 50
  ['1044b1029f0265a7'] = 80, -- tr09_journalist -> 95
  ['8bd13e4495b09387'] = 80, -- tr09_journalist -> 95
  ['9e4b1d3f5682b234'] = 60, -- tr_assassins -> 40
}
fixes.stages = {
  -- Fallaise sets 70 even if Isobel has not received the berries. The existing
  -- delivery row is gated on BM_WolfGiver_a < 10, complementary to Ettiene.
  bm_wolfgiver = { at = { 70 }, gated = { '90e976d2740d9e02' } },
  -- Hircine's Hunt: once Carius follows you, the Glowing Key in the Outer Ring opens the maze gate
  -- (mazegate1Script); Carius only stops to talk (cariustalk) on the way there. The key comes first.
  bm_wildhunt = { at = { 42, 49 }, first = { { src = 'script:hircinekeyscript' } } },
  bm_stones = {
    at = { 60, 62, 64, 66, 68, 70 },
    rows = {
      '23cd44e250370560',
      '265ef52066bfb10f',
      'bff01028cedc12fa',
      'aefc20458a37439e',
      '845133be77aa7b09',
      '75dcf5bd3e3ca008',
    },
    -- the gated closing rows (Earth 50, Trees 40, Beasts 50, Sun 40, Wind 50), added where the stage lacks them
    gated = {
      '6f7667ec49abb5ee',
      '8e1d6c63c33532d4',
      'a707bb28c49b809a',
      '09e0647c1fc1c8ca',
      'eca0fda471506994',
    },
  },
  -- Stages that stay without a step on purpose (dead ends in the game's own dialogue, so nothing is added):
  -- Bal Molagmer, The Dwemer Goblet 60: Stacey's INFO for == 60 (no result) answers before the one that writes 100, and
  -- Danso Indules refuses at 60 too; no other record writes TG_SS_ChurchPolice.
  -- Ahnassi 90: the "share a gift" INFO for >= 90 (no result) answers before every robe INFO; no record leaves 90.
  -- Rabinna's Inner Beauty: if Rabinna dies on the way (101), Vorar Helas still talks about Relam Arinith (-> 103,
  -- his INFO needs Rabinna dead) and takes the 20 moon sugar (-> 109); both rows exist at other stages.
  mv_slavemule = { at = { 101 }, gated = { '7ade366f042454c8', 'a30abd65203767f5' } },
}
-- Apply before translation and area discovery, to each pack's own objects.
function fixes.wolfGiver(stages)
  for n, stage in pairs(stages) do
    local objs = stage.objectives
    for i = #objs, 1, -1 do
      local obj = objs[i]
      -- RitualTransform is started at 105. Its generated two-kill rule
      -- never describes the ritual. Stage 90 has a dedicated heart step.
      if n <= 105 and obj.src == 'script:ritualtransform' and obj.action == 'kill' then
        table.remove(objs, i)
      end
    end
  end
  -- Isobel assigns her errand at 50 and can only accept berries from 60.
  -- Get her greeting before turning in the petals, even if already held.
  if stages[50] then
    stages[50].objectives = {
      {
        src = 'info:231671119666316135',
        action = 'talk',
        targets = { 'glenmoril_witch_cave_3' },
        hintKey = 'hint_wf_isobel',
        hint = 'Talk to Isobel in the cave before giving Fallaise the petals.',
        stepKey = 'isobel_greeting',
        space = false,
        topic = false,
        choice = false,
        any = false,
        confidence = 3,
        next = 60,
        requires = {},
      },
    }
  end
end

return fixes
