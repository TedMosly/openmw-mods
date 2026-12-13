-- Extra steps that the generated data does not have: steps whose only purpose is to unlock a dialogue topic.
-- extra[questId][stage] = list of objectives, shown before the generated ones for that stage.
local function talk(id, hint)
  return { action = "talk", targets = { id }, space = false, topic = false, choice = false, any = false, requires = {},
    hint = hint, confidence = 1, src = "override", stepKey = "extra:" .. id }
end
local matchmaker = {
  talk("sunel hlas", "Trova un pretendente per Marena: parla con Sunel Hlas (mercante nel Grande Bazar), poi torna da lei."),
  talk("fons beren", "Trova un pretendente per Marena: parla con Fons Beren (dall'altra parte del Grande Bazar), poi torna da lei."),
  talk("goval ralen", "Trova un pretendente per Marena: parla con Goval Ralen (Quartiere del Tempio), poi torna da lei."),
}
local G = "Raggiungi il punto segnato sulla bussola"
return {
  -- extra steps, by quest and stage
  steps = {
    ms_matchmaker = { [40] = matchmaker, [50] = matchmaker },
    -- ms_summoner starts with Drathas Reyas' rumor; Ovis Velas only shows up (and attacks) after that
    ms_summoner = { start = {
      talk("drathas reyas", "Chiedi a Drathas Reyas (Grande Bazar) delle ultime voci: ti parla di un mago di nome Velas. Poi esci dalla zona e torna verso il negozio di magia del Bazar: Ovis Velas comparirà e ti attaccherà."),
    } },
  },
  -- objectives to remove: quest -> { stages = {...}, next = stage they jump to }
  drop = {
    -- "forge the blade" -> 65 is collecting the finished blade: only valid once Yagak is forging it (stage 60)
    tr_blade = { stages = { 10, 15, 20, 25, 30, 35, 40, 45, 50, 55 }, next = 65 },
  },
  -- replacement "how to start" text for unstarted quests whose generated start is misleading
  startHints = {
    ms_summoner = "Chiedi a Drathas Reyas (Grande Bazar) delle ultime voci. Poi esci dalla zona e torna verso il negozio di magia del Bazar: Ovis Velas comparirà e ti attaccherà. Uccidilo e prendi la chiave dal suo corpo.",
    ms_barbarianbook_b = "Dilborn è tenuto in ostaggio dalla banda di Drathas Nerus nelle fogne residenziali della Vecchia Mournhold: elimina la banda e parla con lui. Di solito ci arrivi con «Il barbaro e il libro», chiedendo a Thrud del suo amico scomparso.",
  },
  -- unstarted quests that disappear once an alternative quest has started (checked in game)
  startExcludes = {
    -- Dilborn is the "free him without Thrud" variant; after The Barbarian and the Book he is already gone
    ms_barbarianbook_b = { "ms_barbarianbook", "ms_barbarianbookc" },
  },
  -- where a quest actor goes later, used when it is no longer at its original spot
  altPlaces = {
    ["shunari eye-fly"] = { "old mournhold: temple gardens" },
  },
  -- who really starts the quest, when the generated giver is wrong
  startGivers = {
    ms_summoner = "drathas reyas",
  },
  -- notes added to the "how to start" text of unstarted quests
  startNotes = {
    ms_estatesale = "Non si può iniziare mentre su Mournhold ci sono le tempeste di cenere (dopo «Una dimostrazione di potere» e fino alla fine del «Dio Impazzito»).",
  },
  -- better text for hints that only showed an internal record id
  hints = {
    ["Go to act_dwe_weather00."] = "Usa le leve del macchinario del tempo dwemer a Bamz-Amschend finché il diario non si aggiorna.",
    ["Go to active_dbhideout."] = "Raggiungi il nascondiglio della Confraternita Oscura.",
    ["Go to azura spirit_trib."] = "Raggiungi lo spirito di Azura.",
    ["Go to azura spirit."] = "Raggiungi lo spirito di Azura.",
    ["Go to fab_cent_fight_watcher."] = "Raggiungi il punto da cui assistere alla scena a Bamz-Amschend.",
    ["Go to ex_co_shipwreck."] = "Raggiungi il relitto della nave di rifornimento.",
    ["Go to active_bm_karstaag."] = "Raggiungi il Castello Karstaag.",
    ["Go to active_bm_smugglers."] = G .. " (covo dei contrabbandieri).",
    ["Go to active_frostattack_unique."] = G .. ".",
    ["Go to act_bm_pipe_05."] = G .. " (stalagmite cava).",
    ["Go to active_bm_stalreset."] = G .. " (stalagmiti).",
    ["Go to active_bm_penumbra."] = G .. ".",
    ["Go to active_bm_penumbra2."] = G .. ".",
    ["Go to act_ex_colony_root_3."] = G .. ".",
    ["Escort active_bm_tracker1."] = "Segui il cacciatore che ti fa da guida.",
    ["Escort active_assassin_unique."] = G .. ".",
    -- ms_crimsonplague: the rumor is gone after An Attack on Mournhold; Nerile can start the quest directly
    ['Talk to Mehra Helas about "latest rumors".'] = 'Chiedi a Mehra Helas delle "latest rumors": deve parlarti di una nuova malattia. Se parla d\'altro (succede dopo «Un attacco a Mournhold»), vai direttamente da Nerile Andaren.',
    -- ms_jobhunt: Bols only talks about it once Ilnori has gone, which happens when you leave and come back
    ['Talk to Bols Indalen about "Ilnori Faustus".'] = 'Esci dalla Craftsmen\'s Hall e rientra: Ilnori Faustus se ne va. Poi parla con Bols Indalen di "Ilnori Faustus".',
    ["Escort Delyna Mandas to tel fyr."] = "Scorta Delyna Mandas fino a Tel Fyr.",
    ["Escort Pemenie to gnaar mok."] = "Scorta Pemenie fino a Gnaar Mok.",
    ["Escort Paur Maston to molag mar."] = "Scorta Paur Maston fino a Molag Mar.",
  },
}
