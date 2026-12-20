-- Extra steps that the generated data does not have: steps whose only purpose is to unlock a dialogue topic.
-- extra[questId][stage] = list of objectives, shown before the generated ones for that stage.
local function talk(id, hint)
  return {
    action = 'talk',
    targets = { id },
    space = false,
    topic = false,
    choice = false,
    any = false,
    requires = {},
    hint = hint,
    confidence = 1,
    src = 'override',
    stepKey = 'extra:' .. id,
  }
end
local matchmaker = {
  talk(
    'sunel hlas',
    'Trova un pretendente per Marena: parla con Sunel Hlas (mercante nel Grande Bazar), poi torna da lei.'
  ),
  talk(
    'fons beren',
    "Trova un pretendente per Marena: parla con Fons Beren (dall'altra parte del Grande Bazar), poi torna da lei."
  ),
  talk(
    'goval ralen',
    'Trova un pretendente per Marena: parla con Goval Ralen (Quartiere del Tempio), poi torna da lei.'
  ),
}
local G = 'Raggiungi il punto segnato sulla bussola'
return {
  -- extra steps, by quest and stage
  steps = {
    ms_matchmaker = { [40] = matchmaker, [50] = matchmaker },
    -- ms_summoner starts with Drathas Reyas' rumor; Ovis Velas only shows up (and attacks) after that
    ms_summoner = {
      start = {
        talk(
          'drathas reyas',
          'Chiedi a Drathas Reyas (Grande Bazar) delle ultime voci: ti parla di un mago di nome Velas. Poi esci dalla zona e torna verso il negozio di magia del Bazar: Ovis Velas comparirà e ti attaccherà.'
        ),
      },
    },
  },
  -- titles of quests named by data/quest_title_fixes.lua (the Italian journal's own title entry)
  quests = {
    ["East Empire Company: The Factor's Estate"] = "Compagnia dell'Impero Orientale: La Tenuta del Fattore",
    ['Blood Ties'] = 'Legami di Sangue',
  },
  -- replacement "how to start" text for unstarted quests whose generated start is misleading
  startHints = {
    bm_ceremony2 = 'Da lupo mannaro, dormi: Hircine ti chiamerà in sogno.',
    bm_bearhunt2 = 'Da lupo mannaro, dormi: Hircine ti chiamerà in sogno.',
    bm_frostgiant2 = 'Da lupo mannaro, dormi: Hircine ti chiamerà in sogno.',
    ms_summoner = 'Chiedi a Drathas Reyas (Grande Bazar) delle ultime voci. Poi esci dalla zona e torna verso il negozio di magia del Bazar: Ovis Velas comparirà e ti attaccherà. Uccidilo e prendi la chiave dal suo corpo.',
    ms_barbarianbook_b = 'Dilborn è tenuto in ostaggio dalla banda di Drathas Nerus nelle fogne residenziali della Vecchia Mournhold: elimina la banda e parla con lui. Di solito ci arrivi con «Il barbaro e il libro», chiedendo a Thrud del suo amico scomparso.',
  },
  -- who really starts the quest, when the generated giver is wrong
  startGivers = {
    ms_summoner = 'drathas reyas',
  },
  -- notes added to the "how to start" text of unstarted quests
  startNotes = {
    ms_estatesale = 'Non si può iniziare mentre su Mournhold ci sono le tempeste di cenere (dopo «Una dimostrazione di potere» e fino alla fine del «Dio Impazzito»).',
  },
  -- better text for hints that only showed an internal record id
  hints = {
    ['Give ripened belladonna berries to Isobel in the Gloomy Cave.'] =
      'Porta un grappolo di belladonna matura a Isobel nella grotta. Parlale per consegnarlo.',
    ['Give wolfsbane petals to Fallaise in the Gloomy Cave.'] =
      'Porta i petali di aconito a Fallaise nella grotta.',
    ['Go to act_dwe_weather00.'] = 'Usa le leve del macchinario del tempo dwemer a Bamz-Amschend finché il diario non si aggiorna.',
    ['Go to active_dbhideout.'] = 'Raggiungi il nascondiglio della Confraternita Oscura.',
    ['Go to azura spirit_trib.'] = 'Raggiungi lo spirito di Azura.',
    ['Go to azura spirit.'] = 'Raggiungi lo spirito di Azura.',
    ['Go to fab_cent_fight_watcher.'] = 'Raggiungi il punto da cui assistere alla scena a Bamz-Amschend.',
    ['Go to ex_co_shipwreck.'] = 'Raggiungi il relitto della nave di rifornimento.',
    ['Go to active_bm_karstaag.'] = 'Raggiungi il Castello Karstaag.',
    ['Go to active_bm_smugglers.'] = G .. ' (covo dei contrabbandieri).',
    ['Go to active_frostattack_unique.'] = G .. '.',
    ['Go to the Cave of Hidden Music.'] = 'Raggiungi la Caverna della Musica Nascosta.',
    ['Strike the hollow stalagmites in this order: middle, north, south, north.'] = 'Colpisci le stalagmiti cave in questo ordine: centro, nord, sud, nord.',
    ['Strike the hollow stalagmites in the new order: south, north, middle, south.'] = 'Colpisci le stalagmiti cave nel nuovo ordine: sud, nord, centro, sud.',
    ['Go to active_bm_penumbra.'] = G .. '.',
    ['Go to active_bm_penumbra2.'] = G .. '.',
    ['Go to act_ex_colony_root_3.'] = G .. '.',
    ['Escort active_bm_tracker1.'] = 'Segui il cacciatore che ti fa da guida.',
    ['Escort active_assassin_unique.'] = G .. '.',
    -- ms_crimsonplague: the rumor is gone after An Attack on Mournhold; Nerile can start the quest directly
    ['Talk to Mehra Helas about "latest rumors".'] = 'Chiedi a Mehra Helas delle "latest rumors": deve parlarti di una nuova malattia. Se parla d\'altro (succede dopo «Un attacco a Mournhold»), vai direttamente da Nerile Andaren.',
    -- ms_jobhunt: Bols only talks about it once Ilnori has gone, which happens when you leave and come back
    ['Talk to Bols Indalen about "Ilnori Faustus".'] = 'Esci dalla Craftsmen\'s Hall e rientra: Ilnori Faustus se ne va. Poi parla con Bols Indalen di "Ilnori Faustus".',
    -- escorts that end once the player has left the place
    ['Escort Dandsa out of Abernanit.'] = 'Scorta Dandsa fuori da Abernanit.',
    ['Escort Hannat Zainsubani out of Mamaea.'] = 'Scorta Hannat Zainsubani fuori da Mamaea.',
    ['Escort Ragash gra-Shuzgub out of Arvs-Drelen.'] = 'Scorta Ragash gra-Shuzgub fuori da Arvs-Drelen.',
    ['Escort Frelene Acques out of the Hlaalu Prison Cells in Vivec.'] = 'Scorta Frelene Acques fuori dalle prigioni Hlaalu di Vivec.',
    ['Escort Sondaale of Shimmerene out of Telasero.'] = 'Scorta Sondaale di Shimmerene fuori da Telasero.',
    ['Escort Delyna Mandas to tel fyr.'] = 'Scorta Delyna Mandas fino a Tel Fyr.',
    ['Escort Pemenie to gnaar mok.'] = 'Scorta Pemenie fino a Gnaar Mok.',
    ['Escort Paur Maston to molag mar.'] = 'Scorta Paur Maston fino a Molag Mar.',
    -- steps that wait for a counter or for days to pass
    ['Free more than 30 slaves, then talk to Jobasha about "Twin Lamps".'] = 'Libera più di 30 schiavi, poi parla con Jobasha di "Twin Lamps".',
    ['Wait 7 days, then talk to Svenja Snow-Song about "mead hall business" (choose: "Order mead from Skyrim").'] = 'Aspetta 7 giorni, poi parla con Svenja Snow-Song di "mead hall business" (scegli: "Order mead from Skyrim").',
    ['Wait 5 days, then talk to Svenja Snow-Song about "mead hall business" (choose: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").'] = 'Aspetta 5 giorni, poi parla con Svenja Snow-Song di "mead hall business" (scegli: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").',
    ['Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").'] = 'Aspetta un giorno che Yagrum Bagarn studi l\'artefatto, poi dai Unique Dwemer Artifact a Yagrum Bagarn (chiedi di "mythopoeic enchantments") (scegli: "Please activate Wraithguard.").',
    ['Wait a day while Yagrum Bagarn studies the artifact, then give him the Unique Dwemer Artifact (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").'] = 'Aspetta un giorno che Yagrum Bagarn studi l\'artefatto, poi dai Unique Dwemer Artifact a Yagrum Bagarn (chiedi di "mythopoeic enchantments") (scegli: "Please activate Wraithguard").',
    ['Come back another day, then talk to Nibani Maesa about "My judgement" (choose: "Continue > Tell how I got corprus disease and was cured").'] = 'Torna un altro giorno e parla con Nibani Maesa di "My judgement" (scegli: "Continue > Tell how I got corprus disease and was cured").',
    ['Take off all your clothes and armor, then talk to Crassius Curio.'] = "Togliti tutti i vestiti e l'armatura, poi parla con Crassius Curio.",
    ['Kill all eight grahls in the Caverns of Karstaag, then talk to Krish.'] = 'Uccidi tutti e otto i grahl nelle Caverne di Karstaag, poi parla con Krish.',
    ['Kill all eight grahls in the Caverns of Karstaag, then talk to Krish about "get upstairs".'] = 'Uccidi tutti e otto i grahl nelle Caverne di Karstaag, poi parla con Krish di "get upstairs".',
  },
}
