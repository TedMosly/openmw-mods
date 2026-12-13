-- Italian translation tables for Wayfinder (English text -> Italian text).
-- hints/quests/requires/regions are keyed by the English string; topicInfo maps an English topic (lowercase)
-- to a dialogue INFO id, used at runtime to read the topic name from the installed (Italian) game.
local M = {}
M.hints = {}
do
  local T = M.hints
  T['Accept the job from Dhaunayne Aundae in Ashmelech.'] =
    'Accetta il lavoro di Dhaunayne Aundae ad Ashmelech.'
  T['Accept the job from Volrina Quarra in Druscashti.'] = 'Accetta il lavoro di Volrina Quarra a Druscashti.'
  T['Accept the potion for Sinyaramen from Tusamircil in Wolverine Hall, Sadrith Mora.'] =
    'Accetta da Tusamircil a Wolverine Hall, Sadrith Mora, la pozione per Sinyaramen.'
  T['Accept the task from Dhaunayne Aundae in Ashmelech (she gives you a family ring).'] =
    "Accetta l'incarico di Dhaunayne Aundae ad Ashmelech (ti dà un anello di famiglia)."
  T['Activate the A Mystical Gate.'] = 'Attiva A Mystical Gate.'
  T["Activate the Airship Captain's Journal."] = "Attiva Airship Captain's Journal."
  T["Activate the Antonius Nuncius' Desk."] = "Attiva Antonius Nuncius' Desk."
  T['Activate the Assarnibibi Shrine.'] = 'Attiva Assarnibibi Shrine.'
  T["Activate the Bag of Winds and The Greedy Man's Bag."] =
    "Attiva la Sacca dei Venti e The Greedy Man's Bag."
  T["Activate the Balyn's Cauldron."] = "Attiva Balyn's Cauldron."
  T['Activate the Beast Stone.'] = 'Attiva Beast Stone.'
  T["Activate the Beluelle's Silver bowl."] = "Attiva Beluelle's Silver bowl."
  T['Activate the Bittercup.'] = 'Attiva Bittercup.'
  T['Activate the Chest.'] = 'Attiva Chest.'
  T['Activate the Dovor Oren.'] = 'Attiva Dovor Oren.'
  T['Activate the Dwemer Junction Box.'] = 'Attiva Dwemer Junction Box.'
  T['Activate the Dwemer puzzle box.'] = 'Attiva Dwemer puzzle box.'
  T['Activate the Earth Stone.'] = 'Attiva Earth Stone.'
  T["Activate the Erna's Note to Brandr."] = "Attiva Erna's Note to Brandr."
  T['Activate the Fall of the Snow Prince.'] = 'Attiva Fall of the Snow Prince.'
  T["Activate the Galur Rithari's Papers."] = "Attiva Galur Rithari's Papers."
  T['Activate the Hanging Gardens....'] = 'Attiva Hanging Gardens....'
  T['Activate the Hollow Stalagmite.'] = 'Attiva Hollow Stalagmite.'
  T['Activate the Hollow Treestump.'] = 'Attiva Hollow Treestump.'
  T["Activate the Hrothmund's Axe."] = "Attiva Hrothmund's Axe."
  T['Activate the Ice Wall.'] = 'Attiva Ice Wall.'
  T['Activate the Letter from Rigmor to Risi.'] = 'Attiva Letter from Rigmor to Risi.'
  T['Activate the Magic Rock again to receive the blessing.'] =
    'Attiva di nuovo la Roccia Magica per ricevere la benedizione.'
  T['Activate the Magic Rock in the Maar Gan shrine.'] = 'Attiva la Roccia Magica nel santuario di Maar Gan.'
  T['Activate the Magic Rock of Maar Gan.'] = 'Attiva Magic Rock of Maar Gan.'
  T['Activate the Moon-and-Star.'] = 'Attiva Moon-and-Star.'
  T['Activate the Mount Kand Shrine.'] = 'Attiva Mount Kand Shrine.'
  T['Activate the Note to Ahnia.'] = 'Attiva Note to Ahnia.'
  T['Activate the Note to Amaya.'] = 'Attiva Note to Amaya.'
  T['Activate the Odd Rumor.'] = 'Attiva Odd Rumor.'
  T['Activate the Oddfrid White-Lip.'] = 'Attiva Oddfrid White-Lip.'
  T['Activate the Processus Vitellius.'] = 'Attiva Processus Vitellius.'
  T['Activate the Sanctus Shrine.'] = 'Attiva Sanctus Shrine.'
  T['Activate the Scroll of the Wolf Ender.'] = 'Attiva Scroll of the Wolf Ender.'
  T['Activate the Shrine of the Puzzle Canal.'] = 'Attiva Shrine of the Puzzle Canal.'
  T['Activate the Sotha Sil.'] = 'Attiva Sotha Sil.'
  T['Activate the Sovngarde, a Reexamination.'] = 'Attiva Sovngarde, a Reexamination.'
  T['Activate the Stalhrim.'] = 'Attiva Stalhrim.'
  T['Activate the Statue of Azura.'] = 'Attiva Statue of Azura.'
  T['Activate the Statue of Malacath.'] = 'Attiva Statue of Malacath.'
  T['Activate the Statue of Mehrunes Dagon again with the Rusty Dagger.'] =
    'Attiva di nuovo Statue of Mehrunes Dagon con il Pugnale Arrugginito.'
  T['Activate the Statue of Mehrunes Dagon.'] = 'Attiva Statue of Mehrunes Dagon.'
  T['Activate the Statue of Molag Bal.'] = 'Attiva Statue of Molag Bal.'
  T['Activate the Statue of Sheogorath.'] = 'Attiva Statue of Sheogorath.'
  T['Activate the Sun Stone.'] = 'Attiva Sun Stone.'
  T["Activate the The Pilgrim's Path."] = "Attiva The Pilgrim's Path."
  T['Activate the Trap Door.'] = 'Attiva Trap Door.'
  T['Activate the Tree Stone.'] = 'Attiva Tree Stone.'
  T['Activate the Water Stone.'] = 'Attiva Water Stone.'
  T['Activate the Wind Stone.'] = 'Attiva Wind Stone.'
  T['Activate the Wooden Door.'] = 'Attiva Wooden Door.'
  T['Activate the handwritten letter.'] = 'Attiva handwritten letter.'
  T['Activate the handwritten note.'] = 'Attiva handwritten note.'
  T['Activate the rebuilt Shrine of Boethiah at Khartag Point.'] =
    'Attiva il Santuario di Boethiah ricostruito a Khartag Point.'
  T['After Vivec gives you Wraithguard, an old veteran called Wulf waits in the Tower of Dusk at Ghostgate; take his lucky coin.'] =
    'Dopo che Vivec ti dà Wraithguard, un vecchio veterano chiamato Wulf ti aspetta nella Tower of Dusk a Ghostgate; prendi la sua moneta fortunata.'
  T["Agree to Fathasa Llethri's request."] = 'Accetta la richiesta di Fathasa Llethri.'
  T['Agree to escort Fonus Rathryon to Koal Cave.'] = 'Accetta di scortare Fonus Rathryon fino a Koal Cave.'
  T['Agree to escort Viatrix Petilia to Ghostgate.'] = 'Accetta di escort Viatrix Petilia fino a Ghostgate.'
  T['Agree to steal the limeware shipment for Alarvyne Indalas.'] =
    'Accetta di rubare il carico di ceramiche per Alarvyne Indalas.'
  T['Aldyne Arenim can tell you where Addhiranirr hides.'] =
    'Aldyne Arenim può dirti dove si nasconde Addhiranirr.'
  T['All seven pilgrimages are done: report to any Tribunal Temple Master (not only the quest givers; Feldrelo Sadri in Balmora is the nearest to the start) and pick the "Seven Graces" topic.'] =
    'Tutti e sette i pellegrinaggi sono fatti: fai rapporto a un qualsiasi Maestro del Tempio del Tribunale (non solo a chi dà le missioni; Feldrelo Sadri a Balmora è il più vicino all\'inizio) e scegli l\'argomento "Seven Graces".'
  T['Alternative with a good disposition: demand the gold without promising secrecy.'] =
    "Alternativa con una buona disposizione: pretendi l'oro senza promettere il silenzio."
  T["Alternative: kill Abassel and his guards, or enter Abassel's yurt in the Aidanat camp (south of Ald Velothi) and lead Madura out; the camp turns hostile."] =
    "Alternativa: uccidi Abassel e le sue guardie, oppure entra nella yurta di Abassel all'accampamento Aidanat (a sud di Ald Velothi) e porta fuori Madura; l'accampamento diventa ostile."
  T['Alternative: kill Dahleena.'] = 'Alternativa: uccidi Dahleena.'
  T['Alternative: kill Orvas Dren, then tell Duke Dren.'] =
    'Alternativa: uccidi Orvas Dren, poi avvisa il Duca Dren.'
  T['Alternative: kill Velfred.'] = 'Alternativa: uccidi Velfred.'
  T["Alternative: show Cunius the Secret Caldera Ledger (locked chest in Odral Helvi's rooms upstairs in the Governor's Hall)."] =
    'Alternativa: mostra a Cunius Secret Caldera Ledger (scrigno chiuso nelle stanze di Odral Helvi al piano di sopra della Sala del Governatore).'
  T['Alternative: shut down Sudanit Mine by killing Darns Tedalen.'] =
    'Alternativa: chiudi la Sudanit Mine uccidendo Darns Tedalen.'
  T['Alternative: tell Crassius Curio about the shipment (he will redirect it to Fort Buckmoth).'] =
    'Alternativa: parla del carico a Crassius Curio (lo dirotterà a Fort Buckmoth).'
  T["Arobar's daughter Nartise is held in the Tel Naga great hall in Sadrith Mora; free her and have her follow you."] =
    'Nartise, la figlia di Arobar, è tenuta prigioniera nella grande sala di Tel Naga a Sadrith Mora; liberala e fatti seguire.'
  T["Ask Ald'ruhn residents for 'alms for the poor' (about 10-40 gold each) until you hold 100 gold, then return to Iulus Truptor."] =
    "Chiedi agli abitanti di Ald'ruhn 'alms for the poor' (circa 10-40 d'oro ciascuno) finché non hai 100 d'oro, poi torna da Iulus Truptor."
  T["Ask Alvis Teri at the Eight Plates in Balmora for the Founder's Helm."] =
    "Chiedi a Alvis Teri all'Eight Plates di Balmora Founder's Helm."
  T["Ask Apronia Alfena about Elberoth's saber."] = 'Chiedi a Apronia Alfena della sciabola di Elberoth.'
  T["Ask Athyn Sarethi in Ald'ruhn to support revoking the Mages Guild monopoly; he will name who else might help."] =
    "Chiedi a Athyn Sarethi ad Ald'ruhn di sostenere la revoca di Mages Guild monopoly; ti dirà chi altro potrebbe aiutarti."
  T['Ask Bacola Closcius (South Wall Cornerclub, Balmora) to donate Cyrodilic brandy.'] =
    'Chiedi a Bacola Closcius (South Wall Cornerclub, Balmora) di donate Cyrodilic brandy.'
  T['Ask Banor Seran (Council Club, Balmora) to donate Cyrodilic brandy.'] =
    'Chiedi a Banor Seran (Council Club, Balmora) di donate Cyrodilic brandy.'
  T['Ask Benunius Agrudilius (Lucky Lockup, Balmora) for brandy; press him if he offers greef instead.'] =
    'Chiedi del brandy a Benunius Agrudilius (Lucky Lockup, Balmora); insisti se ti offre del greef al suo posto.'
  T["Ask Brara Morvayn in the Morvayn quarters (Redoran Council Hall, Ald'ruhn) for her vote."] =
    "Chiedi il voto a Brara Morvayn negli alloggi Morvayn (Sala del Consiglio Redoran, Ald'ruhn)."
  T['Ask Caius Cosades about Tel Fyr to get it marked on your map.'] =
    'Chiedi a Caius Cosades di Tel Fyr per farlo segnare sulla mappa.'
  T["Ask Cienne Sintieve (alchemist, Ald'ruhn) about alms for the poor."] =
    "Chiedi a Cienne Sintieve (alchimista, Ald'ruhn) di alms for the poor."
  T['Ask Dovor Oren about Soscean and take the job.'] = 'Chiedi a Dovor Oren di Soscean and take the job.'
  T['Ask Dulnea Ralaal (Eight Plates, Balmora) to donate Cyrodilic brandy.'] =
    'Chiedi a Dulnea Ralaal (Eight Plates, Balmora) di donate Cyrodilic brandy.'
  T['Ask Elam Andas in the Office of the Watch about work.'] =
    "Chiedi a Elam Andas nell'Ufficio della Guardia di work."
  T['Ask Elmussa Damori in Caldera about the Caldera mining contracts; she is the thief.'] =
    'Chiedi a Elmussa Damori a Caldera di Caldera mining contracts; è lei la ladra.'
  T['Ask Eno Hlaalu about becoming Grandmaster (needs the top rank below Grandmaster).'] =
    'Chiedi a Eno Hlaalu di becoming Grandmaster (needs the top rank below Grandmaster).'
  T['Ask Falanaamo the clothier in Caldera about a shirt and vest; he donates them.'] =
    'Chiedi a Falanaamo, il sarto di Caldera, di shirt and vest; li dona lui.'
  T['Ask Gadela Andus in the Elven Nations Cornerclub about Nads Tharen.'] =
    "Chiedi a Gadela Andus all'Elven Nations Cornerclub di Nads Tharen."
  T["Ask Garisa Llethri in Llethri Manor, Ald'ruhn, for his vote."] =
    "Chiedi il voto a Garisa Llethri a Villa Llethri, Ald'ruhn."
  T['Ask Geilir to tell your future.'] = 'Chiedi a Geilir di tell your future.'
  T['Ask Heidmir in the Skyrim Mission (Ebonheart) for alms; he gives the most.'] =
    "Chiedi l'elemosina a Heidmir alla Missione di Skyrim (Ebonheart); è quello che dà di più."
  T['Ask Helviane Desele in Suran about the debt money.'] = 'Chiedi a Helviane Desele a Suran di debt money.'
  T["Ask Hlaren Ramoran in Ramoran Manor, Ald'ruhn, for his vote."] =
    "Chiedi il voto a Hlaren Ramoran a Villa Ramoran, Ald'ruhn."
  T["Ask Huleeya to follow you to Jobasha's Rare Books."] =
    "Chiedi a Huleeya di seguirti a Jobasha's Rare Books."
  T['Ask Lalatia Varian about Skull-Crusher.'] = 'Chiedi a Lalatia Varian di Skull-Crusher.'
  T['Ask Llunela Hleran about "Dwemer Animunculi" (you must be a Master).'] =
    'Chiedi a Llunela Hleran di "Dwemer Animunculi" (devi essere Maestro).'
  T['Ask Llunela Hleran about "strong souls" to get two grand soul gems.'] =
    'Chiedi a Llunela Hleran di "strong souls" per avere due grandi gemme dell\'anima.'
  T['Ask Master Neloth in the Tel Naga upper tower (Sadrith Mora) for his vote.'] =
    'Chiedi il voto al Maestro Neloth nella torre superiore di Tel Naga (Sadrith Mora).'
  T["Ask Miner Arobar in Arobar Manor, Ald'ruhn, for his vote."] =
    "Chiedi il voto a Miner Arobar a Villa Arobar, Ald'ruhn."
  T['Ask Mirisa to follow you.'] = 'Chiedi a Mirisa di seguirti.'
  T['Ask Mistress Dratha in the Tel Mora upper tower for her vote.'] =
    'Chiedi il voto alla Signora Dratha nella torre superiore di Tel Mora.'
  T['Ask Mistress Therana in the Tel Branora upper tower for her vote.'] =
    'Chiedi il voto alla Signora Therana nella torre superiore di Tel Branora.'
  T["Ask Nar gro-Shagramph in Vivec's Hlaalo Canton for the Juicedaw Feather Ring."] =
    'Chiedi a Nar gro-Shagramph nel Cantone Hlaalo di Vivec Juicedaw Feather Ring.'
  T['Ask Nevena Ules in Ules Manor (near Suran) for her vote.'] =
    'Chiedi il voto a Nevena Ules a Villa Ules (vicino a Suran).'
  T['Ask Seler why he wants to die and talk him out of it.'] =
    'Chiedi a Seler perché vuole morire e convincilo a rinunciare.'
  T['Ask Sinnammu Mirpal in the Ahemmusa camp about arranging a meeting.'] =
    "Chiedi a Sinnammu Mirpal all'accampamento Ahemmusa di organizzare un incontro."
  T['Ask Sinnammu Mirpal to accompany you to Ald Daedroth.'] =
    'Chiedi a Sinnammu Mirpal di accompany you ad Ald Daedroth.'
  T['Ask Taros Dral about sensitive matters and offer to help; he hands over the poison.'] =
    'Chiedi a Taros Dral di sensitive matters e offriti di aiutarlo; ti consegna il veleno.'
  T['Ask Varus Vatinius (Ebonheart, Grand Council Chambers) about a duel.'] =
    'Chiedi a Varus Vatinius (Ebonheart, Camere del Gran Consiglio) di duel.'
  T['Ask Varvur Sarethi (Sarethi Guard Quarters) about the ash statue.'] =
    'Chiedi a Varvur Sarethi (alloggi delle guardie Sarethi) di ash statue.'
  T['Ask Velanda Omani in Omani Manor (Elmas island) for her vote.'] =
    'Chiedi il voto a Velanda Omani a Villa Omani (isola di Elmas).'
  T['Ask Weerhat about Ahnia.'] = 'Chiedi a Weerhat di Ahnia.'
  T['Ask Yagrum Bagarn in the Corprusarium for the Dwemer boots.'] =
    'Chiedi a Yagrum Bagarn nel Corprusarium Dwemer boots.'
  T['Ask Yngling Half-Troll in Yngling Manor (St. Olms, Vivec) for his vote; it costs gold.'] =
    "Chiedi il voto a Yngling Half-Troll a Villa Yngling (St. Olms, Vivec); costa dell'oro."
  T['Ask a Buoyant Armiger at Ghostgate about the Ghostfence interior to get a map of Red Mountain.'] =
    "Chiedi a un Buoyant Armiger a Ghostgate dell'interno del Ghostfence per avere una mappa di Red Mountain."
  T['Ask a cult priest (Fort Pelagiad, Buckmoth, Moonmoth, Ebonheart chapels) to join; it costs 50 gold (free from Ygfa once The Silver Bowl is done).'] =
    "Chiedi a un sacerdote del culto (Fort Pelagiad, Buckmoth, Moonmoth, cappelle di Ebonheart) di unirti; costa 50 d'oro (gratis con Ygfa dopo La ciotola d'argento)."
  T["Ask a slave in the Caldera Mine (southwest of Caldera) about 'smuggling raw ebony' to get leverage on Cunius (Olumba gro-Boglar in the Governor's Hall has the rumour)."] =
    "Chiedi a uno schiavo nella miniera di Caldera (a sud-ovest di Caldera) di 'smuggling raw ebony' per avere un appiglio su Cunius (Olumba gro-Boglar nella Sala del Governatore conosce la voce)."
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Baladas".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Baladas".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Brilnosu Llarys".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Brilnosu Llarys".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Dram Bero".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Dram Bero".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Galasa Uvayn".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Galasa Uvayn".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Guril Retheran".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Guril Retheran".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Idroso Vendu".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Idroso Vendu".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Ienith".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Ienith".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Larrius Varro".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Larrius Varro".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Mathyn Bemis".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Mathyn Bemis".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Mavon Drenim".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Mavon Drenim".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Mistress Therana".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Mistress Therana".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Odaishah Yasalmibaal".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Odaishah Yasalmibaal".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Sarayn Sadus".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Sarayn Sadus".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Tirer Belvayn".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Tirer Belvayn".'
  T['Ask any Morag Tong Master for the writ (Ethasi Rilvayn in Balmora, Goren Andarys in Ald\'ruhn, Dunsalipal Dun-Ahhe in Sadrith Mora or Eno Hlaalu in Vivec): topic "Toris Saren".'] =
    'Chiedi il mandato a un qualsiasi Maestro della Morag Tong (Ethasi Rilvayn a Balmora, Goren Andarys ad Ald\'ruhn, Dunsalipal Dun-Ahhe a Sadrith Mora o Eno Hlaalu a Vivec): argomento "Toris Saren".'
  T['Ask any Temple quest giver (Tholer Saryoni or Endryn Llethan in Vivec, Tuls Valen in Ald\'ruhn, Tharer Rotheloth in Molag Mar, Uvoo Llaren in Ghostgate) about the "Seven Graces", or read The Pilgrim\'s Path.'] =
    'Chiedi a uno qualsiasi di chi dà le missioni del Tempio (Tholer Saryoni o Endryn Llethan a Vivec, Tuls Valen ad Ald\'ruhn, Tharer Rotheloth a Molag Mar, Uvoo Llaren a Ghostgate) di "Seven Graces", oppure leggi Il cammino del pellegrino.'
  T['Ask someone else in Wolverine Hall (not Uleni) about a Conjuration expert, then speak to Uleni Heleran.'] =
    'Chiedi a qualcun altro a Wolverine Hall (non Uleni) di Conjuration expert, poi parla con Uleni Heleran.'
  T['Ask the colonists (Afer Flaccus, Gratian Caerellius, Garnas Uvalen) whether they will serve as guards.'] =
    'Chiedi ai coloni (Afer Flaccus, Gratian Caerellius, Garnas Uvalen) se faranno da guardie.'
  T['Ask the enchanter Miun-Gei in the Foreign Quarter waistworks about the Dark Brotherhood.'] =
    "Chiedi all'incantatore Miun-Gei nei sotterranei del Quartiere Straniero di Dark Brotherhood."
  T["At the wolf-eye door of Hrothmund's Bane, say the code word 'Ondjage' (Louis Beauchamp gives it; any other word seals the barrow)."] =
    "Alla porta a occhio di lupo di Hrothmund's Bane, pronuncia la parola d'ordine 'Ondjage' (te la dà Louis Beauchamp; qualsiasi altra parola sigilla il tumulo)."
  T['Balyn Omavel saw you; kill him in Balmora.'] = 'Balyn Omavel ti ha visto; uccidilo a Balmora.'
  T['Bring Llunela Hleran the Dwemer schematic from Mzanchend (northwest of your stronghold) and 5000 gold.'] =
    "Porta a Llunela Hleran lo schema dwemer da Mzanchend (a nord-ovest della tua stronghold) e 5000 d'oro."
  T["Bring Shashev's Key to Sirilonwe in the Vivec Guild of Mages."] =
    "Porta Shashev's Key a Sirilonwe nella Gilda dei Maghi di Vivec."
  T["Bring Volrina Quarra five extravagant sapphire amulets, two Void Salts, a Daedra's Heart, a Vampire Dust and a skull."] =
    "Porta a Volrina Quarra cinque amuleti di zaffiro stravaganti, due Void Salts, un Daedra's Heart, un Vampire Dust e un teschio."
  T["Bring a ceramic bowl (Ra'Virr in Balmora sells one) to Ajira."] =
    "Porta ceramic bowl (Ra'Virr a Balmora ne vende uno) a Ajira."
  T['Bring the Droth Dagger to Geon Auline.'] = 'Porta Droth Dagger a Geon Auline.'
  T["Bring the Rusty Dagger from Varner Hleras's corpse in Alas Ancestral Tomb to the statue in Yasammidan."] =
    'Porta il Pugnale Arrugginito dal cadavere di Varner Hleras nella Alas Ancestral Tomb alla statua di Yasammidan.'
  T["Bring the Spell Breaker from Bthuand and a Daedra's Heart to Mastrius."] =
    "Porta Spell Breaker da Bthuand e un Daedra's Heart a Mastrius."
  T['Bring the Talos conspiracy note from the shrine basement chest to General Darius.'] =
    'Porta il biglietto della cospirazione di Talos dallo scrigno nel seminterrato del santuario al Generale Darius.'
  T['Bring the construction contract from Duke Dren and two filled grand soul gems.'] =
    "Porta il contratto di costruzione del Duca Dren e due grandi gemme dell'anima piene."
  T["Bring the filled soul gem to Skink-in-Tree's-Shade."] =
    "Porta la gemma dell'anima piena a Skink-in-Tree's-Shade."
  T['Buy two slaves from Savile Imayn (2000 gold) as wives for the stronghold.'] =
    "Compra due schiave da Savile Imayn (2000 d'oro) come mogli per la roccaforte."
  T['Carnius turns on you; kill him.'] = 'Carnius ti si rivolta contro; uccidilo.'
  T["Change your mind and agree to Fathasa Llethri's request."] =
    'Cambia idea e accetta la richiesta di Fathasa Llethri.'
  T['Check in with Carnius Magius at the colony.'] = 'Passa da Carnius Magius alla colonia.'
  T['Check in with Carnius Magius for a new assignment.'] = 'Passa da Carnius Magius per un nuovo incarico.'
  T['Check in with Carnius Magius to see if he has an assignment.'] =
    'Passa da Carnius Magius per vedere se ha un incarico.'
  T['Clear the shrine of the Profane.'] = 'Ripulisci il santuario del Profano.'
  T['Climb Mount Assarnibibi and activate the shrine at the top.'] =
    'Scala il Monte Assarnibibi e attiva il santuario in cima.'
  T['Collect 100 gold from the Skyrim Mission (Bedraflod, Briring, Eiruki, Heidmir, Ingokning) and give it to Iulus Truptor.'] =
    "Raccogli 100 d'oro alla Missione di Skyrim (Bedraflod, Briring, Eiruki, Heidmir, Ingokning) e dalli a Iulus Truptor."
  T["Collect five marshmerrow (swamp plants around Balur Salvu's farm south of Pelagiad) and deliver them to Synnolian Tunifus in Ebonheart."] =
    'Raccogli cinque marshmerrow (piante palustri attorno alla fattoria di Balur Salvu a sud di Pelagiad) e consegnali a Synnolian Tunifus a Ebonheart.'
  T["Confront Cunius Pelelius in the Caldera Governor's Hall with the slave's testimony."] =
    'Affronta Cunius Pelelius nella Sala del Governatore di Caldera con la testimonianza dello schiavo.'
  T['Consult Nerile Andaren about curing Shunari, then use the cure on Shunari Eye-Fly.'] =
    'Consulta Nerile Andaren su come curare Shunari, poi usa la cura su Shunari Eye-Fly.'
  T['Continue the quest (unknown trigger: script bill_tt_bjadmund).'] =
    'Continua la missione (attivazione sconosciuta: script bill_tt_bjadmund).'
  T['Continue the quest (unknown trigger: script bill_tt_ministryheathen).'] =
    'Continua la missione (attivazione sconosciuta: script bill_tt_ministryheathen).'
  T['Continue the quest (unknown trigger: script bill_tt_mountkand03).'] =
    'Continua la missione (attivazione sconosciuta: script bill_tt_mountkand03).'
  T['Continue the quest (unknown trigger: script bill_tt_mountkand04).'] =
    'Continua la missione (attivazione sconosciuta: script bill_tt_mountkand04).'
  T['Continue the quest (unknown trigger: script bonescript).'] =
    'Continua la missione (attivazione sconosciuta: script bonescript).'
  T['Continue the quest (unknown trigger: script shrinebalur).'] =
    'Continua la missione (attivazione sconosciuta: script shrinebalur).'
  T['Continue the quest (unknown trigger: script smugdeadscript).'] =
    'Continua la missione (attivazione sconosciuta: script smugdeadscript).'
  T['Continue the quest (unknown trigger: script werechange2script).'] =
    'Continua la missione (attivazione sconosciuta: script werechange2script).'
  T['Continue the quest (unknown trigger: script weretracker2script).'] =
    'Continua la missione (attivazione sconosciuta: script weretracker2script).'
  T['Convince Canctunian Ponius at the East Empire Company in Ebonheart to buy ebony only from Hlaalu.'] =
    "Convinci Canctunian Ponius alla Compagnia dell'Impero Orientale di Ebonheart a comprare ebano solo dagli Hlaalu."
  T["Cure Assantus Hansar's common disease in the outcast Ashlander camp south of Ghostgate (Cure Common Disease potion or spell)."] =
    "Cura la malattia comune di Assantus Hansar nell'accampamento degli Ashlander emarginati a sud di Ghostgate (pozione o incantesimo Cura malattie comuni)."
  T["Cure Bulfim gra-Shugharz's Rust Chancre in the Maelkashishi shrine (the Cure Blight potion Tuls Valen gave you, or the Rilm's Gift spell)."] =
    "Cura la Rust Chancre di Bulfim gra-Shugharz nel santuario di Maelkashishi (la pozione Cura piaga che ti ha dato Tuls Valen, o l'incantesimo Dono di Rilm)."
  T["Cure Lette's swamp fever in Tel Mora (Cure Common Disease potion or spell)."] =
    'Cura la febbre di palude di Lette a Tel Mora (pozione o incantesimo Cura malattie comuni).'
  T['Cure the blighted Kwama Queen in the Gnisis lower eggmine with a Cure Blight spell or potion; do not kill her.'] =
    'Cura Kwama Queen, infetta dalla piaga, nella parte bassa della miniera di uova di Gnisis con un incantesimo o una pozione di Cura piaga; non ucciderla.'
  T['Deal with Orvas Dren at the Dren Plantation (north of Vivec) first; his two councillors follow him.'] =
    'Occupati prima di Orvas Dren alla Piantagione Dren (a nord di Vivec); i suoi due consiglieri lo seguiranno.'
  T['Deal with Orvas Dren at the Dren Plantation; Omani and Ules follow his lead.'] =
    'Occupati di Orvas Dren alla Piantagione Dren; Omani e Ules seguiranno la sua decisione.'
  T["Decide Rabinna's fate: offer to take her to the Argonian Mission, or deliver her to Vorar Helas."] =
    'Decidi il destino di Rabinna: offriti di portarla alla Missione Argoniana, oppure consegnala a Vorar Helas.'
  T['Defeat Dagoth Ur in the Facility Cavern.'] = 'Sconfiggi Dagoth Ur nella Facility Cavern.'
  T["Defeat Dagoth Ur's second form in Akulakhan's Chamber."] =
    'Sconfiggi la seconda forma di Dagoth Ur nella Camera di Akulakhan.'
  T['Defeat the aspect of Hircine you chose (Strength, Speed or Guile), then leave through the gate.'] =
    "Sconfiggi l'aspetto di Hircine che hai scelto (Forza, Velocità o Astuzia), poi esci dal cancello."
  T['Defend the Totem of Claw and Fang: Skaal hunters keep arriving at the Tombs of Skaalara; kill twelve of them.'] =
    'Difendi il Totem di Artiglio e Zanna: i cacciatori Skaal continuano ad arrivare alle Tombs of Skaalara; uccidine dodici.'
  T['Deliver five bottles of Cyrodilic brandy to Iulus Truptor at Fort Moonmoth (the donors give four; buy the fifth from a Balmora publican or alchemist).'] =
    'Consegna cinque bottiglie di brandy di Cyrodiil a Iulus Truptor a Fort Moonmoth (i donatori ne danno quattro; compra la quinta da un oste o un alchimista di Balmora).'
  T['Deliver the Cure Disease potion to Athelyn Malas in the Temple Courtyard.'] =
    'Consegna Cure Disease potion a Athelyn Malas nel cortile del Tempio.'
  T['Deliver the Cure Disease potion to Geon Auline at his house in Godsreach.'] =
    'Consegna Cure Disease potion a Geon Auline a casa sua a Godsreach.'
  T["Deliver the five raw ebony to Drinar Varyon in Ald'ruhn."] =
    "Consegna i cinque pezzi di ebano grezzo a Drinar Varyon ad Ald'ruhn."
  T['Demand satisfaction from Meril Hlaano at the Eight Plates in Balmora.'] =
    "Pretendi soddisfazione da Meril Hlaano all'Eight Plates di Balmora."
  T['Dig five corkbulb roots at the Arvel Plantation (Ascadian Isles, east of Pelagiad; some grow west of the Suran silt strider) and bring them to Synnolian Tunifus.'] =
    'Scava cinque radici di corkbulb alla Piantagione Arvel (Ascadian Isles, a est di Pelagiad; alcune crescono a ovest del silt strider di Suran) e portale a Synnolian Tunifus.'
  T["Dive in the pond and fetch Synette Jeline's ring (it is a trap, expect an ambush)."] =
    "Tuffati nello stagno e recupera l'anello di Synette Jeline (è una trappola, aspettati un agguato)."
  T['Dive to the sunken shrine of Boethiah off the coast near Hla Oad and activate the toppled head.'] =
    'Immergiti fino al santuario sommerso di Boethiah al largo della costa vicino a Hla Oad e attiva la testa rovesciata.'
  T['Do not fight back; once Seler tires, talk him out of dying (ask why, mention his wife, tell him it is not his only option).'] =
    'Non reagire; quando Seler si stanca, convincilo a non morire (chiedigli perché, nomina sua moglie, digli che non è la sua unica scelta).'
  T['Donate Dreugh wax at the shrine inside Koal Cave.'] =
    'Dona della cera di dreugh al santuario dentro Koal Cave.'
  T['Donate a Cure Common Disease potion at the Shrine of the Mask in the Gnisis temple.'] =
    'Dona una pozione Cura malattie comuni a Shrine of the Mask nel tempio di Gnisis.'
  T['Donate a Potion of Levitation (any grade) at the Shrine to Stop the Moon in Vivec.'] =
    'Dona una pozione di Levitazione (di qualsiasi qualità) a Shrine to Stop the Moon a Vivec.'
  T['Donate a soul gem (any size) at the Ghostgate shrine.'] =
    "Dona una gemma dell'anima (di qualsiasi dimensione) al santuario di Ghostgate."
  T["Duel Helseth's champion Karrod: ask King Helseth about Karrod in the Royal Palace (quest Helseth's Champion)."] =
    'Batti in duello il campione di Helseth Karrod: chiedi al Re Helseth di Karrod nel Palazzo Reale (missione Il campione di Helseth).'
  T["Elone (Arrille's Tradehouse, Seyda Neen) gives a free gift to low-level Blades members."] =
    "Elone (Arrille's Tradehouse, Seyda Neen) fa un regalo gratuito ai membri delle Lame di basso livello."
  T['Enter Bamz-Amschend and witness the scene.'] = 'Entra a Bamz-Amschend e assisti alla scena.'
  T['Enter Bamz-Amschend beneath the Plaza Brindisi Dorom and witness the scene.'] =
    'Entra a Bamz-Amschend sotto la Plaza Brindisi Dorom e assisti alla scena.'
  T['Enter Valbrandr Barrow with Ingmar and distract the draugr; let Ingmar land the blows.'] =
    'Entra nel Valbrandr Barrow con Ingmar e distrai i draugr; lascia che sia Ingmar a colpire.'
  T['Equip Scroll of the Wolf Ender.'] = 'Equipaggia Scroll of the Wolf Ender.'
  T['Equip Sovngarde, a Reexamination.'] = 'Equipaggia Sovngarde, a Reexamination.'
  T['Escort Afer Flaccus to Raven Rock.'] = 'Scorta Afer Flaccus fino a Raven Rock.'
  T['Escort Apronia Alfena to Raven Rock.'] = 'Scorta Apronia Alfena fino a Raven Rock.'
  T['Escort Assaba-Bentus.'] = 'Scorta Assaba-Bentus.'
  T['Escort Dandsa to Abernanit.'] = 'Scorta Dandsa fino ad Abernanit.'
  T['Escort Delyna Mandas to tel fyr.'] = 'Scorta Delyna Mandas fino a tel fyr.'
  T['Escort Deval Beleth to Koal Cave.'] = 'Scorta Deval Beleth fino a Koal Cave.'
  T['Escort Din to Gnisis, Temple.'] = 'Scorta Din fino a Gnisis, Temple.'
  T['Escort Drerel Indaren to Ald-ruhn.'] = 'Scorta Drerel Indaren fino ad Ald-ruhn.'
  T['Escort Edras Oril to Fields of Kummu.'] = 'Scorta Edras Oril fino ai Fields of Kummu.'
  T["Escort Falura Llervu to Zainab Camp, Ashkhan's Yurt."] =
    "Scorta Falura Llervu fino a Zainab Camp, Ashkhan's Yurt."
  T['Escort Fonus Rathryon to Koal Cave Entrance.'] = 'Scorta Fonus Rathryon fino a Koal Cave Entrance.'
  T['Escort Fonus Rathryon to the Koal Cave door before the deadline.'] =
    'Scorta Fonus Rathryon fino alla porta di Koal Cave prima della scadenza.'
  T['Escort Frelene Acques to Vivec, Hlaalu Prison Cells.'] =
    'Scorta Frelene Acques fino a Vivec, Hlaalu Prison Cells.'
  T['Escort Gidar Verothan to Raven Rock.'] = 'Scorta Gidar Verothan fino a Raven Rock.'
  T['Escort Hannat Zainsubani to Mamaea, Sanctum of Awakening.'] =
    'Scorta Hannat Zainsubani fino a Mamaea, Sanctum of Awakening.'
  T['Escort Hannat Zainsubani.'] = 'Scorta Hannat Zainsubani.'
  T["Escort Hides-His-Foot to Sterdecan's Farmhouse."] = "Scorta Hides-His-Foot fino a Sterdecan's Farmhouse."
  T["Escort Huleeya to Vivec, Jobasha's Rare Books."] = "Scorta Huleeya fino a Vivec, Jobasha's Rare Books."
  T['Escort Itermerel to Pelagiad, Halfway Tavern.'] = 'Scorta Itermerel fino a Pelagiad, Halfway Tavern.'
  T["Escort J'Saddha."] = "Scorta J'Saddha."
  T['Escort Madura Seran to Ald Velothi, Outpost.'] = 'Scorta Madura Seran fino a Ald Velothi, Outpost.'
  T['Escort Madura Seran to the Ald Velothi Outpost.'] =
    "Scorta Madura Seran fino all'Avamposto di Ald Velothi."
  T['Escort Mathis Dalobar to Maar Gan, Shrine.'] = 'Scorta Mathis Dalobar fino a Maar Gan, Shrine.'
  T['Escort Mirisa to Fort Frostmoth, Imperial Cult Shrine.'] =
    'Scorta Mirisa fino a Fort Frostmoth, Imperial Cult Shrine.'
  T['Escort Mirisa to the Imperial Cult shrine in Fort Frostmoth.'] =
    'Scorta Mirisa fino al santuario del Culto Imperiale a Fort Frostmoth.'
  T['Escort Nartise Arobar to Sadrith Mora.'] = 'Scorta Nartise Arobar fino a Sadrith Mora.'
  T['Escort Nevrasa Dralor to Fields of Kummu.'] = 'Scorta Nevrasa Dralor fino ai Fields of Kummu.'
  T['Escort Nevrasa Dralor to the Fields of Kummu shrine.'] =
    'Scorta Nevrasa Dralor fino a the Fields of Kummu shrine.'
  T['Escort Paur Maston to his partner Vanjirra in Molag Mar.'] =
    'Scorta Paur Maston fino a his partner Vanjirra in Molag Mar.'
  T['Escort Paur Maston to molag mar.'] = 'Scorta Paur Maston fino a molag mar.'
  T['Escort Pemenie to Gnaar Mok.'] = 'Scorta Pemenie fino a Gnaar Mok.'
  T['Escort Pemenie to gnaar mok.'] = 'Scorta Pemenie fino a gnaar mok.'
  T["Escort Rabinna to Vorar Helas' house in Balmora."] =
    "Scorta Rabinna fino a Vorar Helas' house in Balmora."
  T['Escort Rabinna to the Argonian Mission in Ebonheart.'] =
    'Scorta Rabinna fino a the Argonian Mission in Ebonheart.'
  T['Escort Ragash gra-Shuzgub to Gnisis, Arvs-Drelen.'] =
    'Scorta Ragash gra-Shuzgub fino a Gnisis, Arvs-Drelen.'
  T['Escort Reeh-Jah to Ebonheart, Argonian Mission.'] = 'Scorta Reeh-Jah fino a Ebonheart, Argonian Mission.'
  T['Escort Saprius Entius to Ebonheart, Hawkmoth Legion Garrison.'] =
    'Scorta Saprius Entius fino a Ebonheart, Hawkmoth Legion Garrison.'
  T['Escort Sinnammu Mirpal to the statue in the Ald Daedroth Inner Shrine.'] =
    'Scorta Sinnammu Mirpal fino alla statua nel Santuario Interno di Ald Daedroth.'
  T['Escort Skaal Hunter.'] = 'Scorta Skaal Hunter.'
  T['Escort Sondaale of Shimmerene to Telasero, Lower Level.'] =
    'Scorta Sondaale of Shimmerene fino a Telasero, Lower Level.'
  T['Escort Taren Andoren.'] = 'Scorta Taren Andoren.'
  T['Escort Tarvyn Faren to Pelagiad, Halfway Tavern.'] =
    'Scorta Tarvyn Faren fino a Pelagiad, Halfway Tavern.'
  T['Escort Tenyeminwe to Sadrith Mora.'] = 'Scorta Tenyeminwe fino a Sadrith Mora.'
  T['Escort Teres Arothan.'] = 'Scorta Teres Arothan.'
  T['Escort Teris Raledran to Vivec, Foreign Quarter Canalworks.'] =
    'Scorta Teris Raledran fino a Vivec, Foreign Quarter Canalworks.'
  T['Escort The Swimmer.'] = 'Scorta The Swimmer.'
  T['Escort Tul.'] = 'Scorta Tul.'
  T['Escort Unel Lloran.'] = 'Scorta Unel Lloran.'
  T['Escort Urvel Dulni.'] = 'Scorta Urvel Dulni.'
  T['Escort Varvur Sarethi.'] = 'Scorta Varvur Sarethi.'
  T['Escort Vedelea Othril to Odirniran.'] = 'Scorta Vedelea Othril fino a Odirniran.'
  T['Escort Vedelea Othril.'] = 'Scorta Vedelea Othril.'
  T['Escort Viatrix Petilia to the Ghostgate shrine before her deadline.'] =
    'Scorta Viatrix Petilia fino a the Ghostgate shrine before her deadline.'
  T['Escort Viatrix Petilia.'] = 'Scorta Viatrix Petilia.'
  T['Escort active_assassin_unique.'] = 'Scorta active_assassin_unique.'
  T['Escort active_bm_tracker1.'] = 'Scorta active_bm_tracker1.'
  T['Execute Bedal Alen with the royal writ (or warn him).'] =
    'Giustizia Bedal Alen con il mandato reale (o avvertilo).'
  T['Execute Forven Berano with the royal writ (or warn him).'] =
    'Giustizia Forven Berano con il mandato reale (o avvertilo).'
  T['Execute Hloggar the Bloody with the royal writ (or warn him).'] =
    'Giustizia Hloggar the Bloody con il mandato reale (o avvertilo).'
  T['Fallback: hand over only the 100 gold goal.'] = "Ripiego: consegna solo i 100 d'oro previsti."
  T['Fetch Skull-Crusher: enter Omaren Ancestral Tomb (east of Sadrith Mora), pass into the Forgotten Vaults of Anudnabia, take it from the chest over the forge, then show it to Lalatia Varian.'] =
    'Recupera Skull-Crusher: entra nella Omaren Ancestral Tomb (a est di Sadrith Mora), passa nelle Forgotten Vaults of Anudnabia, prendila dallo scrigno sopra la forgia, poi mostrala a Lalatia Varian.'
  T["Fetch the Scroll of Fiercely Roasting from Urjorad's body on a ledge in the Ashalmimilkala shrine (levitate; skip Carecalmo via the right-hand tunnel) and bring it to Lalatia Varian."] =
    'Recupera Scroll of Fiercely Roasting dal corpo di Urjorad su una sporgenza nel santuario di Ashalmimilkala (levita; evita Carecalmo dal tunnel a destra) e portalo a Lalatia Varian.'
  T['Fight Giras Indaram until he yields (the duel ends when he is beaten).'] =
    'Combatti con Giras Indaram finché non si arrende (il duello finisce quando è battuto).'
  T['Fight alongside Larienna and kill the Daedroth Hrelvesuu.'] =
    'Combatti al fianco di Larienna e uccidi il Daedroth Hrelvesuu.'
  T['Fill both grand soul gems with strong Daedra souls (Storm Atronach or better) and bring them with the construction contract.'] =
    "Riempi entrambe le grandi gemme dell'anima con anime di Daedra potenti (Atronach delle tempeste o superiore) e portale insieme al contratto di costruzione."
  T['Find Addhiranirr in the Underworks of St. Olms canton (northeast part).'] =
    'Trova Addhiranirr nei sotterranei del cantone di St. Olms (parte nord-est).'
  T['Find Addhiranirr, hiding in the Underworks of St. Olms canton, Vivec.'] =
    'Trova Addhiranirr, nascosta nei sotterranei del cantone di St. Olms, Vivec.'
  T['Find Blatta Hateria on the Ebonheart east docks and ask to go fishing; she takes you to Holamayan.'] =
    'Trova Blatta Hateria sul molo est di Ebonheart e chiedile di go fishing; ti porta a Holamayan.'
  T["Find Boethiah's sunken shrine on the sea floor west-northwest of Ashurnibibi (near Hla Oad) and activate the toppled head."] =
    'Trova il santuario sommerso di Boethiah sul fondale a ovest-nordovest di Ashurnibibi (vicino a Hla Oad) e attiva la testa rovesciata.'
  T['Find Captain Carius in the glacier maze and ask how to find your way out.'] =
    'Trova il capitano Carius nel labirinto del ghiacciaio e chiedigli come uscire.'
  T['Find Dram Bero in the Haunted Manor basement (St. Olms, Vivec) for his vote.'] =
    'Trova Dram Bero nel seminterrato della Villa Infestata (St. Olms, Vivec) per il suo voto.'
  T['Find Dram Bero in the haunted manor at the top of the St. Olms canton in Vivec and ask for his support.'] =
    'Trova Dram Bero nella villa infestata in cima al cantone di St. Olms a Vivec e chiedigli il suo sostegno.'
  T['Find Eno Romari outside the Winged Guar in Godsreach and ask about the End of Times.'] =
    'Trova Eno Romari fuori dal Winged Guar a Godsreach e chiedi di End of Times.'
  T["Find Falena Hlaren at Fara's Hole in the Wall in Sadrith Mora and ask about Hrundi."] =
    "Trova Falena Hlaren al Fara's Hole in the Wall a Sadrith Mora e chiedi di Hrundi."
  T['Find Huleeya, the Argonian in the Black Shalk Cornerclub (Foreign Quarter, Vivec).'] =
    "Trova Huleeya, l'Argoniano al Black Shalk Cornerclub (Quartiere Straniero, Vivec)."
  T["Find J'Saddha in the ruins east of Ald Velothi and ask him to follow you."] =
    "Trova J'Saddha nelle rovine a est di Ald Velothi e chiedigli di seguirti."
  T['Find Manwe in Punabi and ask about the guild dues.'] =
    'Trova Manwe a Punabi e chiedi delle quote della gilda.'
  T['Find Mathis Dalobar in Rothan Ancestral Tomb and ask him to follow you.'] =
    'Trova Mathis Dalobar nella Rothan Ancestral Tomb e chiedigli di seguirti.'
  T['Find Mehra Milo in the Library of Vivec (Hall of Wisdom).'] =
    'Trova Mehra Milo nella Biblioteca di Vivec (Sala della Saggezza).'
  T["Find Nedhelas, whose house stands just right of Caldera's south gate."] =
    'Trova Nedhelas, la cui casa si trova subito a destra della porta sud di Caldera.'
  T['Find Taren Andoren in Godsreach and follow him without being noticed.'] =
    'Trova Taren Andoren a Godsreach e seguilo senza farti notare.'
  T["Find Variner's Ghost in the Temple Sewers and hear his message (or kill the gang yourself)."] =
    "Trova Variner's Ghost nelle fogne del Tempio e ascolta il suo messaggio (o uccidi tu stesso la banda)."
  T["Find Variner's Ghost in the Temple Sewers and hear his message."] =
    "Trova Variner's Ghost nelle fogne del Tempio e ascolta il suo messaggio."
  T['Find Velfred the outlaw and make him pay House Hlaalu respect (or kill him).'] =
    'Trova Velfred il fuorilegge e fagli rendere omaggio alla Casata Hlaalu (o uccidilo).'
  T["Find and kill Dro'Sakhar in the St. Olms canals in Vivec, then collect from Lorbumol."] =
    "Trova e uccidi Dro'Sakhar nei canali di St. Olms a Vivec, poi riscuoti da Lorbumol."
  T['Find and kill the Telvanni necromancer Milyn Faram in Odirniran.'] =
    'Trova e uccidi il negromante Telvanni Milyn Faram a Odirniran.'
  T['Find and kill the bandit leader Maros Gimayn in Zainsipilu, across the Odai from the stronghold.'] =
    "Trova e uccidi il capo dei banditi Maros Gimayn a Zainsipilu, oltre l'Odai rispetto alla roccaforte."
  T['Find the Cavern of the Incarnate in the Valley of the Wind at dawn or dusk and take the Moon-and-Star.'] =
    "Trova la Caverna dell'Incarnato nella Valle del Vento all'alba o al tramonto e prendi Moon-and-Star."
  T['Find the Ilunibi caverns (Khartag Point, north end of the Gnaar Mok island) and kill Dagoth Gares in the shrine.'] =
    "Trova le caverne di Ilunibi (Khartag Point, estremità nord dell'isola di Gnaar Mok) e uccidi Dagoth Gares nel santuario."
  T['Find the vampire Marara in the Drethan Ancestral Tomb (southwest of Ald Daedroth) and talk to her about "rid me of this unlife".'] =
    'Trova la vampira Marara nella Drethan Ancestral Tomb (a sud-ovest di Ald Daedroth) e parlale di "rid me of this unlife".'
  T['Finish talking to Antonius: say you will report him (or promise to keep his secret), then see Captain Carius.'] =
    'Finisci di parlare con Antonius: digli che lo denuncerai (o prometti di mantenere il suo segreto), poi vai dal capitano Carius.'
  T['Finish the fight in Valbrandr Barrow and let Ingmar land the killing blow.'] =
    'Finisci lo scontro nel Valbrandr Barrow e lascia che sia Ingmar a dare il colpo di grazia.'
  T['Follow Hroldar out of Fort Frostmoth to the ambush spot.'] =
    "Segui Hroldar fuori da Fort Frostmoth fino al punto dell'imboscata."
  T['Free 16+ slaves, then ask Jobasha (Vivec) about "Twin Lamps" to learn the phrase.'] =
    'Libera più di 16 schiavi, poi chiedi a Jobasha (Vivec) di "Twin Lamps" per imparare la frase.'
  T['Free Dahleena, the head slave in Caldera (Slave Shack Two), with the Caldera slave key from the Mining Guard Tower.'] =
    'Libera Dahleena, lo schiavo capo di Caldera (Slave Shack Two), con la chiave degli schiavi di Caldera dalla Torre di Guardia della Miniera.'
  T['Free Delyna Mandas from her cell in Tel Fyr and ask her to follow you.'] =
    'Libera Delyna Mandas dalla sua cella a Tel Fyr e chiedile di seguirti.'
  T['Galtis Guvron attacks you in The Rat in the Pot; kill him.'] =
    'Galtis Guvron ti attacca al The Rat in the Pot; uccidilo.'
  T["Gather five muck from the muckspunge patch beside Abishpulu Shand's hut near Gnisis (West Gash), then bring it to Synnolian Tunifus in Ebonheart."] =
    'Raccogli cinque porzioni di melma dalla chiazza di muckspunge accanto alla capanna di Abishpulu Shand vicino a Gnisis (West Gash), poi portale a Synnolian Tunifus a Ebonheart.'
  T["Gather five muck from the patch beside Abishpulu Shand's hut near Gnisis and bring it to Synnolian Tunifus."] =
    'Raccogli cinque porzioni di melma dalla chiazza accanto alla capanna di Abishpulu Shand vicino a Gnisis e portale a Synnolian Tunifus.'
  T['Get A Dark Brotherhood Contract.'] = 'Ottieni A Dark Brotherhood Contract.'
  T['Get A Glowing Key.'] = 'Ottieni A Glowing Key.'
  T["Get Barilzar's Mazed Band."] = "Ottieni Barilzar's Mazed Band."
  T["Get Daedra's Heart."] = "Ottieni Daedra's Heart."
  T['Get Droth Dagger.'] = 'Ottieni Droth Dagger.'
  T['Get Gambolpuddy.'] = 'Ottieni Gambolpuddy.'
  T['Get Heart of the Spirit Bear.'] = 'Ottieni Heart of the Spirit Bear.'
  T['Get Pinetear.'] = 'Ottieni Pinetear.'
  T['Get Strange Seeds.'] = 'Ottieni Strange Seeds.'
  T["Get Suldreni Salandas' amulet and mace (Great Bazaar) and bring them to Dovor Oren."] =
    "Procurati l'amuleto e la mazza di Suldreni Salandas (Grande Bazar) e portali a Dovor Oren."
  T['Get Totem of Claw and Fang.'] = 'Ottieni Totem of Claw and Fang.'
  T['Get Waters of Life.'] = 'Ottieni Waters of Life.'
  T["Gildan (Ald'ruhn) offers a trainer tip to low-level Blades members."] =
    "Gildan (Ald'ruhn) offre un consiglio su un addestratore ai membri delle Lame di basso livello."
  T['Give Abebaal Slave Key to Eleedal-Lei (ask about "go free") (choose: "Unlock his bracers and give him the key.").'] =
    'Dai Abebaal Slave Key a Eleedal-Lei (chiedi di "go free") (scegli: "Unlock his bracers and give him the key.").'
  T["Give Adusamsi's Ring to Adusamsi Assurnarairan."] = "Dai Adusamsi's Ring a Adusamsi Assurnarairan."
  T['Give Airship Captain\'s Journal to Louis Beauchamp (choose: "I found the wreckage of the airship, crashed into the mountains on Solstheim.  Sadly, there were no survivors.  I have recovered the captain\'s journal for you.  It explains everything.").'] =
    'Dai Airship Captain\'s Journal a Louis Beauchamp (scegli: "I found the wreckage of the airship, crashed into the mountains on Solstheim.  Sadly, there were no survivors.  I have recovered the captain\'s journal for you.  It explains everything.").'
  T["Give Airship Captain's Journal to Louis Beauchamp (choose: \"I'm no courier, Mr. Beauchamp, but I think I know what happened to your airship.  I found a crash site on Solstheim and recovered the captain's journal.  It does not tell a happy tale.\")."] =
    "Dai Airship Captain's Journal a Louis Beauchamp (scegli: \"I'm no courier, Mr. Beauchamp, but I think I know what happened to your airship.  I found a crash site on Solstheim and recovered the captain's journal.  It does not tell a happy tale.\")."
  T['Give Ajira\'s Mushroom Report and Ajira\'s Flower Report to Ajira (ask about "stolen reports") (choose: "Yes, here they are.").'] =
    'Dai Ajira\'s Mushroom Report e Ajira\'s Flower Report a Ajira (chiedi di "stolen reports") (scegli: "Yes, here they are.").'
  T['Give Amulet of Ashamanu to Urshamusa Rapli (ask about "Amulet of Ashamanu").'] =
    'Dai Amulet of Ashamanu a Urshamusa Rapli (chiedi di "Amulet of Ashamanu").'
  T['Give Amulet of Flesh Made Whole to Dratha (ask about "Flesh Made Whole") (choose: "Yes, here it is.").'] =
    'Dai Amulet of Flesh Made Whole a Dratha (chiedi di "Flesh Made Whole") (scegli: "Yes, here it is.").'
  T["Give Amulet of Infectious Charm and Airship Captain's Journal to Louis Beauchamp (choose: \"I found the wreckage of the airship, but there were no survivors. I have recovered the captain's journal, which explains everything. I've recovered the Amulet of Infectious Charm as well.\")."] =
    "Dai Amulet of Infectious Charm e Airship Captain's Journal a Louis Beauchamp (scegli: \"I found the wreckage of the airship, but there were no survivors. I have recovered the captain's journal, which explains everything. I've recovered the Amulet of Infectious Charm as well.\")."
  T['Give Amulet of Infectious Charm to Louis Beauchamp (choose: "I explored Hrothmund\'s Barrow and found the Amulet of Infectious Charm.  I still don\'t have any evidence showing what happened to the airship, though.").'] =
    'Dai Amulet of Infectious Charm a Louis Beauchamp (scegli: "I explored Hrothmund\'s Barrow and found the Amulet of Infectious Charm.  I still don\'t have any evidence showing what happened to the airship, though.").'
  T['Give Amulet of Infectious Charm to Louis Beauchamp (choose: "I have recovered the Amulet of Infectious Charm from Hrothmund\'s Barrow.").'] =
    'Dai Amulet of Infectious Charm a Louis Beauchamp (scegli: "I have recovered the Amulet of Infectious Charm from Hrothmund\'s Barrow.").'
  T['Give Amulet of Sanguine Glib Speech to Eno Hlaalu (ask about "Sanguine Glib Speech") (choose: "Yes, here it is").'] =
    'Dai Amulet of Sanguine Glib Speech a Eno Hlaalu (chiedi di "Sanguine Glib Speech") (scegli: "Yes, here it is").'
  T['Give Amulet of Sanguine Nimble Armor to Eno Hlaalu (ask about "Sanguine Nimble Armor") (choose: "Yes, here it is").'] =
    'Dai Amulet of Sanguine Nimble Armor a Eno Hlaalu (chiedi di "Sanguine Nimble Armor") (scegli: "Yes, here it is").'
  T['Give Anarenen\'s Devil Tanto to Aengoth the Jeweler (ask about "Anareren\'s Devil Tanto") (choose: "No > Yes, here it is").'] =
    'Dai Anarenen\'s Devil Tanto a Aengoth the Jeweler (chiedi di "Anareren\'s Devil Tanto") (scegli: "No > Yes, here it is").'
  T['Give Anarenen\'s Devil Tanto to Aengoth the Jeweler (ask about "Anareren\'s Devil Tanto") (choose: "Yes, there was a guard > Yes, here it is").'] =
    'Dai Anarenen\'s Devil Tanto a Aengoth the Jeweler (chiedi di "Anareren\'s Devil Tanto") (scegli: "Yes, there was a guard > Yes, here it is").'
  T['Give Antecedants of Dwemer Law to Baladas Demnevanni (ask about "Antecedents of Dwemer Law") (choose: "Yes, here it is.").'] =
    'Dai Antecedants of Dwemer Law a Baladas Demnevanni (chiedi di "Antecedents of Dwemer Law") (scegli: "Yes, here it is.").'
  T['Give Ascadian Isles Land Deed to Odral Helvi (ask about "erroneous documents") (choose: "Yes, I have.").'] =
    'Dai Ascadian Isles Land Deed a Odral Helvi (chiedi di "erroneous documents") (scegli: "Yes, I have.").'
  T['Give Ashland Hymns to Hassour Zainsubani (ask about "thoughtful gift").'] =
    'Dai Ashland Hymns a Hassour Zainsubani (chiedi di "thoughtful gift").'
  T['Give Augustus\' Amulet to Satyana (choose: "Give her the amulet.").'] =
    'Dai Augustus\' Amulet a Satyana (scegli: "Give her the amulet.").'
  T['Give Auriel\'s Bow to Therana (ask about "Ash Yams") (choose: "Give her Auriel\'s bow. > No.").'] =
    'Dai Auriel\'s Bow a Therana (chiedi di "Ash Yams") (scegli: "Give her Auriel\'s bow. > No.").'
  T['Give Auriel\'s Bow to Therana (ask about "Ash Yams") (choose: "Give her Auriel\'s bow. > Yes.").'] =
    'Dai Auriel\'s Bow a Therana (chiedi di "Ash Yams") (scegli: "Give her Auriel\'s bow. > Yes.").'
  T['Give Bargain Restore Health to Chaplain Ogrul.'] = 'Dai Bargain Restore Health a Chaplain Ogrul.'
  T['Give Barilzar\'s Mazed Band to Almalexia (ask about "Barilzar\'s Mazed Band") (choose: "It is my pleasure to serve you.").'] =
    'Dai Barilzar\'s Mazed Band a Almalexia (chiedi di "Barilzar\'s Mazed Band") (scegli: "It is my pleasure to serve you.").'
  T['Give Barilzar\'s Mazed Band to Almalexia (ask about "Barilzar\'s Mazed Band") (choose: "Why did you want this ring?").'] =
    'Dai Barilzar\'s Mazed Band a Almalexia (chiedi di "Barilzar\'s Mazed Band") (scegli: "Why did you want this ring?").'
  T['Give Belt of Sanguine Balanced Armor to Eno Hlaalu (ask about "Sanguine Balanced Armor") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Balanced Armor a Eno Hlaalu (chiedi di "Sanguine Balanced Armor") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Deep Biting to Eno Hlaalu (ask about "Sanguine Deep Biting") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Deep Biting a Eno Hlaalu (chiedi di "Sanguine Deep Biting") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Denial to Eno Hlaalu (ask about "Sanguine Denial") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Denial a Eno Hlaalu (chiedi di "Sanguine Denial") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Fleetness to Eno Hlaalu (ask about "Sanguine Fleetness") (choose: "Here it is").'] =
    'Dai Belt of Sanguine Fleetness a Eno Hlaalu (chiedi di "Sanguine Fleetness") (scegli: "Here it is").'
  T['Give Belt of Sanguine Hewing to Eno Hlaalu (ask about "Sanguine Hewing") (choose: "Here it is").'] =
    'Dai Belt of Sanguine Hewing a Eno Hlaalu (chiedi di "Sanguine Hewing") (scegli: "Here it is").'
  T['Give Belt of Sanguine Impaling Thrus to Eno Hlaalu (ask about "Sanguine Impaling Thrust") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Impaling Thrus a Eno Hlaalu (chiedi di "Sanguine Impaling Thrust") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Martial Craft to Eno Hlaalu (ask about "Sanguine Martial Craft") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Martial Craft a Eno Hlaalu (chiedi di "Sanguine Martial Craft") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Smiting to Eno Hlaalu (ask about "Sanguine Smiting") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Smiting a Eno Hlaalu (chiedi di "Sanguine Smiting") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Stolid Armor to Eno Hlaalu (ask about "Sanguine Stolid Armor") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Stolid Armor a Eno Hlaalu (chiedi di "Sanguine Stolid Armor") (scegli: "Yes, here it is").'
  T['Give Belt of Sanguine Sureflight to Eno Hlaalu (ask about "Sanguine Sureflight") (choose: "Yes, here it is").'] =
    'Dai Belt of Sanguine Sureflight a Eno Hlaalu (chiedi di "Sanguine Sureflight") (scegli: "Yes, here it is").'
  T['Give Beluelle\'s Silver bowl to Piernette Beluelle (ask about "missing silver bowl") (choose: "I found your silver bowl. > I was expecting a reward. > Yes, of course. Here\'s the bowl.").'] =
    'Dai Beluelle\'s Silver bowl a Piernette Beluelle (chiedi di "missing silver bowl") (scegli: "I found your silver bowl. > I was expecting a reward. > Yes, of course. Here\'s the bowl.").'
  T['Give Beluelle\'s Silver bowl to Piernette Beluelle (ask about "missing silver bowl") (choose: "I found your silver bowl. > Yes, of course. Here\'s the bowl.").'] =
    'Dai Beluelle\'s Silver bowl a Piernette Beluelle (chiedi di "missing silver bowl") (scegli: "I found your silver bowl. > Yes, of course. Here\'s the bowl.").'
  T['Give Bittercup to Eydis Fire-Eye (ask about "Bitter Cup") (choose: "Give her the cup").'] =
    'Dai Bittercup a Eydis Fire-Eye (chiedi di "Bitter Cup") (scegli: "Give her the cup").'
  T['Give Bittergreen Petals to Unel Lloran (ask about "roots").'] =
    'Dai Bittergreen Petals a Unel Lloran (chiedi di "roots").'
  T['Give Black Jinx to Raven Omayn (ask about "Black Jinx") (choose: "Yes, here it is.").'] =
    'Dai Black Jinx a Raven Omayn (chiedi di "Black Jinx") (scegli: "Yes, here it is.").'
  T['Give Blood of the Quarra Masters to Raven Omayn (ask about "Quarra Blood Potion").'] =
    'Dai Blood of the Quarra Masters a Raven Omayn (chiedi di "Quarra Blood Potion").'
  T['Give Blood of the Quarra Masters to Raxle Berne (ask about "Quarra Blood Potion").'] =
    'Dai Blood of the Quarra Masters a Raxle Berne (chiedi di "Quarra Blood Potion").'
  T['Give Boethiah\'s Pillow Book to Aengoth the Jeweler (ask about "Boethiah\'s Pillow Book") (choose: "I found it in Arobar Manor > Give him the book").'] =
    'Dai Boethiah\'s Pillow Book a Aengoth the Jeweler (chiedi di "Boethiah\'s Pillow Book") (scegli: "I found it in Arobar Manor > Give him the book").'
  T['Give Boethiah\'s Pillow Book to Aengoth the Jeweler (ask about "Boethiah\'s Pillow Book") (choose: "Yes, here it is").'] =
    'Dai Boethiah\'s Pillow Book a Aengoth the Jeweler (chiedi di "Boethiah\'s Pillow Book") (scegli: "Yes, here it is").'
  T['Give Bolt of Cloth and Silverware Pitcher to Detritus Caria (ask about "my collection") (choose: "Yes, here you are.").'] =
    'Dai Bolt of Cloth e Silverware Pitcher a Detritus Caria (chiedi di "my collection") (scegli: "Yes, here you are.").'
  T['Give Brallion\'s Exquisite Ring to Ilmeni Dren (ask about "Brallion\'s Ring") (choose: "The ring is for you. > In the name of the Bal Molagmer, I return this to you.").'] =
    'Dai Brallion\'s Exquisite Ring a Ilmeni Dren (chiedi di "Brallion\'s Ring") (scegli: "The ring is for you. > In the name of the Bal Molagmer, I return this to you.").'
  T['Give Brief History of the Empire v 1, Brief History of the Empire v 2, Brief History of the Empire v 3 (+1 more) to Vala Catraso (ask about "history books") (choose: "Yes, here they are").'] =
    'Dai Brief History of the Empire v 1, Brief History of the Empire v 2, Brief History of the Empire v 3 (+1 altro) a Vala Catraso (chiedi di "history books") (scegli: "Yes, here they are").'
  T['Give Chapel Limeware Bowl to Kaye (choose: "Yes, I have the bowl right here.").'] =
    'Dai Chapel Limeware Bowl a Kaye (scegli: "Yes, I have the bowl right here.").'
  T['Give Chimarvamidium to Edwinna Elbert (ask about "Chimarvamidium") (choose: "Give her the book.").'] =
    'Dai Chimarvamidium a Edwinna Elbert (chiedi di "Chimarvamidium") (scegli: "Give her the book.").'
  T['Give Chronicles of Nchuleft to Baladas Demnevanni (ask about "Chronicles of Nchuleft") (choose: "Yes, here it is").'] =
    'Dai Chronicles of Nchuleft a Baladas Demnevanni (chiedi di "Chronicles of Nchuleft") (scegli: "Yes, here it is").'
  T['Give Chronicles of Nchuleft to Edwinna Elbert (ask about "Chronicles of Nchuleft") (choose: "Give her the book.").'] =
    'Dai Chronicles of Nchuleft a Edwinna Elbert (chiedi di "Chronicles of Nchuleft") (scegli: "Give her the book.").'
  T['Give Chrysamere to Varus Vantinius (ask about "Chrysamere") (choose: "Give him Chrysamere.").'] =
    'Dai Chrysamere a Varus Vantinius (chiedi di "Chrysamere") (scegli: "Give him Chrysamere.").'
  T['Give Cleaver of St. Felms to Uvoo Llaren (ask about "Cleaver of St. Felms") (choose: "Give her the Cleaver.").'] =
    'Dai Cleaver of St. Felms a Uvoo Llaren (chiedi di "Cleaver of St. Felms") (scegli: "Give her the Cleaver.").'
  T['Give Client List to Bolrin (ask about "information gathering").'] =
    'Dai Client List a Bolrin (chiedi di "information gathering").'
  T['Give Cloudcleaver to Hlormar Wine-Sot (ask about "Cloudcleaver") (choose: "Here\'s your axe, Hlormar.").'] =
    'Dai Cloudcleaver a Hlormar Wine-Sot (chiedi di "Cloudcleaver") (scegli: "Here\'s your axe, Hlormar.").'
  T['Give Coda Flower to Ahnassi (ask about "share a gift").'] =
    'Dai Coda Flower a Ahnassi (chiedi di "share a gift").'
  T['Give Common Shirt to Iulus Truptor (choose: "Yes, I have the shirt and vest for you.").'] =
    'Dai Common Shirt a Iulus Truptor (scegli: "Yes, I have the shirt and vest for you.").'
  T['Give Confessions of a Skooma-Eater to J\'Dhannar (ask about "cure skooma addict").'] =
    'Dai Confessions of a Skooma-Eater a J\'Dhannar (chiedi di "cure skooma addict").'
  T['Give Construction Contract and Rethan Manor Land Deed to Dondos Driler (ask about "stronghold") (choose: "Yes, here it is.").'] =
    'Dai Construction Contract e Rethan Manor Land Deed a Dondos Driler (chiedi di "stronghold") (scegli: "Yes, here it is.").'
  T['Give Crosier of St. Llothis to Uvoo Llaren (ask about "Crosier of St. Llothis") (choose: "Yes, here it is.").'] =
    'Dai Crosier of St. Llothis a Uvoo Llaren (chiedi di "Crosier of St. Llothis") (scegli: "Yes, here it is.").'
  T['Give Cyrodiilic Brandy to Iulus Truptor (choose: "Yes, I have the Cyrodilic brandy for you.").'] =
    'Dai Cyrodiilic Brandy a Iulus Truptor (scegli: "Yes, I have the Cyrodilic brandy for you.").'
  T['Give Daedra Skin to Aryon (ask about "Daedra Skin") (choose: "Yes, here it is.").'] =
    'Dai Daedra Skin a Aryon (chiedi di "Daedra Skin") (scegli: "Yes, here it is.").'
  T['Give Daedric Wakizashi to Edryno Arethi (ask about "Prelude") (choose: "Give her the Wakizashi.").'] =
    'Dai Daedric Wakizashi a Edryno Arethi (chiedi di "Prelude") (scegli: "Give her the Wakizashi.").'
  T['Give Danar\'s Ring to Moroni Uvelas (ask about "gone missing").'] =
    'Dai Danar\'s Ring a Moroni Uvelas (chiedi di "gone missing").'
  T['Give Dart of Judgment to Aengoth the Jeweler (ask about "Darts of Judgement") (choose: "Give him the darts").'] =
    'Dai Dart of Judgment a Aengoth the Jeweler (chiedi di "Darts of Judgement") (scegli: "Give him the darts").'
  T['Give Deed to Indrele\'s House to Indrele Rathryon (ask about "forged land deed") (choose: "Give her the land deed > I stole it.").'] =
    'Dai Deed to Indrele\'s House a Indrele Rathryon (chiedi di "forged land deed") (scegli: "Give her the land deed > I stole it.").'
  T['Give Deed to Indrele\'s House to Indrele Rathryon (ask about "forged land deed") (choose: "Give her the land deed > This deed belongs in your hands.").'] =
    'Dai Deed to Indrele\'s House a Indrele Rathryon (chiedi di "forged land deed") (scegli: "Give her the land deed > This deed belongs in your hands.").'
  T['Give Delyna\'s Locket to Arethan Mandas (ask about "Delyna Mandas") (choose: "Your daughter is safe. Take her locket.").'] =
    'Dai Delyna\'s Locket a Arethan Mandas (chiedi di "Delyna Mandas") (scegli: "Your daughter is safe. Take her locket.").'
  T['Give Designer Shoes to Llether Vari (ask about "work").'] =
    'Dai Designer Shoes a Llether Vari (chiedi di "work").'
  T['Give Diamond to Sugar-Lips Habasi (ask about "diamond") (choose: "Yes, here it is.").'] =
    'Dai Diamond a Sugar-Lips Habasi (chiedi di "diamond") (scegli: "Yes, here it is.").'
  T['Give Drinar Varyon\'s Dwemer Tube to Imsin the Dreamer (ask about "Drinar Varyon") (choose: "Yes, here it is.").'] =
    'Dai Drinar Varyon\'s Dwemer Tube a Imsin the Dreamer (chiedi di "Drinar Varyon") (scegli: "Yes, here it is.").'
  T['Give Drinar Varyon\'s Dwemer Tube to Imsin the Dreamer (ask about "Vorar Helas") (choose: "Yes, here it is.").'] =
    'Dai Drinar Varyon\'s Dwemer Tube a Imsin the Dreamer (chiedi di "Vorar Helas") (scegli: "Yes, here it is.").'
  T['Give Droth Dagger to Geon Auline (ask about "Droth Dagger").'] =
    'Dai Droth Dagger a Geon Auline (chiedi di "Droth Dagger").'
  T['Give Dwemer Airship Plans to Edwinna Elbert (ask about "Bethamez") (choose: "Yes, here they are.").'] =
    'Dai Dwemer Airship Plans a Edwinna Elbert (chiedi di "Bethamez") (scegli: "Yes, here they are.").'
  T['Give Dwemer Battle Shield to a Smith (nearest) (ask about "Dwemer Battle Shield").'] =
    'Dai Dwemer Battle Shield a un fabbro (il più vicino) (chiedi di "Dwemer Battle Shield").'
  T['Give Dwemer Coherer to Divayth Fyr (ask about "Dwemer piece") (choose: "Offer the Dwemer artifact as a gift.").'] =
    'Dai Dwemer Coherer a Divayth Fyr (chiedi di "Dwemer piece") (scegli: "Offer the Dwemer artifact as a gift.").'
  T['Give Dwemer Coherer to Divayth Fyr (choose: "Offer the Dwemer artifact as a gift.").'] =
    'Dai Dwemer Coherer a Divayth Fyr (scegli: "Offer the Dwemer artifact as a gift.").'
  T['Give Dwemer Scarab Plans to Edwinna Elbert (ask about "blueprints") (choose: "Give her the plans.").'] =
    'Dai Dwemer Scarab Plans a Edwinna Elbert (chiedi di "blueprints") (scegli: "Give her the plans.").'
  T['Give Dwemer Scarab Schematics to Mallam Ryon (ask about "Nchuleft") (choose: "Yes, here they are.").'] =
    'Dai Dwemer Scarab Schematics a Mallam Ryon (chiedi di "Nchuleft") (scegli: "Yes, here they are.").'
  T['Give Dwemer Tube to Edwinna Elbert (ask about "Dwemer Tube") (choose: "Give her the Dwemer Tube.").'] =
    'Dai Dwemer Tube a Edwinna Elbert (chiedi di "Dwemer Tube") (scegli: "Give her the Dwemer Tube.").'
  T['Give Dwemer Tube, Ornate Dwemer Bowl and Ornate Dwemer Goblet to Sugar-Lips Habasi (ask about "Dwemer artifacts") (choose: "Yes, here they are").'] =
    'Dai Dwemer Tube, Ornate Dwemer Bowl e Ornate Dwemer Goblet a Sugar-Lips Habasi (chiedi di "Dwemer artifacts") (scegli: "Yes, here they are").'
  T['Give Dwemer puzzle box to Hasphat Antabolis (ask about "Favor").'] =
    'Dai Dwemer puzzle box a Hasphat Antabolis (chiedi di "Favor").'
  T['Give Elanande\'s War Axe and Elanande\'s Robe to Felvan Ienith (ask about "Elanande").'] =
    'Dai Elanande\'s War Axe e Elanande\'s Robe a Felvan Ienith (chiedi di "Elanande").'
  T['Give Engraved Ring of Healing to Fargoth (ask about "ring") (choose: "Yes, I found it! Here take it.").'] =
    'Dai Engraved Ring of Healing a Fargoth (chiedi di "ring") (scegli: "Yes, I found it! Here take it.").'
  T['Give Erna the Quiet\'s Ring to Kjolver (ask about "dark business") (choose: "Yes, Kjolver.  Here is Erna\'s ring.  Your husband\'s mistress lies dead by my hand.").'] =
    'Dai Erna the Quiet\'s Ring a Kjolver (chiedi di "dark business") (scegli: "Yes, Kjolver.  Here is Erna\'s ring.  Your husband\'s mistress lies dead by my hand.").'
  T['Give Expensive Amulet and Expensive Ring to Aeta Wave-Breaker (ask about "family heirlooms").'] =
    'Dai Expensive Amulet e Expensive Ring a Aeta Wave-Breaker (chiedi di "family heirlooms").'
  T['Give Exquisite Shirt to Bivale Teneran (ask about "Rasha\'s shirts").'] =
    'Dai Exquisite Shirt a Bivale Teneran (chiedi di "Rasha\'s shirts").'
  T['Give Exquisite Shoes to Kaushad (ask about "exquisite shoes").'] =
    'Dai Exquisite Shoes a Kaushad (chiedi di "exquisite shoes").'
  T['Give Fall of the Snow Prince to Athellor (choose: "Yes, I found an ancient set of armor and a spear, in the Jolgeirr Barrow.  There was a book, as well -- \'The Fall of the Snow Prince.\'  The description of the title character is rather interesting.").'] =
    'Dai Fall of the Snow Prince a Athellor (scegli: "Yes, I found an ancient set of armor and a spear, in the Jolgeirr Barrow.  There was a book, as well -- \'The Fall of the Snow Prince.\'  The description of the title character is rather interesting.").'
  T['Give Felen\'s Ebony Staff to Big Helende (ask about "Felen Maryon\'s staff") (choose: "Sell the thing.").'] =
    'Dai Felen\'s Ebony Staff a Big Helende (chiedi di "Felen Maryon\'s staff") (scegli: "Sell the thing.").'
  T['Give Firejade Amulet to Bevene Releth (ask about "work").'] =
    'Dai Firejade Amulet a Bevene Releth (chiedi di "work").'
  T['Give Flamemirror Robe to Ahnassi (ask about "share a gift") (choose: "Give Ahnassi the robe as a gift.").'] =
    'Dai Flamemirror Robe a Ahnassi (chiedi di "share a gift") (scegli: "Give Ahnassi the robe as a gift.").'
  T['Give Fork, Knife, Spoon (+2 more) to Detritus Caria (ask about "my collection") (choose: "Yes, here they are.").'] =
    'Dai Fork, Knife, Spoon (+altri 2) a Detritus Caria (chiedi di "my collection") (scegli: "Yes, here they are.").'
  T['Give Galsa Gindu the construction contract from Duke Vedam Dren and 5000 gold.'] =
    "Dai a Galsa Gindu il contratto di costruzione del Duca Vedam Dren e 5000 d'oro."
  T['Give Galur Rithari\'s Papers to Skink-in-Tree\'s-Shade (ask about "Galur Rithari\'s papers") (choose: "Yes, here they are.").'] =
    'Dai Galur Rithari\'s Papers a Skink-in-Tree\'s-Shade (chiedi di "Galur Rithari\'s papers") (scegli: "Yes, here they are.").'
  T['Give Girith\'s Guar Hide to Athanden Girith (ask about "Girith\'s guar hides").'] =
    'Dai Girith\'s Guar Hide a Athanden Girith (chiedi di "Girith\'s guar hides").'
  T['Give Glass Ring and Ebony Ring to Daynes Redothril (ask about "work").'] =
    'Dai Glass Ring e Ebony Ring a Daynes Redothril (chiedi di "work").'
  T['Give Glove of Sanguine Horny Fist to Eno Hlaalu (ask about "Sanguine Horny Fist") (choose: "Yes, here it is").'] =
    'Dai Glove of Sanguine Horny Fist a Eno Hlaalu (chiedi di "Sanguine Horny Fist") (scegli: "Yes, here it is").'
  T['Give Glove of Sanguine Safekeeping to Eno Hlaalu (ask about "Sanguine Safekeeping") (choose: "Yes, here it is").'] =
    'Dai Glove of Sanguine Safekeeping a Eno Hlaalu (chiedi di "Sanguine Safekeeping") (scegli: "Yes, here it is").'
  T['Give Glove of Sanguine Swiftblade to Eno Hlaalu (ask about "Sanguine Swiftblade") (choose: "Here it is").'] =
    'Dai Glove of Sanguine Swiftblade a Eno Hlaalu (chiedi di "Sanguine Swiftblade") (scegli: "Here it is").'
  T['Give Gold Kanet, Stoneflower Petals, Willow Anther (+1 more) to Ajira (ask about "flowers") (choose: "Yes, here they are.").'] =
    'Dai Gold Kanet, Stoneflower Petals, Willow Anther (+1 altro) a Ajira (chiedi di "flowers") (scegli: "Yes, here they are.").'
  T['Give Gold and Boethiah\'s Glory to Duma gro-Lag (ask about "sculptor").'] =
    'Dai dell\'oro e Boethiah\'s Glory a Duma gro-Lag (chiedi di "sculptor").'
  T['Give Gold to Abassel Asserbassalit (ask about "Madura Seran") (choose: "Pay 500 drakes.").'] =
    'Dai dell\'oro a Abassel Asserbassalit (chiedi di "Madura Seran") (scegli: "Pay 500 drakes.").'
  T['Give Gold to Arielle Phiencel (ask about "Staff of the Silver Dawn") (choose: "Give her 300 drakes.").'] =
    'Dai dell\'oro a Arielle Phiencel (chiedi di "Staff of the Silver Dawn") (scegli: "Give her 300 drakes.").'
  T['Give Gold to Brallion (ask about "Brallion\'s Ring") (choose: "Hmm. 500 and you have a deal. > Done.").'] =
    'Dai dell\'oro a Brallion (chiedi di "Brallion\'s Ring") (scegli: "Hmm. 500 and you have a deal. > Done.").'
  T['Give Gold to Brallion (ask about "Brallion\'s Ring") (choose: "Hmm. 500 and you have a deal.").'] =
    'Dai dell\'oro a Brallion (chiedi di "Brallion\'s Ring") (scegli: "Hmm. 500 and you have a deal.").'
  T['Give Gold to Calvus Horatius (ask about "available for hire") (choose: "Sounds good. Here\'s your 250 gold.").'] =
    'Dai dell\'oro a Calvus Horatius (chiedi di "available for hire") (scegli: "Sounds good. Here\'s your 250 gold.").'
  T['Give Gold to Crassius Curio (ask about "Hlaalu Hortator") (choose: "Tell your story and ask to be confirmed as Hortator. > Continue > Will you take 500 drakes instead?").'] =
    'Dai dell\'oro a Crassius Curio (chiedi di "Hlaalu Hortator") (scegli: "Tell your story and ask to be confirmed as Hortator. > Continue > Will you take 500 drakes instead?").'
  T['Give Gold to Crassius Curio (ask about "Hlaalu Hortator") (choose: "Tell your story and ask to be confirmed as Hortator. > Give Curio 1000 drakes.").'] =
    'Dai dell\'oro a Crassius Curio (chiedi di "Hlaalu Hortator") (scegli: "Tell your story and ask to be confirmed as Hortator. > Give Curio 1000 drakes.").'
  T['Give Gold to Drathas Nerus (ask about "owe me money") (choose: "Could you lower his ransom at all? > Okay, here\'s the money.").'] =
    'Dai dell\'oro a Drathas Nerus (chiedi di "owe me money") (scegli: "Could you lower his ransom at all? > Okay, here\'s the money.").'
  T['Give Gold to Drathas Nerus (ask about "owe me money") (choose: "Hold on, I can pay his ransom.").'] =
    'Dai dell\'oro a Drathas Nerus (chiedi di "owe me money") (scegli: "Hold on, I can pay his ransom.").'
  T['Give Gold to Drathas Nerus (ask about "owe me money") (choose: "Okay, here\'s the money.").'] =
    'Dai dell\'oro a Drathas Nerus (chiedi di "owe me money") (scegli: "Okay, here\'s the money.").'
  T['Give Gold to Edryno Arethi (ask about "Murudius Flaeus") (choose: "Yes, here it is.").'] =
    'Dai dell\'oro a Edryno Arethi (chiedi di "Murudius Flaeus") (scegli: "Yes, here it is.").'
  T['Give Gold to Ethes Evos (ask about "Antecedents of Dwemer Law") (choose: "I agree. Here\'s 300 drakes.").'] =
    'Dai dell\'oro a Ethes Evos (chiedi di "Antecedents of Dwemer Law") (scegli: "I agree. Here\'s 300 drakes.").'
  T['Give Gold to Eydis Fire-Eye (ask about "debt money") (choose: "Yes, here it is").'] =
    'Dai dell\'oro a Eydis Fire-Eye (chiedi di "debt money") (scegli: "Yes, here it is").'
  T['Give Gold to Fevyn Ralen (ask about "debt to pay") (choose: "I\'ll pay the debt for him.").'] =
    'Dai dell\'oro a Fevyn Ralen (chiedi di "debt to pay") (scegli: "I\'ll pay the debt for him.").'
  T['Give Gold to Fevyn Ralen (ask about "debt to pay").'] =
    'Dai dell\'oro a Fevyn Ralen (chiedi di "debt to pay").'
  T['Give Gold to Holmar (ask about "back for another round") (choose: "Hello Holmar, can I buy you some drinks?").'] =
    'Dai dell\'oro a Holmar (chiedi di "back for another round") (scegli: "Hello Holmar, can I buy you some drinks?").'
  T['Give Gold to Hrisskar Flat-Foot (ask about "Fargoth\'s hiding place").'] =
    'Dai dell\'oro a Hrisskar Flat-Foot (chiedi di "Fargoth\'s hiding place").'
  T['Give Gold to Iulus Truptor (choose: "I have DOUBLED our goal!").'] =
    'Dai dell\'oro a Iulus Truptor (scegli: "I have DOUBLED our goal!").'
  T['Give Gold to Iulus Truptor (choose: "Yes, I have the generous pledge.").'] =
    'Dai dell\'oro a Iulus Truptor (scegli: "Yes, I have the generous pledge.").'
  T['Give Gold to Iulus Truptor (choose: "Yes, I\'ve reached our goal.").'] =
    'Dai dell\'oro a Iulus Truptor (scegli: "Yes, I\'ve reached our goal.").'
  T['Give Gold to Lorbumol gro-Aglakh (ask about "debt money") (choose: "Yes, here it is").'] =
    'Dai dell\'oro a Lorbumol gro-Aglakh (chiedi di "debt money") (scegli: "Yes, here it is").'
  T['Give Gold to Manat Shimmabadas (ask about "Beden Giladren") (choose: "Yes.").'] =
    'Dai dell\'oro a Manat Shimmabadas (chiedi di "Beden Giladren") (scegli: "Yes.").'
  T['Give Gold to Nels Llendo (ask about "proposition") (choose: "Fine. Take my money, brigand.").'] =
    'Dai dell\'oro a Nels Llendo (chiedi di "proposition") (scegli: "Fine. Take my money, brigand.").'
  T['Give Gold to Nileno Dorvayn (ask about "Hlaalu councilors") (choose: "Bribe her 50 drakes.").'] =
    'Dai dell\'oro a Nileno Dorvayn (chiedi di "Hlaalu councilors") (scegli: "Bribe her 50 drakes.").'
  T['Give Gold to Odral Helvi (ask about "rent and taxes") (choose: "Yes, here it is.").'] =
    'Dai dell\'oro a Odral Helvi (chiedi di "rent and taxes") (scegli: "Yes, here it is.").'
  T['Give Gold to Ranis Athrys (ask about "Guild Dues") (choose: "Yes.").'] =
    'Dai dell\'oro a Ranis Athrys (chiedi di "Guild Dues") (scegli: "Yes.").'
  T['Give Gold to Rerlas Mon (ask about "selling off") (choose: "Yes, I\'d like to buy a rat.").'] =
    'Dai dell\'oro a Rerlas Mon (chiedi di "selling off") (scegli: "Yes, I\'d like to buy a rat.").'
  T['Give Gold to Rerlas Mon (ask about "selling off") (choose: "Yes, I\'d like to buy a scrib.").'] =
    'Dai dell\'oro a Rerlas Mon (chiedi di "selling off") (scegli: "Yes, I\'d like to buy a scrib.").'
  T['Give Gold to Rerlas Mon (ask about "selling off") (choose: "Yes, I\'d like to buy your exclusive pack rat.").'] =
    'Dai dell\'oro a Rerlas Mon (chiedi di "selling off") (scegli: "Yes, I\'d like to buy your exclusive pack rat.").'
  T['Give Gold to Savile Imayn (ask about "need wives") (choose: "Yes, here are 2000 drakes.").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "need wives") (scegli: "Yes, here are 2000 drakes.").'
  T['Give Gold to Savile Imayn (ask about "something special") (choose: "I\'ll buy her for 1200 drakes.").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "something special") (scegli: "I\'ll buy her for 1200 drakes.").'
  T['Give Gold to Savile Imayn (ask about "something special") (choose: "I\'ll give you 1000 drakes").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "something special") (scegli: "I\'ll give you 1000 drakes").'
  T['Give Gold to Savile Imayn (ask about "something special") (choose: "I\'ll give you 600 drakes").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "something special") (scegli: "I\'ll give you 600 drakes").'
  T['Give Gold to Savile Imayn (ask about "something special") (choose: "I\'ll give you 800 drakes").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "something special") (scegli: "I\'ll give you 800 drakes").'
  T['Give Gold to Savile Imayn (ask about "something special") (choose: "Will you take 1100 drakes?").'] =
    'Dai dell\'oro a Savile Imayn (chiedi di "something special") (scegli: "Will you take 1100 drakes?").'
  T['Give Gold to Socucius Ergalla (ask about "murder of Processus Vitellius") (choose: "Yes, I found 200 septims on his body.").'] =
    'Dai dell\'oro a Socucius Ergalla (chiedi di "murder of Processus Vitellius") (scegli: "Yes, I found 200 septims on his body.").'
  T['Give Gold to Socucius Ergalla (ask about "murder of Processus Vitellius").'] =
    'Dai dell\'oro a Socucius Ergalla (chiedi di "murder of Processus Vitellius").'
  T['Give Gold to Trels Varis (choose: "You will stop printing lies about King Helseth. > I think a donation of 3000 gold to the Widows and Orphans Fund will stop you.").'] =
    'Dai dell\'oro a Trels Varis (scegli: "You will stop printing lies about King Helseth. > I think a donation of 3000 gold to the Widows and Orphans Fund will stop you.").'
  T['Give Gold to Tuveso Beleth (ask about "armor repair debts") (choose: "Yes, here it is.").'] =
    'Dai dell\'oro a Tuveso Beleth (chiedi di "armor repair debts") (scegli: "Yes, here it is.").'
  T['Give Gold to Vodunius Nuccius (ask about "Vodunius Nuccius") (choose: "Here\'s 100 drakes. Give me the ring.").'] =
    'Dai dell\'oro a Vodunius Nuccius (chiedi di "Vodunius Nuccius") (scegli: "Here\'s 100 drakes. Give me the ring.").'
  T['Give Gold to Yngling Half-Troll (ask about "Hlaalu Hortator") (choose: "Give Yngling 1000 drakes.").'] =
    'Dai dell\'oro a Yngling Half-Troll (chiedi di "Hlaalu Hortator") (scegli: "Give Yngling 1000 drakes.").'
  T['Give Gold to Yngling Half-Troll (ask about "Hlaalu Hortator") (choose: "Give Yngling 2000 drakes.").'] =
    'Dai dell\'oro a Yngling Half-Troll (chiedi di "Hlaalu Hortator") (scegli: "Give Yngling 2000 drakes.").'
  T['Give Gold to Yngling Half-Troll (ask about "Hlaalu Hortator") (choose: "Tell your story and ask to be confirmed as Hortator. > Give Yngling 1000 drakes.").'] =
    'Dai dell\'oro a Yngling Half-Troll (chiedi di "Hlaalu Hortator") (scegli: "Tell your story and ask to be confirmed as Hortator. > Give Yngling 1000 drakes.").'
  T['Give Gold to Yngling Half-Troll (ask about "Hlaalu Hortator") (choose: "Tell your story and ask to be confirmed as Hortator. > Give Yngling 2000 drakes.").'] =
    'Dai dell\'oro a Yngling Half-Troll (chiedi di "Hlaalu Hortator") (scegli: "Tell your story and ask to be confirmed as Hortator. > Give Yngling 2000 drakes.").'
  T['Give Gold to Zabamund (ask about "Nerevarine prophecies") (choose: "Offer to pay a tribute of 200 gold to speak with Sul-Matuul").'] =
    'Dai dell\'oro a Zabamund (chiedi di "Nerevarine prophecies") (scegli: "Offer to pay a tribute of 200 gold to speak with Sul-Matuul").'
  T['Give Gold to a member of Imperial Cult (nearest) (ask about "join the Imperial Cult") (choose: "Review the requirements and doctrines. > Continue > Continue > Yes, I wish to join.").'] =
    'Dai dell\'oro a un membro del Culto Imperiale (il più vicino) (chiedi di "join the Imperial Cult") (scegli: "Review the requirements and doctrines. > Continue > Continue > Yes, I wish to join.").'
  T['Give Gold to a member of Mages Guild (nearest) (ask about "Advancement") (choose: "Pay Dues").'] =
    'Dai dell\'oro a un membro della Gilda dei Maghi (il più vicino) (chiedi di "Advancement") (scegli: "Pay Dues").'
  T['Give Gold to a member of Mages Guild (nearest) (ask about "Wizard\'s Staff") (choose: "Buy a Wizard\'s Staff.").'] =
    'Dai dell\'oro a un membro della Gilda dei Maghi (il più vicino) (chiedi di "Wizard\'s Staff") (scegli: "Buy a Wizard\'s Staff.").'
  T['Give Golden Egg to Hrundi (ask about "Pudai Egg Mine") (choose: "Yes, here they are").'] =
    'Dai Golden Egg a Hrundi (chiedi di "Pudai Egg Mine") (scegli: "Yes, here they are").'
  T['Give Grandmaster\'s Retort to Big Helende (ask about "Grandmaster\'s Retort") (choose: "Yes, here it is").'] =
    'Dai Grandmaster\'s Retort a Big Helende (chiedi di "Grandmaster\'s Retort") (scegli: "Yes, here it is").'
  T['Give Guarskin Drum to Uupse Fyr (ask about "guarskin drum").'] =
    'Dai Guarskin Drum a Uupse Fyr (chiedi di "guarskin drum").'
  T['Give Hair Shirt of Saint Aralor to Uvoo Llaren (ask about "Lost Kogoruhn") (choose: "Yes, here it is.").'] =
    'Dai Hair Shirt of Saint Aralor a Uvoo Llaren (chiedi di "Lost Kogoruhn") (scegli: "Yes, here it is.").'
  T['Give Hasphat\'s notes for Cosades to Caius Cosades (ask about "Orders").'] =
    'Dai Hasphat\'s notes for Cosades a Caius Cosades (chiedi di "Orders").'
  T['Give Heart of an Innocent to Ettiene of Glenmoril Wyrd.'] =
    'Dai Heart of an Innocent a Ettiene of Glenmoril Wyrd.'
  T['Give Heart of the Spirit Bear to Korst Wind-Eye (ask about "Ristaag").'] =
    'Dai Heart of the Spirit Bear a Korst Wind-Eye (chiedi di "Ristaag").'
  T['Give Heart of the Udyrfrykte to Svenja Snow-Song.'] = 'Dai Heart of the Udyrfrykte a Svenja Snow-Song.'
  T['Give Hentus Pants to Hentus Yansurnummu (ask about "pants") (choose: "Give him his pants.").'] =
    'Dai Hentus Pants a Hentus Yansurnummu (chiedi di "pants") (scegli: "Give him his pants.").'
  T['Give Hlaalu Compound Cell Key to Frelene Acques (ask about "escape") (choose: "I\'ll give you the key.").'] =
    'Dai Hlaalu Compound Cell Key a Frelene Acques (chiedi di "escape") (scegli: "I\'ll give you the key.").'
  T['Give Hlaren Ramoran the 60 drakes of tax money (not 50).'] =
    'Dai a Hlaren Ramoran i 60 drake di tasse (non 50).'
  T['Give Hlervu Locket to Bolvyn Venim (ask about "Hlervu Locket") (choose: "Here, take it.").'] =
    'Dai Hlervu Locket a Bolvyn Venim (chiedi di "Hlervu Locket") (scegli: "Here, take it.").'
  T['Give Hlervu Locket to Braynas Hlervu (ask about "Hlervu Locket") (choose: "Yes, take it. > I stole it from Venim Manor.").'] =
    'Dai Hlervu Locket a Braynas Hlervu (chiedi di "Hlervu Locket") (scegli: "Yes, take it. > I stole it from Venim Manor.").'
  T['Give Hlervu Locket to Braynas Hlervu (ask about "Hlervu Locket") (choose: "Yes, take it. > In the name of the Bal Molagmer, I return this to you.").'] =
    'Dai Hlervu Locket a Braynas Hlervu (chiedi di "Hlervu Locket") (scegli: "Yes, take it. > In the name of the Bal Molagmer, I return this to you.").'
  T['Give Huntsman War Axe, Wolf Cuirass and Wolf Greaves to Toralf (ask about "equipment").'] =
    'Dai Huntsman War Axe, Wolf Cuirass e Wolf Greaves a Toralf (chiedi di "equipment").'
  T['Give Hypha Facia, Violet Coprinus, Luminous Russula (+1 more) to Ajira (ask about "mushrooms") (choose: "Yes, here they are.").'] =
    'Dai Hypha Facia, Violet Coprinus, Luminous Russula (+1 altro) a Ajira (chiedi di "mushrooms") (scegli: "Yes, here they are.").'
  T['Give Ilmeni\'s glove to Ilmeni Dren (ask about "my glove") (choose: "Yes, take it").'] =
    'Dai Ilmeni\'s glove a Ilmeni Dren (chiedi di "my glove") (scegli: "Yes, take it").'
  T['Give Ilmeni\'s glove to Imsin the Dreamer (ask about "maiden\'s token") (choose: "Yes, here it is.").'] =
    'Dai Ilmeni\'s glove a Imsin the Dreamer (chiedi di "maiden\'s token") (scegli: "Yes, here it is.").'
  T['Give Itermerel\'s Notes to Ranis Athrys (ask about "Itermerel\'s notes") (choose: "Yes, here they are.").'] =
    'Dai Itermerel\'s Notes a Ranis Athrys (chiedi di "Itermerel\'s notes") (scegli: "Yes, here they are.").'
  T['Give Itermerel\'s Notes to Ranis Athrys (ask about "Itermerel\'s notes").'] =
    'Dai Itermerel\'s Notes a Ranis Athrys (chiedi di "Itermerel\'s notes").'
  T["Give Itermerel's notes to Ranis Athrys in Balmora."] = "Dai Itermerel's notes a Ranis Athrys a Balmora."
  T['Give Key to Nerano Manor to Ondres Nerano (ask about "Sovor Trandel") (choose: "Sovor Trandel gave me the key to your manor. > It\'s here. Take it.").'] =
    'Dai Key to Nerano Manor a Ondres Nerano (chiedi di "Sovor Trandel") (scegli: "Sovor Trandel gave me the key to your manor. > It\'s here. Take it.").'
  T['Give Key to Nerano Manor to Sugar-Lips Habasi (ask about "Nerano Manor") (choose: "I have an extra key. Here.").'] =
    'Dai Key to Nerano Manor a Sugar-Lips Habasi (chiedi di "Nerano Manor") (scegli: "I have an extra key. Here.").'
  T['Give Key to Nerano Manor to Sugar-Lips Habasi (ask about "Nerano Manor") (choose: "Yes, here it is.").'] =
    'Dai Key to Nerano Manor a Sugar-Lips Habasi (chiedi di "Nerano Manor") (scegli: "Yes, here it is.").'
  T['Give Key to Tel Naga to Edd "Fast Eddie" Theman (ask about "Ring of Equity") (choose: "Yes, here it is.").'] =
    'Dai Key to Tel Naga a Edd "Fast Eddie" Theman (chiedi di "Ring of Equity") (scegli: "Yes, here it is.").'
  T['Give Large Dewmer Goblet to Danso Indules (ask about "Dwemer goblet") (choose: "Give her the goblet. > The Bal Molagmer wish you well.").'] =
    'Dai Large Dewmer Goblet a Danso Indules (chiedi di "Dwemer goblet") (scegli: "Give her the goblet. > The Bal Molagmer wish you well.").'
  T['Give Letter From J\'Zhirr to Llaalam Dredil (ask about "running an errand").'] =
    'Dai Letter From J\'Zhirr a Llaalam Dredil (chiedi di "running an errand").'
  T['Give Letter From Llaalam Dredil to J\'Zhirr (ask about "delivery for Llaalam Dredil").'] =
    'Dai Letter From Llaalam Dredil a J\'Zhirr (chiedi di "delivery for Llaalam Dredil").'
  T['Give Letter From Llaalam Dredil to Mevure Hlen (ask about "setting the prices").'] =
    'Dai Letter From Llaalam Dredil a Mevure Hlen (chiedi di "setting the prices").'
  T['Give Limeware Bowl and Limeware Cup to Alarvyne Indalas (ask about "dwarven limeware").'] =
    'Dai Limeware Bowl e Limeware Cup a Alarvyne Indalas (chiedi di "dwarven limeware").'
  T['Give Limeware Bowl and Limeware Cup to Bolrin (ask about "dwarven limeware") (choose: "You should be more careful with your security. Take your limeware.").'] =
    'Dai Limeware Bowl e Limeware Cup a Bolrin (chiedi di "dwarven limeware") (scegli: "You should be more careful with your security. Take your limeware.").'
  T['Give Linus Iulus\' Maran Amulet and Linus Iulus\' Stendarran Belt to Kaye (choose: "I have the Silver Staff of Shaming.").'] =
    'Dai l\'Amuleto di Mara e la Cintura di Stendarr di Linus Iulus a Kaye (scegli: "I have the Silver Staff of Shaming.").'
  T['Give Lord\'s Mail to Varus Vantinius (ask about "Lord\'s Mail") (choose: "Give him the Lord\'s Mail.").'] =
    'Dai Lord\'s Mail a Varus Vantinius (chiedi di "Lord\'s Mail") (scegli: "Give him the Lord\'s Mail.").'
  T['Give Lord\'s Mail to Varus Vantinius (ask about "Lord\'s Mail") (choose: "Nevermind. > Give him the Lord\'s Mail.").'] =
    'Dai Lord\'s Mail a Varus Vantinius (chiedi di "Lord\'s Mail") (scegli: "Nevermind. > Give him the Lord\'s Mail.").'
  T['Give Love Potion to Eraldil (ask about "apology from Gadayn").'] =
    'Dai Love Potion a Eraldil (chiedi di "apology from Gadayn").'
  T['Give Lugrub\'s Axe to Darius (ask about "proof") (choose: "Here is Lugrub\'s Axe.").'] =
    'Dai Lugrub\'s Axe a Darius (chiedi di "proof") (scegli: "Here is Lugrub\'s Axe.").'
  T['Give Marshmerrow to Synnolian Tunifus.'] = 'Dai Marshmerrow a Synnolian Tunifus.'
  T['Give Marsus\' Guar Hide to Marsus Tullius (ask about "guar hide shipment").'] =
    'Dai Marsus\' Guar Hide a Marsus Tullius (chiedi di "guar hide shipment").'
  T['Give Maurrie\'s Left Glove to Nelos Onmar (ask about "Maurrie\'s glove").'] =
    'Dai Maurrie\'s Left Glove a Nelos Onmar (chiedi di "Maurrie\'s glove").'
  T['Give Mazte to Ennbjof (ask about "little secret") (choose: "Sure. Here. > Continue > Continue").'] =
    'Dai Mazte a Ennbjof (chiedi di "little secret") (scegli: "Sure. Here. > Continue > Continue").'
  T['Give Miner\'s Pick to Falco Galenus (ask about "pick axes").'] =
    'Dai Miner\'s Pick a Falco Galenus (chiedi di "pick axes").'
  T['Give Moon Sugar to Ra\'Gruzgob (ask about "little secret") (choose: "Yes, here it is").'] =
    'Dai Moon Sugar a Ra\'Gruzgob (chiedi di "little secret") (scegli: "Yes, here it is").'
  T['Give Morvayn Ash Statue to Lloros Sarano (ask about "ash statue") (choose: "Give him the statue.").'] =
    'Dai Morvayn Ash Statue a Lloros Sarano (chiedi di "ash statue") (scegli: "Give him the statue.").'
  T['Give Muck to Raven Omayn (ask about "muck") (choose: "Yes, here they are.").'] =
    'Dai Muck a Raven Omayn (chiedi di "muck") (scegli: "Yes, here they are.").'
  T['Give Muck to Synnolian Tunifus.'] = 'Dai Muck a Synnolian Tunifus.'
  T['Give Nads Tharen\'s Key to Gentleman Jim Stacey (ask about "Nads Tharen") (choose: "Give him the key").'] =
    'Dai Nads Tharen\'s Key a Gentleman Jim Stacey (chiedi di "Nads Tharen") (scegli: "Give him the key").'
  T['Give Nchunak\'s Fire and Faith to Baladas Demnevanni (ask about "Fire and Faith") (choose: "Yes, here it is.").'] =
    'Dai Nchunak\'s Fire and Faith a Baladas Demnevanni (chiedi di "Fire and Faith") (scegli: "Yes, here it is.").'
  T['Give Neminda\'s Orders to Nileno Dorvayn (ask about "Orphan of Arnesia") (choose: "Yes, here it is.").'] =
    'Dai Neminda\'s Orders a Nileno Dorvayn (chiedi di "Orphan of Arnesia") (scegli: "Yes, here it is.").'
  T['Give Nerevarine cult notes to Caius Cosades (ask about "Orders").'] =
    'Dai Nerevarine cult notes a Caius Cosades (chiedi di "Orders").'
  T['Give Nervion Ancestor Ring to Faral Retheran (ask about "Dagoth Tanis") (choose: "Dagoth Tanis is dead and I have the ring.").'] =
    'Dai Nervion Ancestor Ring a Faral Retheran (chiedi di "Dagoth Tanis") (scegli: "Dagoth Tanis is dead and I have the ring.").'
  T['Give Note from Bugrol to Bashuk gra-Bat.'] = 'Dai Note from Bugrol a Bashuk gra-Bat.'
  T['Give Note from Nelos to Maurrie Aurmine (ask about "note from Nelos").'] =
    'Dai Note from Nelos a Maurrie Aurmine (chiedi di "note from Nelos").'
  T['Give Note from Oritius Maro to Darius (ask about "conspiracy against the Emperor").'] =
    'Dai Note from Oritius Maro a Darius (chiedi di "conspiracy against the Emperor").'
  T["Give Ocato's letter to Arch-Mage Trebonius in Vivec."] =
    "Consegna la lettera di Ocato all'Arcimago Trebonius a Vivec."
  T['Give Odd Dwemer Weapon and Broken Dwemer Blade Piece x2 to Yagak gro-Gluk (ask about "forge the blade").'] =
    'Dai Odd Dwemer Weapon e Broken Dwemer Blade Piece x2 a Yagak gro-Gluk (chiedi di "forge the blade").'
  T['Give Oddfrid White-Lip to Geilir the Mumbling.'] = 'Dai Oddfrid White-Lip a Geilir the Mumbling.'
  T['Give Odral the stolen contract and tell him the lie that spares the thief.'] =
    'Dai a Odral il contratto rubato e raccontagli la bugia che risparmia il ladro.'
  T['Give Odral\'s History of the Empire 1, Odral\'s History of the Empire 2, Odral\'s History of the Empire 3 (+1 more) to Vala Catraso (ask about "history books") (choose: "Yes, here they are > Consider them a gift from the Bal Molagmer.").'] =
    'Dai Odral\'s History of the Empire 1, Odral\'s History of the Empire 2, Odral\'s History of the Empire 3 (+1 altro) a Vala Catraso (chiedi di "history books") (scegli: "Yes, here they are > Consider them a gift from the Bal Molagmer.").'
  T['Give Odral\'s History of the Empire 1, Odral\'s History of the Empire 2, Odral\'s History of the Empire 3 (+1 more) to Vala Catraso (ask about "history books") (choose: "Yes, here they are > I stole them from Odral Helvi.").'] =
    'Dai Odral\'s History of the Empire 1, Odral\'s History of the Empire 2, Odral\'s History of the Empire 3 (+1 altro) a Vala Catraso (chiedi di "history books") (scegli: "Yes, here they are > I stole them from Odral Helvi.").'
  T['Give Odral\'s Land Deed to Crassius Curio (ask about "erroneous documents") (choose: "Give him Odral\'s land deed.").'] =
    'Dai Odral\'s Land Deed a Crassius Curio (chiedi di "erroneous documents") (scegli: "Give him Odral\'s land deed.").'
  T['Give Odral\'s Land Deed to Rovone Arvel (ask about "erroneous documents") (choose: "Give him the land deed.").'] =
    'Dai Odral\'s Land Deed a Rovone Arvel (chiedi di "erroneous documents") (scegli: "Give him the land deed.").'
  T['Give Orders for Bivale Teneran to Bivale Teneran (ask about "scroll") (choose: "Give her the scroll.").'] =
    'Dai Orders for Bivale Teneran a Bivale Teneran (chiedi di "scroll") (scegli: "Give her the scroll.").'
  T['Give Ornate Dwemer Bowl, Dwemer Mug, Ornate Dwemer Pitcher (+1 more) to Detritus Caria (ask about "my collection") (choose: "Yes, here you are.").'] =
    'Dai Ornate Dwemer Bowl, Dwemer Mug, Ornate Dwemer Pitcher (+1 altro) a Detritus Caria (chiedi di "my collection") (scegli: "Yes, here you are.").'
  T['Give Pinetear to Kolfinna (ask about "wergild").'] = 'Dai Pinetear a Kolfinna (chiedi di "wergild").'
  T['Give Potion of Cure Blight Disease to Andil (ask about "Cure Blight") (choose: "Yes, here they are.").'] =
    'Dai Potion of Cure Blight Disease a Andil (chiedi di "Cure Blight") (scegli: "Yes, here they are.").'
  T['Give Potion of Cure Blight Disease to Tuls Valen (ask about "compassion") (choose: "Yes, I have it right here.").'] =
    'Dai Potion of Cure Blight Disease a Tuls Valen (chiedi di "compassion") (scegli: "Yes, I have it right here.").'
  T['Give Potion of Cure Common Disease to Athelyn Malas (ask about "Cure Disease potion").'] =
    'Dai Potion of Cure Common Disease a Athelyn Malas (chiedi di "Cure Disease potion").'
  T['Give Potion of Cure Common Disease to Geon Auline (ask about "Cure Disease potion").'] =
    'Dai Potion of Cure Common Disease a Geon Auline (chiedi di "Cure Disease potion").'
  T['Give Potion of Cure Common Disease to Hisin Deep-Raed (ask about "potion of Cure Common Disease").'] =
    'Dai Potion of Cure Common Disease a Hisin Deep-Raed (chiedi di "potion of Cure Common Disease").'
  T['Give Potion of Cure Common Disease to Theldyn Virith (ask about "Cure Disease potion") (choose: "Yes").'] =
    'Dai Potion of Cure Common Disease a Theldyn Virith (chiedi di "Cure Disease potion") (scegli: "Yes").'
  T['Give Potion of Detect Creatures to Edwinna Elbert (ask about "Detect Creatures Potion") (choose: "Yes, here it is").'] =
    'Dai Potion of Detect Creatures a Edwinna Elbert (chiedi di "Detect Creatures Potion") (scegli: "Yes, here it is").'
  T['Give Processus Vitellius\' Ring to Thavere Vedrano (ask about "Processus\' Ring").'] =
    'Dai Processus Vitellius\' Ring a Thavere Vedrano (chiedi di "Processus\' Ring").'
  T['Give Pyroil Tar and Trueflame to Radac Stungnthumz (ask about "Pyroil Tar").'] =
    'Dai Pyroil Tar e Trueflame a Radac Stungnthumz (chiedi di "Pyroil Tar").'
  T['Give Quality Fortify Strength to Balur Salvu.'] = 'Dai Quality Fortify Strength a Balur Salvu.'
  T['Give Racer Suede Belt to Tiras Sadus (ask about "work").'] =
    'Dai Racer Suede Belt a Tiras Sadus (chiedi di "work").'
  T['Give Raw Ebony to Arielle Phiencel (ask about "hire a wizard") (choose: "Yes, here they are").'] =
    'Dai Raw Ebony a Arielle Phiencel (chiedi di "hire a wizard") (scegli: "Yes, here they are").'
  T['Give Raw Ebony to Carnius Magius (ask about "Uryn Maren").'] =
    'Dai Raw Ebony a Carnius Magius (chiedi di "Uryn Maren").'
  T['Give Raw Ebony to Carnius Magius (ask about "assignment").'] =
    'Dai Raw Ebony a Carnius Magius (chiedi di "assignment").'
  T['Give Raw Glass to Tinos Drothan (ask about "stole all my goods").'] =
    'Dai Raw Glass a Tinos Drothan (chiedi di "stole all my goods").'
  T['Give Raw Stalhrim to Carnius Magius (ask about "Stalhrim").'] =
    'Dai Raw Stalhrim a Carnius Magius (chiedi di "Stalhrim").'
  T['Give Redas Goblet, Redas Robe of Deeds and Redas War Axe to Faral Retheran (ask about "Redas Tomb") (choose: "Yes, here they are.").'] =
    'Dai Redas Goblet, Redas Robe of Deeds e Redas War Axe a Faral Retheran (chiedi di "Redas Tomb") (scegli: "Yes, here they are.").'
  T['Give Redoran Banner Shield to Lloros Sarano (ask about "Andasreth") (choose: "No.").'] =
    'Dai Redoran Banner Shield a Lloros Sarano (chiedi di "Andasreth") (scegli: "No.").'
  T['Give Redoran Banner Shield to Lloros Sarano (ask about "Andasreth") (choose: "Yes.").'] =
    'Dai Redoran Banner Shield a Lloros Sarano (chiedi di "Andasreth") (scegli: "Yes.").'
  T['Give Redoran Cooking Secrets to Big Helende (ask about "Redoran Cooking Secrets") (choose: "Yes, here it is").'] =
    'Dai Redoran Cooking Secrets a Big Helende (chiedi di "Redoran Cooking Secrets") (scegli: "Yes, here it is").'
  T['Give Redoran Cooking Secrets to Fara (ask about "Redoran Cooking Secrets") (choose: "Yes, here it is").'] =
    'Dai Redoran Cooking Secrets a Fara (chiedi di "Redoran Cooking Secrets") (scegli: "Yes, here it is").'
  T['Give Redoran Founder\'s Helm to Neminda (ask about "Founder\'s Helm") (choose: "Yes").'] =
    'Dai Redoran Founder\'s Helm a Neminda (chiedi di "Founder\'s Helm") (scegli: "Yes").'
  T['Give Redoran Master Helm to Aengoth the Jeweler (ask about "Redoran Master Helm") (choose: "Yes, here it is").'] =
    'Dai Redoran Master Helm a Aengoth the Jeweler (chiedi di "Redoran Master Helm") (scegli: "Yes, here it is").'
  T['Give Redoran Master Helm to Aengoth the Jeweler (ask about "Redoran Master Helm") (choose: "Yes, take the helm").'] =
    'Dai Redoran Master Helm a Aengoth the Jeweler (chiedi di "Redoran Master Helm") (scegli: "Yes, take the helm").'
  T['Give Response from Divayth Fyr to Galos Mathendis (ask about "coded message") (choose: "Yes, here it is.").'] =
    'Dai Response from Divayth Fyr a Galos Mathendis (chiedi di "coded message") (scegli: "Yes, here it is.").'
  T['Give Ring of Dahrk Mezalf to Baladas Demnevanni (ask about "Dahrk Mezalf") (choose: "Yes, here it is.").'] =
    'Dai Ring of Dahrk Mezalf a Baladas Demnevanni (chiedi di "Dahrk Mezalf") (scegli: "Yes, here it is.").'
  T['Give Ring of Sanguine Fluid Evasion to Eno Hlaalu (ask about "Sanguine Fluid Evasion") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Fluid Evasion a Eno Hlaalu (chiedi di "Sanguine Fluid Evasion") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Golden Wisdom to Eno Hlaalu (ask about "Sanguine Golden Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Golden Wisdom a Eno Hlaalu (chiedi di "Sanguine Golden Wisdom") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Green Wisdom to Eno Hlaalu (ask about "Sanguine Green Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Green Wisdom a Eno Hlaalu (chiedi di "Sanguine Green Wisdom") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Red Wisdom to Eno Hlaalu (ask about "Sanguine Red Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Red Wisdom a Eno Hlaalu (chiedi di "Sanguine Red Wisdom") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Silver Wisdom to Eno Hlaalu (ask about "Sanguine Silver Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Silver Wisdom a Eno Hlaalu (chiedi di "Sanguine Silver Wisdom") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Sublime Wisdom to Eno Hlaalu (ask about "Sanguine Sublime Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Sublime Wisdom a Eno Hlaalu (chiedi di "Sanguine Sublime Wisdom") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Transcendence to Eno Hlaalu (ask about "Sanguine Transcendence") (choose: "Here it is").'] =
    'Dai Ring of Sanguine Transcendence a Eno Hlaalu (chiedi di "Sanguine Transcendence") (scegli: "Here it is").'
  T['Give Ring of Sanguine Transfiguring to Eno Hlaalu (ask about "Sanguine Transfiguring") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Transfiguring a Eno Hlaalu (chiedi di "Sanguine Transfiguring") (scegli: "Yes, here it is").'
  T['Give Ring of Sanguine Unseen Wisdom to Eno Hlaalu (ask about "Sanguine Unseen Wisdom") (choose: "Yes, here it is").'] =
    'Dai Ring of Sanguine Unseen Wisdom a Eno Hlaalu (chiedi di "Sanguine Unseen Wisdom") (scegli: "Yes, here it is").'
  T['Give Ripened Belladonna Berries to Isobel of Glenmoril Wyrd.'] =
    'Dai Ripened Belladonna Berries a Isobel of Glenmoril Wyrd.'
  T['Give Robe of Erur-Dan the Wise to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Robe of Erur-Dan the Wise and make a little speech.").'] =
    'Dai Robe of Erur-Dan the Wise a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Robe of Erur-Dan the Wise and make a little speech.").'
  T['Give Robe of Erur-Dan the Wise to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'] =
    'Dai la Tunica di Erur-Dan il Saggio a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'
  T['Give Robe of Erur-Dan the Wise to Han-Ammu (ask about "want to be ashkhan") (choose: "Give the Axe of Airan-Ammu and make a little speech.").'] =
    'Dai la Tunica di Erur-Dan il Saggio a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give the Axe of Airan-Ammu and make a little speech.").'
  T['Give Robe of St Roris to Tholer Saryoni (ask about "control the Ordinators") (choose: "Yes, here it is.").'] =
    'Dai Robe of St Roris a Tholer Saryoni (chiedi di "control the Ordinators") (scegli: "Yes, here it is.").'
  T['Give Robe of the Drake\'s Pride to Neloth (ask about "Drake\'s Pride") (choose: "Yes, here it is").'] =
    'Dai Robe of the Drake\'s Pride a Neloth (chiedi di "Drake\'s Pride") (scegli: "Yes, here it is").'
  T['Give Roland\'s Tear to Aurane Frernis (ask about "gold kanet flower").'] =
    'Dai Roland\'s Tear a Aurane Frernis (chiedi di "gold kanet flower").'
  T['Give Rusty Dwemer Cog to Ignatius Flaccus (ask about "repair my bots") (choose: "Yes, here they are.").'] =
    'Dai Rusty Dwemer Cog a Ignatius Flaccus (chiedi di "repair my bots") (scegli: "Yes, here they are.").'
  T['Give Sanit-Kil\'s Heart of Fire to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Robe of Erur-Dan the Wise and make a little speech.").'] =
    'Dai Sanit-Kil\'s Heart of Fire a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Robe of Erur-Dan the Wise and make a little speech.").'
  T['Give Sanit-Kil\'s Heart of Fire to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'] =
    'Dai Sanit-Kil\'s Heart of Fire a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'
  T['Give Sanit-Kil\'s Heart of Fire to Han-Ammu (ask about "want to be ashkhan") (choose: "Give the Axe of Airan-Ammu and make a little speech.").'] =
    'Dai Sanit-Kil\'s Heart of Fire a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give the Axe of Airan-Ammu and make a little speech.").'
  T['Give Saryoni\'s Sermons to High-Pockets (ask about "Saryoni\'s Sermons") (choose: "Sure, as long as I get it back.").'] =
    'Dai Saryoni\'s Sermons a High-Pockets (chiedi di "Saryoni\'s Sermons") (scegli: "Sure, as long as I get it back.").'
  T['Give Scrap Metal to Aengoth the Jeweler (ask about "scrap metal") (choose: "Yes, here it is").'] =
    'Dai Scrap Metal a Aengoth the Jeweler (chiedi di "scrap metal") (scegli: "Yes, here it is").'
  T['Give Scrap Metal to Ignatius Flaccus (ask about "repair my bots") (choose: "Yes, here they are.").'] =
    'Dai Scrap Metal a Ignatius Flaccus (chiedi di "repair my bots") (scegli: "Yes, here they are.").'
  T['Give Scrap Metal to Radd Hard-Heart (ask about "scrap metal") (choose: "Yes, here it is.").'] =
    'Dai Scrap Metal a Radd Hard-Heart (chiedi di "scrap metal") (scegli: "Yes, here it is.").'
  T['Give Scroll of Divine Intervention to Ama Nin (ask about "Divine Intervention") (choose: "Give Divine Intervention scroll.").'] =
    'Dai Scroll of Divine Intervention a Ama Nin (chiedi di "Divine Intervention") (scegli: "Give Divine Intervention scroll.").'
  T['Give Scroll of Divine Intervention to Jon Hawker (ask about "Divine Intervention") (choose: "Give Divine Intervention scroll.").'] =
    'Dai Scroll of Divine Intervention a Jon Hawker (chiedi di "Divine Intervention") (scegli: "Give Divine Intervention scroll.").'
  T['Give Scroll of Divine Intervention to Mehra Milo (ask about "Divine Intervention scrolls") (choose: "Continue").'] =
    'Dai Scroll of Divine Intervention a Mehra Milo (chiedi di "Divine Intervention scrolls") (scegli: "Continue").'
  T['Give Secret Caldera Ledger to Garisa Llethri (ask about "Caldera ebony mines") (choose: "Give him the record book.").'] =
    'Dai Secret Caldera Ledger a Garisa Llethri (chiedi di "Caldera ebony mines") (scegli: "Give him the record book.").'
  T['Give Senilius\' Report to Edwinna Elbert (ask about "excavation report") (choose: "Yes, here it is.").'] =
    'Dai Senilius\' Report a Edwinna Elbert (chiedi di "excavation report") (scegli: "Yes, here it is.").'
  T['Give Shashev\'s Key to Sirilonwe (ask about "someone killed").'] =
    'Dai Shashev\'s Key a Sirilonwe (chiedi di "someone killed").'
  T['Give Shishi Report to Theldyn Virith (ask about "Shishi report") (choose: "Yes, here it is.").'] =
    'Dai Shishi Report a Theldyn Virith (chiedi di "Shishi report") (scegli: "Yes, here it is.").'
  T['Give Shoes of Sanguine Leaping to Eno Hlaalu (ask about "Sanguine Leaping") (choose: "Yes, here it is").'] =
    'Dai Shoes of Sanguine Leaping a Eno Hlaalu (chiedi di "Sanguine Leaping") (scegli: "Yes, here it is").'
  T['Give Shoes of Sanguine Stalking to Eno Hlaalu (ask about "Sanguine Stalking") (choose: "Yes, here it is").'] =
    'Dai Shoes of Sanguine Stalking a Eno Hlaalu (chiedi di "Sanguine Stalking") (scegli: "Yes, here it is").'
  T['Give Shoes of St. Rilms to Endryn Llethan (ask about "Shoes of St. Rilms") (choose: "Give shoes").'] =
    'Dai Shoes of St. Rilms a Endryn Llethan (chiedi di "Shoes of St. Rilms") (scegli: "Give shoes").'
  T['Give Silk Pants and Brocade Shirt to Bivale Teneran (ask about "work").'] =
    'Dai Silk Pants e Brocade Shirt a Bivale Teneran (chiedi di "work").'
  T['Give Silver Flameblade, Silver War Axe and Steel Shortsword to Yak gro-Skandar (ask about "Lucan\'s shipment").'] =
    'Dai Silver Flameblade, Silver War Axe e Steel Shortsword a Yak gro-Skandar (chiedi di "Lucan\'s shipment").'
  T['Give Silver Spear and Imperial Silver Helm to Olvyne Dobar (ask about "Bels Uvenim").'] =
    'Dai Silver Spear e Imperial Silver Helm a Olvyne Dobar (chiedi di "Bels Uvenim").'
  T['Give Silver Staff of Peace to Edd "Fast Eddie" Theman (ask about "Mouth") (choose: "Yes. > Give him a Silver Staff of Peace.").'] =
    'Dai Silver Staff of Peace a Edd "Fast Eddie" Theman (chiedi di "Mouth") (scegli: "Yes. > Give him a Silver Staff of Peace.").'
  T['Give Silver Staff to Arara Uvulas (ask about "Staff of the Silver Dawn") (choose: "Yes, here it is.").'] =
    'Dai Silver Staff a Arara Uvulas (chiedi di "Staff of the Silver Dawn") (scegli: "Yes, here it is.").'
  T['Give Silver War Axe, Silver Flameblade, Steel Shortsword (+1 more) to Yak gro-Skandar (ask about "Lucan\'s shipment").'] =
    'Dai Silver War Axe, Silver Flameblade, Steel Shortsword (+1 altro) a Yak gro-Skandar (chiedi di "Lucan\'s shipment").'
  T['Give Sinyaramen\'s Potion to Sinyaramen (choose: "I have the potion you ordered.").'] =
    'Dai Sinyaramen\'s Potion a Sinyaramen (scegli: "I have the potion you ordered.").'
  T['Give Skull of Llevule Andrano to Sharn gra-Muzgob (ask about "Errand").'] =
    'Dai Skull of Llevule Andrano a Sharn gra-Muzgob (chiedi di "Errand").'
  T['Give Skull of a Skaal Warrior to Tharsten Heart-Fang (ask about "your business here").'] =
    'Dai Skull of a Skaal Warrior a Tharsten Heart-Fang (chiedi di "your business here").'
  T['Give Small Kwama Egg and Mazte to Sendus Sathis (ask about "food and drink") (choose: "Yes, here it is").'] =
    'Dai Small Kwama Egg e Mazte a Sendus Sathis (chiedi di "food and drink") (scegli: "Yes, here it is").'
  T['Give Soscean\'s Shortsword and Soscean\'s Cuirass to Dovor Oren (ask about "Soscean").'] =
    'Dai Soscean\'s Shortsword e Soscean\'s Cuirass a Dovor Oren (chiedi di "Soscean").'
  T['Give Sottilde\'s Code Book to Eydis Fire-Eye (ask about "code book") (choose: "Give Code Book").'] =
    'Dai Sottilde\'s Code Book a Eydis Fire-Eye (chiedi di "code book") (scegli: "Give Code Book").'
  T['Give Sovngarde, a Reexamination to Ulfgar the Unending (ask about "failed in our quest") (choose: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek.").'] =
    'Dai Sovngarde, a Reexamination a Ulfgar the Unending (chiedi di "failed in our quest") (scegli: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek.").'
  T["Give Sovngarde, a Reexamination to Ulfgar the Unending (choose: \"Actually, Ulfgar, I came upon this book.  It's called 'Sovngarde, a Reexamination,' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek.\")."] =
    "Dai Sovngarde, a Reexamination a Ulfgar the Unending (scegli: \"Actually, Ulfgar, I came upon this book.  It's called 'Sovngarde, a Reexamination,' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek.\")."
  T['Give Standard Potion of Invisibility to Edd "Fast Eddie" Theman (ask about "Amulet of Unity") (choose: "Yes, here they are.").'] =
    'Dai Standard Potion of Invisibility a Edd "Fast Eddie" Theman (chiedi di "Amulet of Unity") (scegli: "Yes, here they are.").'
  T['Give Standard Restore Health Potion to Rothis Nethan (ask about "duel") (choose: "Yes, here they are.").'] =
    'Dai Standard Restore Health Potion a Rothis Nethan (chiedi di "duel") (scegli: "Yes, here they are.").'
  T['Give Sujamma to Nelacar (ask about "sujamma") (choose: "Yes").'] =
    'Dai Sujamma a Nelacar (chiedi di "sujamma") (scegli: "Yes").'
  T['Give Sujamma to a Guard (nearest) (ask about "booze") (choose: "Sure, take it.").'] =
    'Dai Sujamma a un Guard (il più vicino) (chiedi di "booze") (scegli: "Sure, take it.").'
  T['Give Suldreni\'s Amulet and Suldreni\'s Mace to Dovor Oren (ask about "Suldreni Salandas").'] =
    'Dai Suldreni\'s Amulet e Suldreni\'s Mace a Dovor Oren (chiedi di "Suldreni Salandas").'
  T['Give Suspicious Ash Statue to Lloros Sarano (ask about "Bralen Carvaren") (choose: "Give him the statue.").'] =
    'Dai Suspicious Ash Statue a Lloros Sarano (chiedi di "Bralen Carvaren") (scegli: "Give him the statue.").'
  T['Give Tattered Note to Falco Galenus (ask about "Skaal attack").'] =
    'Dai Tattered Note a Falco Galenus (chiedi di "Skaal attack").'
  T['Give Telvanni Bug Musk, Exquisite Shirt, Exquisite Shoes (+1 more) to Falura Llervu (ask about "some presents").'] =
    'Dai Telvanni Bug Musk, Exquisite Shirt, Exquisite Shoes (+1 altro) a Falura Llervu (chiedi di "some presents").'
  T['Give The Annotated Anuad and ABCs for Barbarians to Vala Catraso (ask about "people cannot read") (choose: "Yes, here they are").'] =
    'Dai The Annotated Anuad e ABCs for Barbarians a Vala Catraso (chiedi di "people cannot read") (scegli: "Yes, here they are").'
  T['Give The Five Far Stars to Hassour Zainsubani (ask about "thoughtful gift").'] =
    'Dai The Five Far Stars a Hassour Zainsubani (chiedi di "thoughtful gift").'
  T['Give The Horror of Castle Xyr to Meryn Othralas.'] = 'Dai The Horror of Castle Xyr a Meryn Othralas.'
  T['Give Therana\'s Skirt to Ra\'Zahr (ask about "new clothes") (choose: "Yes, wear it.").'] =
    'Dai Therana\'s Skirt a Ra\'Zahr (chiedi di "new clothes") (scegli: "Yes, wear it.").'
  T['Give Tiram Gadar\'s Credentials to Ranis Athrys (ask about "Telvanni spy").'] =
    'Dai Tiram Gadar\'s Credentials a Ranis Athrys (chiedi di "Telvanni spy").'
  T['Give Totem of Claw and Fang to Korst Wind-Eye (ask about "Totem of Claw and Fang").'] =
    'Dai Totem of Claw and Fang a Korst Wind-Eye (chiedi di "Totem of Claw and Fang").'
  T['Give Treasury Orders to Baren Alen (ask about "sealed orders") (choose: "Here they are.").'] =
    'Dai Treasury Orders a Baren Alen (chiedi di "sealed orders") (scegli: "Here they are.").'
  T['Give Treasury Orders to Crassius Curio (ask about "sealed orders") (choose: "Here they are.").'] =
    'Dai Treasury Orders a Crassius Curio (chiedi di "sealed orders") (scegli: "Here they are.").'
  T['Give Treasury Orders to Rovone Arvel (ask about "sealed orders") (choose: "Here they are.").'] =
    'Dai Treasury Orders a Rovone Arvel (chiedi di "sealed orders") (scegli: "Here they are.").'
  T['Give Treasury Orders to Tenisi Lladri (ask about "sealed orders") (choose: "Here they are.").'] =
    'Dai Treasury Orders a Tenisi Lladri (chiedi di "sealed orders") (scegli: "Here they are.").'
  T['Give Treasury Report to Baren Alen (ask about "sealed report") (choose: "Yes, take it.").'] =
    'Dai Treasury Report a Baren Alen (chiedi di "sealed report") (scegli: "Yes, take it.").'
  T['Give Trebonius\' Potion of Curing to Tarer Braryn (ask about "Apologies").'] =
    'Dai Trebonius\' Potion of Curing a Tarer Braryn (chiedi di "Apologies").'
  T['Give Tsiya\'s Skooma Pipe to Tsiya (ask about "Note From Ernil") (choose: "Yes, there was something on the body that might have belonged to you.").'] =
    'Dai Tsiya\'s Skooma Pipe a Tsiya (chiedi di "Note From Ernil") (scegli: "Yes, there was something on the body that might have belonged to you.").'
  T['Give Tsiya\'s Skooma Pipe to Tsiya (ask about "Skooma pipe").'] =
    'Dai Tsiya\'s Skooma Pipe a Tsiya (chiedi di "Skooma pipe").'
  T['Give Unique Dwemer Artifact to Vivec (ask about "business") (choose: "Continue > Yes, I accept Wraithguard > Yes, I so swear > Continue").'] =
    'Dai Unique Dwemer Artifact a Vivec (chiedi di "business") (scegli: "Continue > Yes, I accept Wraithguard > Yes, I so swear > Continue").'
  T['Give Unique Dwemer Artifact to Vivec (ask about "business") (choose: "Yes, I accept Wraithguard > Yes, I so swear > Continue").'] =
    'Dai Unique Dwemer Artifact a Vivec (chiedi di "business") (scegli: "Yes, I accept Wraithguard > Yes, I so swear > Continue").'
  T['Give Unique Dwemer Artifact to Vivec (ask about "business") (choose: "Yes, I so swear > Continue").'] =
    'Dai Unique Dwemer Artifact a Vivec (chiedi di "business") (scegli: "Yes, I so swear > Continue").'
  T['Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard").'] =
    'Dai Unique Dwemer Artifact a Yagrum Bagarn (chiedi di "mythopoeic enchantments") (scegli: "Please activate Wraithguard").'
  T['Give Unique Dwemer Artifact to Yagrum Bagarn (ask about "mythopoeic enchantments") (choose: "Please activate Wraithguard.").'] =
    'Dai Unique Dwemer Artifact a Yagrum Bagarn (chiedi di "mythopoeic enchantments") (scegli: "Please activate Wraithguard.").'
  T['Give Vampire Dust to Sirilonwe (ask about "Vampire dust").'] =
    'Dai Vampire Dust a Sirilonwe (chiedi di "Vampire dust").'
  T['Give Vampires of Vvardenfell, v II to Skink-in-Tree\'s-Shade (ask about "Vampires of Vvardenfell") (choose: "Yes, here it is.").'] =
    'Dai Vampires of Vvardenfell, v II a Skink-in-Tree\'s-Shade (chiedi di "Vampires of Vvardenfell") (scegli: "Yes, here it is.").'
  T['Give Vintage Brandy to Sugar-Lips Habasi (ask about "Vintage Brandy") (choose: "Yes, here it is.").'] =
    'Dai Vintage Brandy a Sugar-Lips Habasi (chiedi di "Vintage Brandy") (scegli: "Yes, here it is.").'
  T['Give War Axe of Airan Ammu to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Robe of Erur-Dan the Wise and make a little speech.").'] =
    'Dai War Axe of Airan Ammu a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Robe of Erur-Dan the Wise and make a little speech.").'
  T['Give War Axe of Airan Ammu to Han-Ammu (ask about "want to be ashkhan") (choose: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'] =
    'Dai War Axe of Airan Ammu a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'
  T['Give War Axe of Airan Ammu to Han-Ammu (ask about "want to be ashkhan") (choose: "Give the Axe of Airan-Ammu and make a little speech.").'] =
    'Dai War Axe of Airan Ammu a Han-Ammu (chiedi di "want to be ashkhan") (scegli: "Give the Axe of Airan-Ammu and make a little speech.").'
  T['Give Weapons and Armor Contract to Alusaron (ask about "get that contract").'] =
    'Dai Weapons and Armor Contract a Alusaron (chiedi di "get that contract").'
  T['Give White Colovian Fur Helm to Severia Gratius.'] = 'Dai White Colovian Fur Helm a Severia Gratius.'
  T['Give Widow Vabdas\' Land Deed to Darius (ask about "land deed") (choose: "Yes, here it is").'] =
    'Dai Widow Vabdas\' Land Deed a Darius (chiedi di "land deed") (scegli: "Yes, here it is").'
  T['Give Widowmaker to Botrir (ask about "Widowmaker") (choose: "Here is your axe, Botrir. Wield it wisely.").'] =
    'Dai Widowmaker a Botrir (chiedi di "Widowmaker") (scegli: "Here is your axe, Botrir. Wield it wisely.").'
  T['Give Withershins to Aengoth the Jeweler (ask about "Withershins") (choose: "Yes, here it is").'] =
    'Dai Withershins a Aengoth the Jeweler (chiedi di "Withershins") (scegli: "Yes, here it is").'
  T['Give Words of the Wind to Hassour Zainsubani (ask about "thoughtful gift").'] =
    'Dai Words of the Wind a Hassour Zainsubani (chiedi di "thoughtful gift").'
  T['Give Yngling\'s Ledger to Gentleman Jim Stacey (ask about "corruption") (choose: "Give Stacey the ledger.").'] =
    'Dai Yngling\'s Ledger a Gentleman Jim Stacey (chiedi di "corruption") (scegli: "Give Stacey the ledger.").'
  T['Give Yngling\'s Ledger to Yngling Half-Troll (ask about "corruption") (choose: "Take it.").'] =
    'Dai Yngling\'s Ledger a Yngling Half-Troll (chiedi di "corruption") (scegli: "Take it.").'
  T['Give ripened belladonna berries to Isobel in the Gloomy Cave.'] =
    'Dai le bacche di belladonna mature a Isobel nella Gloomy Cave.'
  T['Give the 100 gold from the Argonian Mission to Iulus Truptor.'] =
    "Dai i 100 d'oro della Missione Argoniana a Iulus Truptor."
  T['Give the 200 gold from the Argonian Mission to Iulus Truptor for the doubled reward.'] =
    "Dai i 200 d'oro della Missione Argoniana a Iulus Truptor per la ricompensa raddoppiata."
  T['Give the 2000 gold to Ranis Athrys in Balmora.'] = "Dai i 2000 d'oro a Ranis Athrys a Balmora."
  T['Give the 800 gold to Edryno Arethi.'] = "Dai gli 800 d'oro a Edryno Arethi."
  T['Give the Juicedaw Feather Ring to Lorbumol gro-Aglakh.'] =
    'Dai Juicedaw Feather Ring a Lorbumol gro-Aglakh.'
  T['Give the red common shirt (with black vest) to Iulus Truptor.'] =
    'Dai la camicia comune rossa (con gilet nero) a Iulus Truptor.'
  T['Give wolfsbane petals to Fallaise in the Gloomy Cave.'] =
    'Dai i petali di aconito a Fallaise nella Gloomy Cave.'
  T['Give your introduction to Senilias Cadiusus at Nchuleftingth and ask about the excavation report.'] =
    'Presentati a Senilias Cadiusus a Nchuleftingth e chiedi di excavation report.'
  T['Go back to Geilir and accept; Oddfrid is held in Kolbjorn Barrow.'] =
    'Torna da Geilir e accetta; Oddfrid è prigioniera nel Kolbjorn Barrow.'
  T['Go back to Kolfinna and accept.'] = 'Torna da Kolfinna e accetta.'
  T['Go into the burial cavern in the ebony mine and help Graring and his companions against whatever attacks them.'] =
    "Entra nella caverna funeraria nella miniera d'ebano e aiuta Graring e i suoi compagni contro qualunque cosa li attacchi."
  T["Go see Carnius Magius about the colony's next assignment."] =
    'Vai da Carnius Magius per il prossimo incarico della colonia.'
  T['Go to Ashamanu.'] = 'Raggiungi Ashamanu.'
  T['Go to Assantus Hansar.'] = 'Raggiungi Assantus Hansar.'
  T['Go to Balyn Omavel x2.'] = 'Raggiungi Balyn Omavel x2.'
  T["Go to Caius Cosades' house in Balmora and report to him."] =
    'Vai a casa di Caius Cosades a Balmora e fagli rapporto.'
  T['Go to Canctunian Ponius in the East Empire Company Hall (Ebonheart) and offer to recover the embezzled gold.'] =
    "Vai da Canctunian Ponius nella Sala della Compagnia dell'Impero Orientale (Ebonheart) e offriti di recuperare l'oro sottratto."
  T["Go to Chappy's Test guy and Tirvel Balen."] = "Vai da Chappy's Test guy e Tirvel Balen."
  T['Go to Chest.'] = 'Raggiungi Chest.'
  T['Go to Ebonheart, Argonian Mission.'] = 'Vai a Ebonheart, Argonian Mission.'
  T['Go to Edras Oril.'] = 'Raggiungi Edras Oril.'
  T['Go to Fedris Tharen.'] = 'Raggiungi Fedris Tharen.'
  T['Go to Gnisis.'] = 'Vai a Gnisis.'
  T['Go to Grerid Axe-Wife.'] = 'Raggiungi Grerid Axe-Wife.'
  T['Go to Hanging Gardens....'] = 'Raggiungi Hanging Gardens....'
  T['Go to High Ordinator.'] = 'Raggiungi High Ordinator.'
  T['Go to Hircine.'] = 'Raggiungi Hircine.'
  T['Go to Hisin Deep-Raed.'] = 'Raggiungi Hisin Deep-Raed.'
  T['Go to Karstaag.'] = 'Raggiungi Karstaag.'
  T["Go to Khuul and ask S'virr on the docks about Solstheim."] =
    "Vai a Khuul e chiedi a S'virr sul molo di Solstheim."
  T['Go to Kwama Queen x2.'] = 'Raggiungi Kwama Queen x2.'
  T['Go to Kwama Queen.'] = 'Raggiungi Kwama Queen.'
  T['Go to Marena Gilnith and offer to find her someone.'] =
    'Vai da Marena Gilnith e offriti di trovarle qualcuno.'
  T['Go to Moon-and-Star.'] = 'Raggiungi Moon-and-Star.'
  T['Go to Odirniran and find Milyn Faram.'] = 'Vai a Odirniran e trova Milyn Faram.'
  T['Go to Odirniran and speak to the survivors, starting with Remasa Othril.'] =
    'Vai a Odirniran e parla con i sopravvissuti, a cominciare da Remasa Othril.'
  T['Go to Patch of Fertile Soil.'] = 'Raggiungi Patch of Fertile Soil.'
  T['Go to Pelagiad.'] = 'Vai a Pelagiad.'
  T["Go to Queen Barenziah's chambers in the Royal Palace, close the door to her bedroom and the door to Imperial Cult services, and hide."] =
    'Vai nelle stanze della Regina Barenziah nel Palazzo Reale, chiudi la porta della sua camera da letto e quella dei servizi del Culto Imperiale, e nasconditi.'
  T['Go to Rabinna.'] = 'Raggiungi Rabinna.'
  T['Go to Riekling.'] = 'Raggiungi Riekling.'
  T['Go to Rolf Long-Tooth.'] = 'Raggiungi Rolf Long-Tooth.'
  T['Go to Rotheran (arena) and speak to Adusamsi Assurnarairan.'] =
    'Vai a Rotheran (arena) e parla con Adusamsi Assurnarairan.'
  T['Go to Royal Guard.'] = 'Raggiungi Royal Guard.'
  T['Go to Sattir the Bold.'] = 'Raggiungi Sattir the Bold.'
  T['Go to Shishi and kill the Redoran commander Brerama Selas.'] =
    'Vai a Shishi e uccidi il comandante Redoran Brerama Selas.'
  T['Go to Shunari Eye-Fly.'] = 'Raggiungi Shunari Eye-Fly.'
  T['Go to Taren Andoren.'] = 'Raggiungi Taren Andoren.'
  T['Go to The Good Beast.'] = 'Raggiungi The Good Beast.'
  T['Go to The Swimmer.'] = 'Raggiungi The Swimmer.'
  T['Go to The White Guar.'] = 'Raggiungi The White Guar.'
  T['Go to Ulfgar the Unending.'] = 'Raggiungi Ulfgar the Unending.'
  T['Go to Uryn Maren.'] = 'Raggiungi Uryn Maren.'
  T['Go to act_bm_pipe_05.'] = 'Vai a act_bm_pipe_05.'
  T['Go to act_dwe_weather00.'] = 'Vai a act_dwe_weather00.'
  T['Go to act_ex_colony_root_3.'] = 'Vai a act_ex_colony_root_3.'
  T['Go to active_bm_karstaag.'] = 'Vai a active_bm_karstaag.'
  T['Go to active_bm_penumbra.'] = 'Vai a active_bm_penumbra.'
  T['Go to active_bm_penumbra2.'] = 'Vai a active_bm_penumbra2.'
  T['Go to active_bm_smugglers.'] = 'Vai a active_bm_smugglers.'
  T['Go to active_bm_stalreset.'] = 'Vai a active_bm_stalreset.'
  T['Go to active_dbhideout.'] = 'Vai a active_dbhideout.'
  T['Go to active_frostattack_unique.'] = 'Vai a active_frostattack_unique.'
  T['Go to azura spirit.'] = 'Vai a azura spirit.'
  T['Go to azura spirit_trib.'] = 'Vai a azura spirit_trib.'
  T['Go to ex_co_shipwreck.'] = 'Vai a ex_co_shipwreck.'
  T['Go to fab_cent_fight_watcher.'] = 'Vai a fab_cent_fight_watcher.'
  T["Go to the Mudan-Mul Egg Mine west of Aryon's tower and cast the targeted cure blight spell on the blighted Kwama queen."] =
    "Vai alla Mudan-Mul Egg Mine a ovest della torre di Aryon e lancia l'incantesimo mirato di cura della piaga sulla regina kwama infetta."
  T['Go to the Puzzle Canal shrine (level 3 of the Puzzle Canal in the Palace Canton), drown/black out underwater to open the bridge, take the silver longsword from the chest beside Krazzt and give it to him (ask about "silver longsword"), then read the shrine.'] =
    'Vai al santuario del Puzzle Canal (livello 3 del Puzzle Canal nel Cantone del Palazzo), annega/svieni sott\'acqua per aprire il ponte, prendi silver longsword dallo scrigno accanto a Krazzt e daglielo (chiedi di "silver longsword"), poi leggi il santuario.'
  T['Go to the Shashurari (Mabrigash) camp and ask Zennammu about Jocien Ancois.'] =
    "Vai all'accampamento Shashurari (Mabrigash) e chiedi a Zennammu di Jocien Ancois."
  T['Go to the arena in Vivec; Rothis Nethan and Brethas Deras will fight there.'] =
    "Vai all'arena di Vivec; Rothis Nethan e Brethas Deras combatteranno lì."
  T['Go to the rug on the stage at once and perform the play.'] =
    'Vai subito sul tappeto del palco e recita la commedia.'
  T['Go to the supply ship and ask Captain Baro Egnatius about the extra payment.'] =
    'Vai alla nave di rifornimento e chiedi al capitano Baro Egnatius di extra payment.'
  T['Greet Lalatia Varian in the Ebonheart chapels.'] = 'Saluta Lalatia Varian nelle cappelle di Ebonheart.'
  T['Greet any senior cult member at the Ebonheart chapels for a Maran Amulet.'] =
    'Saluta un membro anziano del culto nelle cappelle di Ebonheart per avere un Amuleto di Mara.'
  T['Greet any senior cult member at the Ebonheart chapels for a Septim Ring.'] =
    'Saluta un membro anziano del culto nelle cappelle di Ebonheart per avere un Anello di Septim.'
  T['Greet any senior cult member at the Ebonheart chapels for a Stendarran Belt.'] =
    'Saluta un membro anziano del culto nelle cappelle di Ebonheart per avere una Cintura di Stendarr.'
  T['Greet any senior cult member at the Ebonheart chapels for an Akatosh Ring.'] =
    'Saluta un membro anziano del culto nelle cappelle di Ebonheart per avere un Anello di Akatosh.'
  T['Hand 200 gold to Iulus Truptor for the doubled reward.'] =
    "Consegna 200 d'oro a Iulus Truptor per la ricompensa raddoppiata."
  T['Heal the bear with a restore-health spell or potion, or stay with it until it has recovered.'] =
    "Cura l'orso con un incantesimo o una pozione di ripristino salute, oppure resta con lui finché non si è ripreso."
  T['Help defend the Plaza Brindisi Dorom: kill the attacking fabricants (4 hulkins and 4 vermai).'] =
    'Aiuta a difendere la Plaza Brindisi Dorom: uccidi le creature fabbricate che attaccano (4 hulkin e 4 vermai).'
  T['Hunt Thelsa Dral in Asha-Ahhe Egg Mine (ask in Khuul for directions; the lake in the mine).'] =
    'Dai la caccia a Thelsa Dral nella Asha-Ahhe Egg Mine (chiedi indicazioni a Khuul; il lago nella miniera).'
  T['Hunt down the assailants who attacked Falco and kill them.'] =
    'Dai la caccia agli aggressori che hanno attaccato Falco e uccidili.'
  T['Hurry: escort Fonus Rathryon to the Koal Cave door.'] =
    'Sbrigati: scorta Fonus Rathryon fino alla porta di Koal Cave.'
  T['Hurry: escort Viatrix Petilia to the Ghostgate shrine.'] =
    'Sbrigati: scorta Viatrix Petilia fino al santuario di Ghostgate.'
  T["In Therana's chamber at the top of Tel Branora, have the slave Ra'Zahr put on the skirt for you."] =
    "Nella stanza di Therana in cima a Tel Branora, fai indossare la gonna alla schiava Ra'Zahr."
  T['In the Maar Gan shrine read the Magic Rock first, then taunt the Dremora Anhaedra until he attacks.'] =
    'Nel santuario di Maar Gan leggi prima la Roccia Magica, poi provoca il Dremora Anhaedra finché non attacca.'
  T["In the Mount Kand cavern answer the Flame Atronach's riddle."] =
    'Nella caverna del Monte Kand rispondi a riddle di Flame Atronach.'
  T['In the Thirsk mead hall, unlock the upstairs door (lock 50) or deal with Erich, and talk to Mirisa.'] =
    "Nella sala dell'idromele di Thirsk, apri la porta al piano di sopra (serratura 50) o occupati di Erich, e parla con Mirisa."
  T["Investigate Hanarai Assutlanipal's house in Ald'ruhn; she attacks, kill her."] =
    "Indaga nella casa di Hanarai Assutlanipal ad Ald'ruhn; ti attacca, uccidila."
  T['Keep arguing with Sanvyn Llethri.'] = 'Continua a discutere con Sanvyn Llethri.'
  T['Keep following Taren Andoren at a distance.'] = 'Continua a seguire Taren Andoren a distanza.'
  T['Kill Adairan Lalansour.'] = 'Uccidi Adairan Lalansour.'
  T['Kill Addammus, Ulabael, Nummu (+9 more).'] = 'Uccidi Addammus, Ulabael, Nummu (+altri 9).'
  T['Kill Adraria Vandacia.'] = 'Uccidi Adraria Vandacia.'
  T['Kill Aengoth the Jeweler.'] = 'Uccidi Aengoth the Jeweler.'
  T['Kill Ahaz.'] = 'Uccidi Ahaz.'
  T['Kill Ahnia.'] = 'Uccidi Ahnia.'
  T['Kill Alam Merys.'] = 'Uccidi Alam Merys.'
  T['Kill Alfbrand.'] = 'Uccidi Alfbrand.'
  T['Kill Almalexia.'] = 'Uccidi Almalexia.'
  T['Kill Alveleg.'] = 'Uccidi Alveleg.'
  T['Kill Alvur Hleran.'] = 'Uccidi Alvur Hleran.'
  T['Kill Alynu Aralen.'] = 'Uccidi Alynu Aralen.'
  T['Kill Ano Vando.'] = 'Uccidi Ano Vando.'
  T['Kill Antonius Nuncius.'] = 'Uccidi Antonius Nuncius.'
  T['Kill Archmagister Gothren in the Tel Aruhn upper tower; he never gives a vote.'] =
    "Uccidi l'Arcimagistro Gothren nella torre superiore di Tel Aruhn; non darà mai il suo voto."
  T['Kill Archmagister Gothren in the Upper Tower of Tel Aruhn; he will never give his vote.'] =
    "Uccidi l'Arcimagistro Gothren nella torre superiore di Tel Aruhn; non darà mai il suo voto."
  T['Kill Archmagister Gothren in the upper tower of Tel Aruhn.'] =
    "Uccidi l'Arcimagistro Gothren nella torre superiore di Tel Aruhn."
  T['Kill Arethan Mandas.'] = 'Uccidi Arethan Mandas.'
  T['Kill Arius Rulician in the Gnisis barracks shrine.'] =
    'Uccidi Arius Rulician nel santuario della caserma di Gnisis.'
  T['Kill Arius Rulician.'] = 'Uccidi Arius Rulician.'
  T['Kill Armion.'] = 'Uccidi Armion.'
  T['Kill Arsyn Salas.'] = 'Uccidi Arsyn Salas.'
  T['Kill Aryon.'] = 'Uccidi Aryon.'
  T['Kill Ashu-Ahhe.'] = 'Uccidi Ashu-Ahhe.'
  T['Kill Assaba-Bentus.'] = 'Uccidi Assaba-Bentus.'
  T['Kill Assassin x3.'] = 'Uccidi Assassin x3.'
  T['Kill Assemmus, Zebba, Addut-Lamanu (+4 more).'] = 'Uccidi Assemmus, Zebba, Addut-Lamanu (+altri 4).'
  T['Kill Audmund.'] = 'Uccidi Audmund.'
  T['Kill Aurane Frernis.'] = 'Uccidi Aurane Frernis.'
  T['Kill Baladas Demnevanni.'] = 'Uccidi Baladas Demnevanni.'
  T['Kill Banden Indarys at Indarys Manor.'] = 'Uccidi Banden Indarys a Villa Indarys.'
  T['Kill Banden Indarys.'] = 'Uccidi Banden Indarys.'
  T['Kill Baro Egnatius.'] = 'Uccidi Baro Egnatius.'
  T['Kill Bedal Alen.'] = 'Uccidi Bedal Alen.'
  T['Kill Bels Uvenim (Temple Courtyard area), bring his spear and helm to Olvyne Dobar.'] =
    'Uccidi Bels Uvenim (zona del cortile del Tempio), porta la sua lancia e il suo elmo a Olvyne Dobar.'
  T['Kill Big Helende.'] = 'Uccidi Big Helende.'
  T['Kill Bjadmund, the cult leader in the Ihinipalit shrine under St. Delyn Canton.'] =
    'Uccidi Bjadmund, il capo del culto nel santuario di Ihinipalit sotto il cantone di St. Delyn.'
  T['Kill Bjadmund.'] = 'Uccidi Bjadmund.'
  T['Kill Black Dart Adren.'] = 'Uccidi Black Dart Adren.'
  T['Kill Black Dart Gilur.'] = 'Uccidi Black Dart Gilur.'
  T['Kill Black Dart Malar.'] = 'Uccidi Black Dart Malar.'
  T['Kill Black Dart Urvyn.'] = 'Uccidi Black Dart Urvyn.'
  T['Kill Bolvyn Venim.'] = 'Uccidi Bolvyn Venim.'
  T['Kill Botrir.'] = 'Uccidi Botrir.'
  T['Kill Brandr.'] = 'Uccidi Brandr.'
  T['Kill Brerama Selas.'] = 'Uccidi Brerama Selas.'
  T['Kill Brethas Deras.'] = 'Uccidi Brethas Deras.'
  T['Kill Brilnosu Llarys.'] = 'Uccidi Brilnosu Llarys.'
  T['Kill Bryngrim.'] = 'Uccidi Bryngrim.'
  T['Kill Burub gra-Bamog at Ashunartes, then report to Eydis Fire-Eye.'] =
    'Uccidi Burub gra-Bamog ad Ashunartes, poi fai rapporto a Eydis Fire-Eye.'
  T['Kill Burub gra-Bamog.'] = 'Uccidi Burub gra-Bamog.'
  T['Kill Calvario.'] = 'Uccidi Calvario.'
  T['Kill Calvus Horatius.'] = 'Uccidi Calvus Horatius.'
  T['Kill Capiton Popillius and Cimber Valerius.'] = 'Uccidi Capiton Popillius e Cimber Valerius.'
  T['Kill Capiton Popillius.'] = 'Uccidi Capiton Popillius.'
  T['Kill Carecalmo in the Ashalmimilkala shrine (he carries the Belt of Sanguine Martial Craft).'] =
    "Uccidi Carecalmo nel santuario di Ashalmimilkala (porta la Cintura dell'Arte Marziale di Sanguine)."
  T['Kill Carecalmo.'] = 'Uccidi Carecalmo.'
  T['Kill Carnius Magius.'] = 'Uccidi Carnius Magius.'
  T['Kill Cave Rat (3).'] = 'Uccidi Cave Rat (3).'
  T['Kill Corprus Stalker.'] = 'Uccidi Corprus Stalker.'
  T['Kill Coventina Celata.'] = 'Uccidi Coventina Celata.'
  T['Kill Dagoth Fovon in the Hassour shrine cave.'] =
    'Uccidi Dagoth Fovon nella grotta-santuario di Hassour.'
  T['Kill Dagoth Fovon.'] = 'Uccidi Dagoth Fovon.'
  T['Kill Dagoth Gares.'] = 'Uccidi Dagoth Gares.'
  T['Kill Dagoth Hlevul.'] = 'Uccidi Dagoth Hlevul.'
  T['Kill Dagoth Tanis.'] = 'Uccidi Dagoth Tanis.'
  T['Kill Daldur Sarys in Saturan, then return to Avon Oran in Suran.'] =
    'Uccidi Daldur Sarys a Saturan, poi torna da Avon Oran a Suran.'
  T['Kill Daldur Sarys.'] = 'Uccidi Daldur Sarys.'
  T['Kill Dandras Vules in the Dark Brotherhood hideout.'] =
    'Uccidi Dandras Vules nel nascondiglio della Confraternita Oscura.'
  T['Kill Dandsa.'] = 'Uccidi Dandsa.'
  T['Kill Dangor.'] = 'Uccidi Dangor.'
  T['Kill Daren Adryn.'] = 'Uccidi Daren Adryn.'
  T['Kill Daris Adram.'] = 'Uccidi Daris Adram.'
  T['Kill Darns Tedalen.'] = 'Uccidi Darns Tedalen.'
  T['Kill Daroder Helni in the Shurinbaal cave southwest of Gnaar Mok.'] =
    'Uccidi Daroder Helni nella grotta di Shurinbaal a sud-ovest di Gnaar Mok.'
  T['Kill Daynila Valas.'] = 'Uccidi Daynila Valas.'
  T['Kill Deadly Grahl.'] = 'Uccidi Deadly Grahl.'
  T['Kill Delvam Andarys.'] = 'Uccidi Delvam Andarys.'
  T['Kill Denegor.'] = 'Uccidi Denegor.'
  T['Rescue Dilborn from his three captors in the Residential Sewers, then speak to him.'] =
    'Libera Dilborn dai tre rapitori nelle fogne residenziali, poi parla con lui.'
  T['Kill Din.'] = 'Uccidi Din.'
  T['Kill Dire Frost Atronach.'] = 'Uccidi Dire Frost Atronach.'
  T['Kill Diseased Shalk.'] = 'Uccidi Diseased Shalk.'
  T['Kill Dondir.'] = 'Uccidi Dondir.'
  T['Kill Dovor Oren.'] = 'Uccidi Dovor Oren.'
  T['Kill Dovres Verethi.'] = 'Uccidi Dovres Verethi.'
  T['Kill Dram Bero.'] = 'Uccidi Dram Bero.'
  T['Kill Draramu Hloran.'] = 'Uccidi Draramu Hloran.'
  T['Kill Drarayne Thelas.'] = 'Uccidi Drarayne Thelas.'
  T['Kill Dratha.'] = 'Uccidi Dratha.'
  T['Kill Drathas Nerus.'] = 'Uccidi Drathas Nerus.'
  T['Kill Draugr Lord Aesliip.'] = 'Uccidi Draugr Lord Aesliip.'
  T['Kill Dreamer Prophet.'] = 'Uccidi Dreamer Prophet.'
  T['Kill Dreamer.'] = 'Uccidi Dreamer.'
  T['Kill Drerel Indaren.'] = 'Uccidi Drerel Indaren.'
  T['Kill Drinar Varyon.'] = 'Uccidi Drinar Varyon.'
  T["Kill Dro'Sakhar."] = "Uccidi Dro'Sakhar."
  T['Kill Drulene Falen.'] = 'Uccidi Drulene Falen.'
  T['Kill Dura gra-Bol.'] = 'Uccidi Dura gra-Bol.'
  T['Kill Durgash gro-Rushub in the Ashurnibibi shrine.'] =
    'Uccidi Durgash gro-Rushub nel santuario di Ashurnibibi.'
  T['Kill Durgash gro-Rushub.'] = 'Uccidi Durgash gro-Rushub.'
  T['Kill Durus Marius in the Assernerairan shrine beneath St. Olms Canton.'] =
    'Uccidi Durus Marius nel santuario di Assernerairan sotto il cantone di St. Olms.'
  T['Kill Durus Marius.'] = 'Uccidi Durus Marius.'
  T['Kill Duvianus Platorius.'] = 'Uccidi Duvianus Platorius.'
  T['Kill Edras Oril.'] = 'Uccidi Edras Oril.'
  T['Kill Elanande in Godsreach, bring her axe and robe to Felvan Ienith.'] =
    'Uccidi Elanande a Godsreach, porta la sua ascia e la sua tunica a Felvan Ienith.'
  T['Kill Eleedal-Lei.'] = 'Uccidi Eleedal-Lei.'
  T['Kill Elvil Vidron in Suran if he cannot be persuaded.'] =
    'Uccidi Elvil Vidron a Suran se non si lascia convincere.'
  T['Kill Elvil Vidron.'] = 'Uccidi Elvil Vidron.'
  T['Kill Emul-Ran.'] = 'Uccidi Emul-Ran.'
  T['Kill Engaer.'] = 'Uccidi Engaer.'
  T['Kill Enjine in the Shurinbaal cave.'] = 'Uccidi Enjine nella grotta di Shurinbaal.'
  T['Kill Erich the Unworthy.'] = 'Uccidi Erich the Unworthy.'
  T['Kill Erna the Quiet.'] = 'Uccidi Erna the Quiet.'
  T['Kill Ethal Seloth.'] = 'Uccidi Ethal Seloth.'
  T['Kill Eydis Fire-Eye.'] = 'Uccidi Eydis Fire-Eye.'
  T['Kill Falco Galenus.'] = 'Uccidi Falco Galenus.'
  T['Kill Farvyn Oreyn.'] = 'Uccidi Farvyn Oreyn.'
  T['Kill Faves Andas.'] = 'Uccidi Faves Andas.'
  T['Kill Female Nord Innocent (2).'] = 'Uccidi Female Nord Innocent (2).'
  T['Kill Feruren Oran.'] = 'Uccidi Feruren Oran.'
  T['Kill Fjol.'] = 'Uccidi Fjol.'
  T['Kill Fonus Rathryon.'] = 'Uccidi Fonus Rathryon.'
  T['Kill Forven Berano.'] = 'Uccidi Forven Berano.'
  T['Kill Foryn Gilnith.'] = 'Uccidi Foryn Gilnith.'
  T['Kill Fothyna Herothran.'] = 'Uccidi Fothyna Herothran.'
  T['Kill Furius Acilius.'] = 'Uccidi Furius Acilius.'
  T['Kill Gaban.'] = 'Uccidi Gaban.'
  T['Kill Gaenor.'] = 'Uccidi Gaenor.'
  T['Kill Galasa Uvayn.'] = 'Uccidi Galasa Uvayn.'
  T['Kill Gamin Girith.'] = 'Uccidi Gamin Girith.'
  T['Kill Garding the Bold.'] = 'Uccidi Garding the Bold.'
  T['Kill Gateway Haunt.'] = 'Uccidi Gateway Haunt.'
  T['Kill Gavis Velas.'] = 'Uccidi Gavis Velas.'
  T['Kill Gedna Relvel.'] = 'Uccidi Gedna Relvel.'
  T['Kill Geilir the Mumbling.'] = 'Uccidi Geilir the Mumbling.'
  T['Kill Gentleman Jim Stacey.'] = 'Uccidi Gentleman Jim Stacey.'
  T['Kill Geon Auline.'] = 'Uccidi Geon Auline.'
  T['Kill Ghost of Galos Heleran.'] = 'Uccidi Ghost of Galos Heleran.'
  T['Kill Giant Bull Netch.'] = 'Uccidi Giant Bull Netch.'
  T['Kill Gidar Verothan.'] = 'Uccidi Gidar Verothan.'
  T['Kill Giras Indaram.'] = 'Uccidi Giras Indaram.'
  T['Kill Glaum.'] = 'Uccidi Glaum.'
  T['Kill Golena Sadri.'] = 'Uccidi Golena Sadri.'
  T['Kill Gordol in Ashalmawia, east of Ald Velothi.'] = 'Uccidi Gordol ad Ashalmawia, a est di Ald Velothi.'
  T['Kill Gothren.'] = 'Uccidi Gothren.'
  T['Kill Gragus Lleran.'] = 'Uccidi Gragus Lleran.'
  T['Kill Grandfather Frost and Uncle Sweetshare.'] = 'Uccidi Nonno Gelo e Uncle Sweetshare.'
  T['Kill Graring.'] = 'Uccidi Graring.'
  T['Kill Gureryne Selvilo.'] = 'Uccidi Gureryne Selvilo.'
  T['Kill Guril Retheran.'] = 'Uccidi Guril Retheran.'
  T['Kill Han-Ammu.'] = 'Uccidi Han-Ammu.'
  T['Kill Helviane Desele.'] = 'Uccidi Helviane Desele.'
  T["Kill Hircine's Aspect of Guile."] = "Uccidi Hircine's Aspect of Guile."
  T["Kill Hircine's Aspect of Speed."] = "Uccidi Hircine's Aspect of Speed."
  T["Kill Hircine's Aspect of Strength."] = "Uccidi Hircine's Aspect of Strength."
  T['Kill Hloggar the Bloody.'] = 'Uccidi Hloggar the Bloody.'
  T['Kill Holmar.'] = 'Uccidi Holmar.'
  T['Kill Honthjolf in Aharnabi.'] = 'Uccidi Honthjolf ad Aharnabi.'
  T['Kill Honthjolf.'] = 'Uccidi Honthjolf.'
  T['Kill Hrelvesuu.'] = 'Uccidi Hrelvesuu.'
  T['Kill Hroldar the Strange.'] = 'Uccidi Hroldar the Strange.'
  T['Kill Hrundi.'] = 'Uccidi Hrundi.'
  T['Kill Hulking Fabricant (4).'] = 'Uccidi Hulking Fabricant (4).'
  T['Kill Hunger.'] = 'Uccidi Hunger.'
  T['Kill Idroso Vendu.'] = 'Uccidi Idroso Vendu.'
  T['Kill Ilmeni Dren.'] = 'Uccidi Ilmeni Dren.'
  T['Kill Im-Kilaya.'] = 'Uccidi Im-Kilaya.'
  T['Kill Irarak.'] = 'Uccidi Irarak.'
  T['Kill Iveri Llothri.'] = 'Uccidi Iveri Llothri.'
  T['Kill Jocien Ancois.'] = 'Uccidi Jocien Ancois.'
  T['Kill Joncis Dalomax.'] = 'Uccidi Joncis Dalomax.'
  T['Kill Kagouti.'] = 'Uccidi Kagouti.'
  T['Kill Kanit Ashurnisammis.'] = 'Uccidi Kanit Ashurnisammis.'
  T['Kill Karstaag.'] = 'Uccidi Karstaag.'
  T['Kill Kashtes Ilabael.'] = 'Uccidi Kashtes Ilabael.'
  T['Kill Kaushad.'] = 'Uccidi Kaushad.'
  T['Kill Kjeld in the upper level of Druscashti.'] = 'Uccidi Kjeld nel livello superiore di Druscashti.'
  T['Kill Kjeld.'] = 'Uccidi Kjeld.'
  T['Kill Kwama Queen.'] = 'Uccidi Kwama Queen.'
  T['Kill Larienna Macrina.'] = 'Uccidi Larienna Macrina.'
  T['Kill Larrius Varro.'] = 'Uccidi Larrius Varro.'
  T['Kill Lassnr.'] = 'Uccidi Lassnr.'
  T['Kill Listien Bierles.'] = 'Uccidi Listien Bierles.'
  T['Kill Llarar Bereloth.'] = 'Uccidi Llarar Bereloth.'
  T['Kill Llovyn Andus.'] = 'Uccidi Llovyn Andus.'
  T['Kill Lorbumol gro-Aglakh.'] = 'Uccidi Lorbumol gro-Aglakh.'
  T['Kill Lugrub gro-Ogdum in the Gnisis Eggmine lower levels.'] =
    'Uccidi Lugrub gro-Ogdum nei livelli inferiori della miniera di uova di Gnisis.'
  T['Kill Madrale Thirith.'] = 'Uccidi Madrale Thirith.'
  T['Kill Madura Seran.'] = 'Uccidi Madura Seran.'
  T['Kill Mamaea Ashun-Idantus.'] = 'Uccidi Mamaea Ashun-Idantus.'
  T['Kill Manat Shimmabadas.'] = 'Uccidi Manat Shimmabadas.'
  T['Kill Manat Varnan-Adda.'] = 'Uccidi Manat Varnan-Adda.'
  T['Kill Manirai.'] = 'Uccidi Manirai.'
  T['Kill Manwe.'] = 'Uccidi Manwe.'
  T['Kill Marara.'] = 'Uccidi Marara.'
  T['Kill Marasa Aren.'] = 'Uccidi Marasa Aren.'
  T['Kill Marcel Maurard.'] = 'Uccidi Marcel Maurard.'
  T['Kill Mastrius when he attacks you.'] = 'Uccidi Mastrius quando ti attacca.'
  T['Kill Mathis Dalobar.'] = 'Uccidi Mathis Dalobar.'
  T['Kill Mathyn Bemis.'] = 'Uccidi Mathyn Bemis.'
  T['Kill Mating Kagouti (2).'] = 'Uccidi Mating Kagouti (2).'
  T['Kill Mavon Drenim.'] = 'Uccidi Mavon Drenim.'
  T['Kill Melur Savil.'] = 'Uccidi Melur Savil.'
  T['Kill Menta Na.'] = 'Uccidi Menta Na.'
  T['Kill Merta.'] = 'Uccidi Merta.'
  T['Kill Milyn Faram.'] = 'Uccidi Milyn Faram.'
  T['Kill Mimanu Zeba-Adad.'] = 'Uccidi Mimanu Zeba-Adad.'
  T['Kill Mirisa.'] = 'Uccidi Mirisa.'
  T['Kill Molag Grunda.'] = 'Uccidi Molag Grunda.'
  T['Kill Movis Darys.'] = 'Uccidi Movis Darys.'
  T['Kill Mudcrab (2).'] = 'Uccidi Mudcrab (2).'
  T['Kill Nar gro-Shagramph.'] = 'Uccidi Nar gro-Shagramph.'
  T['Kill Navil Ienith.'] = 'Uccidi Navil Ienith.'
  T['Kill Neloth.'] = 'Uccidi Neloth.'
  T['Kill Neminda.'] = 'Uccidi Neminda.'
  T['Kill Nerer Beneran.'] = 'Uccidi Nerer Beneran.'
  T['Kill Nibani Maesa.'] = 'Uccidi Nibani Maesa.'
  T['Kill Nomeg Gwai.'] = 'Uccidi Nomeg Gwai.'
  T['Kill Odaishah Yasalmibaal.'] = 'Uccidi Odaishah Yasalmibaal.'
  T["Kill Old Blue Fin, the big slaughterfish near Theldyn Virith's area."] =
    'Uccidi Old Blue Fin, il grosso pesce assassino vicino alla zona di Theldyn Virith.'
  T['Kill Old Blue Fin.'] = 'Uccidi Old Blue Fin.'
  T['Kill Ondres Nerano.'] = 'Uccidi Ondres Nerano.'
  T['Kill Only-He-Stands-There.'] = 'Uccidi Only-He-Stands-There.'
  T['Kill Ordinator.'] = 'Uccidi Ordinator.'
  T['Kill Oritius Maro in the Gnisis barracks.'] = 'Uccidi Oritius Maro nella caserma di Gnisis.'
  T['Kill Oritius Maro.'] = 'Uccidi Oritius Maro.'
  T['Kill Ormvard.'] = 'Uccidi Ormvard.'
  T['Kill Orvas Dren.'] = 'Uccidi Orvas Dren.'
  T['Kill Ovis Velas.'] = 'Uccidi Ovis Velas.'
  T['Kill Paur Maston.'] = 'Uccidi Paur Maston.'
  T['Kill Pemenie.'] = 'Uccidi Pemenie.'
  T['Kill Percius Mercius.'] = 'Uccidi Percius Mercius.'
  T['Kill Profane Acolyte.'] = 'Uccidi Profane Acolyte.'
  T['Kill Rabinna.'] = 'Uccidi Rabinna.'
  T['Kill Ralen Tilvur.'] = 'Uccidi Ralen Tilvur.'
  T['Kill Ranabi.'] = 'Uccidi Ranabi.'
  T['Kill Rasamsi Esurarnat.'] = 'Uccidi Rasamsi Esurarnat.'
  T['Kill Raynasa Rethan at Rethan Manor.'] = 'Uccidi Raynasa Rethan a Villa Rethan.'
  T['Kill Raynasa Rethan.'] = 'Uccidi Raynasa Rethan.'
  T['Kill Reeh-Jah.'] = 'Uccidi Reeh-Jah.'
  T['Kill Rels Tenim.'] = 'Uccidi Rels Tenim.'
  T['Kill Remasa Othril in Odirniran (leave Vedelea alone).'] =
    'Uccidi Remasa Othril a Odirniran (lascia stare Vedelea).'
  T['Kill Remasa Othril.'] = 'Uccidi Remasa Othril.'
  T['Kill Reynel Uvirith in Tel Uvirith.'] = 'Uccidi Reynel Uvirith a Tel Uvirith.'
  T['Kill Reynel Uvirith.'] = 'Uccidi Reynel Uvirith.'
  T['Kill Rigmor Halfhand.'] = 'Uccidi Rigmor Halfhand.'
  T['Kill Rimintil in the central tower of Tel Vos.'] = 'Uccidi Rimintil nella torre centrale di Tel Vos.'
  T['Kill Rimintil.'] = 'Uccidi Rimintil.'
  T['Kill Rolasa Oren.'] = 'Uccidi Rolasa Oren.'
  T['Kill Rolfish gra-Dugul in the Ashurnibibi shrine (island northwest of Hla Oad).'] =
    'Uccidi Rolfish gra-Dugul nel santuario di Ashurnibibi (isola a nord-ovest di Hla Oad).'
  T['Kill Rolfish gra-Dugul.'] = 'Uccidi Rolfish gra-Dugul.'
  T['Kill Rollie the Guar.'] = 'Uccidi Rollie the Guar.'
  T['Kill Rothis Nethan.'] = 'Uccidi Rothis Nethan.'
  T['Kill Rufinus Alleius.'] = 'Uccidi Rufinus Alleius.'
  T['Kill Sabinus Oranius.'] = 'Uccidi Sabinus Oranius.'
  T['Kill Sakulerib, Ababael Timsar-Dadisun, Zaba (+5 more).'] =
    'Uccidi Sakulerib, Ababael Timsar-Dadisun, Zaba (+altri 5).'
  T['Kill Salas Valor.'] = 'Uccidi Salas Valor.'
  T['Kill Salattanat, Ainab, Ranabi (+5 more).'] = 'Uccidi Salattanat, Ainab, Ranabi (+altri 5).'
  T['Kill Sanvyn Llethri.'] = 'Uccidi Sanvyn Llethri.'
  T['Kill Sarayn Sadus.'] = 'Uccidi Sarayn Sadus.'
  T['Kill Sathasa Nerothren.'] = 'Uccidi Sathasa Nerothren.'
  T['Kill Seler Favelnim.'] = 'Uccidi Seler Favelnim.'
  T['Kill Serjo Avon Oran.'] = 'Uccidi Serjo Avon Oran.'
  T['Kill Severa Magia in the lower level of Ald Sotha.'] =
    'Uccidi Severa Magia nel livello inferiore di Ald Sotha.'
  T['Kill Sevilo Othan.'] = 'Uccidi Sevilo Othan.'
  T["Kill Shashev in the Ald Skar Inn, Ald'ruhn, and take his key."] =
    "Uccidi Shashev all'Ald Skar Inn, Ald'ruhn, e prendi la sua chiave."
  T['Kill Shashev.'] = 'Uccidi Shashev.'
  T['Kill Shimsun, Shara, Ninirrasour (+9 more).'] = 'Uccidi Shimsun, Shara, Ninirrasour (+altri 9).'
  T['Kill Sigvatr the Strong.'] = 'Uccidi Sigvatr the Strong.'
  T['Kill Sinnammu Mirpal.'] = 'Uccidi Sinnammu Mirpal.'
  T['Kill Sjoring Hard-Heart.'] = 'Uccidi Sjoring Hard-Heart.'
  T['Kill Skaal Hunter.'] = 'Uccidi Skaal Hunter.'
  T['Kill Skaal Tracker x3.'] = 'Uccidi Skaal Tracker x3.'
  T['Kill Sonummu Zabamat.'] = 'Uccidi Sonummu Zabamat.'
  T['Kill Sorkvild the Raven in his tower in the Dwemer ruins near Dagon Fel.'] =
    'Uccidi Sorkvild the Raven nella sua torre nelle rovine dwemer vicino a Dagon Fel.'
  T['Kill Soscean in the Winged Guar, take his sword and cuirass to Dovor Oren.'] =
    'Uccidi Soscean al Winged Guar, porta la sua spada e la sua corazza a Dovor Oren.'
  T['Kill Sovor Trandel.'] = 'Uccidi Sovor Trandel.'
  T['Kill Spirit Bear.'] = 'Uccidi Spirit Bear.'
  T['Kill Spriggan.'] = 'Uccidi Spriggan.'
  T['Kill Staada.'] = 'Uccidi Staada.'
  T['Kill Sugar-Lips Habasi.'] = 'Uccidi Sugar-Lips Habasi.'
  T['Kill Sul-Matuul.'] = 'Uccidi Sul-Matuul.'
  T['Kill Suryn Athones in the Vivec Justice Offices.'] =
    'Uccidi Suryn Athones negli Uffici della Giustizia di Vivec.'
  T['Kill Suryn Athones.'] = 'Uccidi Suryn Athones.'
  T['Kill Svenja Snow-Song.'] = 'Uccidi Svenja Snow-Song.'
  T['Kill Tadera Andules.'] = 'Uccidi Tadera Andules.'
  T['Kill Tanusea Veloth.'] = 'Uccidi Tanusea Veloth.'
  T['Kill Taren Andoren.'] = 'Uccidi Taren Andoren.'
  T['Kill Tashpi Ashibael.'] = 'Uccidi Tashpi Ashibael.'
  T['Kill Telura Ulver.'] = 'Uccidi Telura Ulver.'
  T['Kill Telvanni Sewer Rat (10).'] = 'Uccidi Telvanni Sewer Rat (10).'
  T['Kill Telvanni Sewer Rat (2).'] = 'Uccidi Telvanni Sewer Rat (2).'
  T['Kill Telvanni Sewer Rat.'] = 'Uccidi Telvanni Sewer Rat.'
  T['Kill Teris Raledran.'] = 'Uccidi Teris Raledran.'
  T['Kill Thanelen Velas at the Council Club in Balmora.'] =
    'Uccidi Thanelen Velas al Council Club di Balmora.'
  T['Kill Thanelen Velas.'] = 'Uccidi Thanelen Velas.'
  T['Kill Tharsten Heart-Fang.'] = 'Uccidi Tharsten Heart-Fang.'
  T['Kill The Udyrfrykte.'] = 'Uccidi The Udyrfrykte.'
  T['Kill Thelsa Dral.'] = 'Uccidi Thelsa Dral.'
  T['Kill Therana.'] = 'Uccidi Therana.'
  T['Kill Thoronor.'] = 'Uccidi Thoronor.'
  T['Kill Thrud.'] = 'Uccidi Thrud.'
  T['Kill Tirer Belvayn.'] = 'Uccidi Tirer Belvayn.'
  T['Kill Tongue-Toad.'] = 'Uccidi Tongue-Toad.'
  T['Kill Toralf.'] = 'Uccidi Toralf.'
  T['Kill Toris Saren.'] = 'Uccidi Toris Saren.'
  T['Kill Trebonius Artorius.'] = 'Uccidi Trebonius Artorius.'
  T['Kill Trels Varis.'] = 'Uccidi Trels Varis.'
  T['Kill Trerayna Dalen.'] = 'Uccidi Trerayna Dalen.'
  T['Kill Tsrazami.'] = 'Uccidi Tsrazami.'
  T['Kill Tul.'] = 'Uccidi Tul.'
  T['Kill Tymvaul.'] = 'Uccidi Tymvaul.'
  T['Kill Ulath-Pal.'] = 'Uccidi Ulath-Pal.'
  T['Kill Uleni Heleran.'] = 'Uccidi Uleni Heleran.'
  T['Kill Ulyne Henim.'] = 'Uccidi Ulyne Henim.'
  T['Kill Urvel Dulni.'] = 'Uccidi Urvel Dulni.'
  T['Kill Vadusa Sathryon.'] = 'Uccidi Vadusa Sathryon.'
  T['Kill Valgeir.'] = 'Uccidi Valgeir.'
  T["Kill Variner's Ghost."] = "Uccidi Variner's Ghost."
  T['Kill Varona Nelas.'] = 'Uccidi Varona Nelas.'
  T['Kill Varus Vantinius.'] = 'Uccidi Varus Vantinius.'
  T['Kill Vedelea Othril.'] = 'Uccidi Vedelea Othril.'
  T['Kill Velyna Seran.'] = 'Uccidi Velyna Seran.'
  T['Kill Viatrix Petilia.'] = 'Uccidi Viatrix Petilia.'
  T['Kill Vorar Helas.'] = 'Uccidi Vorar Helas.'
  T['Kill Warchief Durgoc.'] = 'Uccidi Warchief Durgoc.'
  T['Kill Warchief Kurog.'] = 'Uccidi Warchief Kurog.'
  T['Kill Werewolf.'] = 'Uccidi Werewolf.'
  T['Kill Yarnar.'] = 'Uccidi Yarnar.'
  T['Kill Yngling Half-Troll.'] = 'Uccidi Yngling Half-Troll.'
  T['Kill Zabamund.'] = 'Uccidi Zabamund.'
  T['Kill Zallay Subaddamael.'] = 'Uccidi Zallay Subaddamael.'
  T['Kill Zennammu.'] = 'Uccidi Zennammu.'
  T["Kill a bull netch near Balur Salvu's house (Ascadian Isles, south of Pelagiad) for netch leather and bring it to Synnolian Tunifus."] =
    'Uccidi un netch maschio vicino alla casa di Balur Salvu (Ascadian Isles, a sud di Pelagiad) per il cuoio di netch e portalo a Synnolian Tunifus.'
  T['Kill all eight grahls in the Caverns of Karstaag; then talk to Krish.'] =
    'Uccidi tutti gli otto grahl nelle Caverns of Karstaag; poi parla con Krish.'
  T['Kill all four smugglers (Dudley, Larisus Dergius, Ralos Othrenim, Thervam Drelas) in Yasamsi cave, south along the road from Hla Oad.'] =
    'Uccidi tutti e quattro i contrabbandieri (Dudley, Larisus Dergius, Ralos Othrenim, Thervam Drelas) nella grotta di Yasamsi, a sud lungo la strada da Hla Oad.'
  T['Kill an Ash Ghoul in Yakin while holding a grand soul gem (or use the scroll Skink gave you).'] =
    "Uccidi un Ghoul di cenere a Yakin tenendo una grande gemma dell'anima (o usa la pergamena che ti ha dato Skink)."
  T['Kill rats in the underworks of a Vivec canton for five rat meat and bring it to Synnolian Tunifus.'] =
    'Uccidi dei ratti nei sotterranei di un cantone di Vivec per avere cinque pezzi di carne di ratto e portali a Synnolian Tunifus.'
  T['Kill scribs (Shulk Egg Mine, southwest of Balmora, or any scrib) for five scrib jelly and bring it to Synnolian Tunifus.'] =
    'Uccidi degli scrib (Shulk Egg Mine, a sud-ovest di Balmora, o qualsiasi scrib) per cinque gelatine di scrib e portale a Synnolian Tunifus.'
  T['Kill the Kwama queen in the Inanius egg mine.'] =
    'Uccidi la regina kwama nella miniera di uova di Inanius.'
  T["Kill the Scamp in Huleen's hut in Maar Gan, then talk to Listien Bierles."] =
    'Uccidi Scamp nella capanna di Huleen a Maar Gan, poi parla con Listien Bierles.'
  T["Kill the bandit Gaban in Telvayn Ancestral Tomb, south of Drulene Falen's herd."] =
    'Uccidi il bandito Gaban nella Telvayn Ancestral Tomb, a sud della mandria di Drulene Falen.'
  T['Kill the bandit Glaum in Telvayn Ancestral Tomb.'] =
    'Uccidi il bandito Glaum nella Telvayn Ancestral Tomb.'
  T['Kill the blighted game rats in the basement of Yngling Manor (St. Olms, Vivec) but spare the healthy ones.'] =
    'Uccidi i ratti da cacciagione infetti dalla piaga nel seminterrato di Villa Yngling (St. Olms, Vivec), ma risparmia quelli sani.'
  T['Kill the diseased shalk in the Ashimanu Mine.'] = 'Uccidi lo shalk malato nella Ashimanu Mine.'
  T['Kill the four Spriggans at the grove at the east end of the colony.'] =
    "Uccidi i quattro Spriggan nel boschetto all'estremità est della colonia."
  T['Kill the giant betty netch near Gnaar Mok.'] = 'Uccidi la grande netch femmina vicino a Gnaar Mok.'
  T['Kill the giant bull netch near Gnaar Mok.'] = 'Uccidi il grande netch maschio vicino a Gnaar Mok.'
  T['Kill the goblin warchiefs in the Tears of Amun-Shae (Godsreach sewers).'] =
    'Uccidi i capi guerrieri goblin nelle Tears of Amun-Shae (fogne di Godsreach).'
  T['Kill the goblin warchiefs in the Tears of Amun-Shae.'] =
    'Uccidi i capi guerrieri goblin nelle Tears of Amun-Shae.'
  T["Kill the kagouti pack leader in the den between Ald'ruhn and Gnisis."] =
    "Uccidi il capobranco dei kagouti nella tana tra Ald'ruhn e Gnisis."
  T["Kill the mad lord Arethan Mandas (or restore him with Delyna's locket)."] =
    'Uccidi il signore pazzo Arethan Mandas (o fallo rinsavire con il medaglione di Delyna).'
  T['Kill the necromancer Delvam Andarys in Mawia.'] = 'Uccidi il negromante Delvam Andarys a Mawia.'
  T["Kill the other Ienith brother in the basement of Dren's Villa (Ranes does not exist until you attack Navil or Galos Farethi, then appears behind you)."] =
    "Uccidi l'altro fratello Ienith nel seminterrato della Villa di Dren (Ranes non esiste finché non attacchi Navil o Galos Farethi, poi compare alle tue spalle)."
  T['Kill the other one of the pair in the temporary Telvanni housing in Vivec.'] =
    "Uccidi l'altro della coppia negli alloggi temporanei Telvanni a Vivec."
  T['Kill the rieklings that are attacking the bear, but do not hurt the bear.'] =
    "Uccidi i riekling che attaccano l'orso, ma non fare del male all'orso."
  T["Kill the strange man in Gindrala Hleran's house in Ald'ruhn."] =
    "Uccidi lo strano uomo nella casa di Gindrala Hleran ad Ald'ruhn."
  T["Kill the thief Drarel Andus in Ralen Tilvur's shop."] =
    'Uccidi il ladro Drarel Andus nel negozio di Ralen Tilvur.'
  T['Kill the three assassins.'] = 'Uccidi i tre assassini.'
  T["Kill the two mudcrabs southwest of Drulene Falen's herd."] =
    'Uccidi i due granchi del fango a sud-ovest della mandria di Drulene Falen.'
  T['Kill the vampire Raxle Berne in the Galom Daeus observatory.'] =
    "Uccidi il vampiro Raxle Berne nell'osservatorio di Galom Daeus."
  T['Krish will let you into the castle once the grahls are dead.'] =
    'Krish ti farà entrare nel castello quando i grahl saranno morti.'
  T['Larienna fell. Report to Hrundi at Wolverine Hall.'] =
    'Larienna è caduta. Fai rapporto a Hrundi a Wolverine Hall.'
  T['Lead Dandsa out of Abernanit by the cave entrance on the coast near Gnaar Mok.'] =
    "Guida Dandsa fuori da Abernanit attraverso l'ingresso della grotta sulla costa vicino a Gnaar Mok."
  T['Lead Din to Mehra Drora in the Gnisis temple.'] = 'Guida Din da Mehra Drora nel tempio di Gnisis.'
  T['Lead Drerel Indaren back to his wife Falanu.'] = 'Riporta Drerel Indaren da sua moglie Falanu.'
  T['Lead Edras Oril to Thoronor.'] = 'Guida Edras Oril da Thoronor.'
  T['Lead Hannat Zainsubani out of the Mamaea caverns to the exterior door.'] =
    'Guida Hannat Zainsubani fuori dalle caverne di Mamaea fino alla porta esterna.'
  T['Lead Itermerel to the Halfway Tavern in Pelagiad.'] = 'Guida Itermerel alla Halfway Tavern di Pelagiad.'
  T['Lead Krish (he follows you) through the castle to the throne room and ask Dulk about the dead horkers.'] =
    'Guida Krish (ti segue) attraverso il castello fino alla sala del trono e chiedi a Dulk degli horker morti.'
  T['Lead Malexa out of the shrine and back to her husband Sason.'] =
    'Guida Malexa fuori dal santuario e riportala da suo marito Sason.'
  T['Lead Malexa to her husband Sason.'] = 'Guida Malexa da suo marito Sason.'
  T['Lead Ragash out of Arvs-Drelen through the tower door in Gnisis.'] =
    'Porta Ragash fuori da Arvs-Drelen attraverso la porta della torre a Gnisis.'
  T['Leave a 100 gold donation at the Palace shrine in Vivec.'] =
    "Lascia un'offerta di 100 d'oro al santuario del Palazzo a Vivec."
  T['Leave the Karstangz-Bcharn and go back to Mournhold.'] =
    'Lascia il Karstangz-Bcharn e torna a Mournhold.'
  T['Let Sanvyn Llethri fight you and beat you; do not kill him.'] =
    'Lascia che Sanvyn Llethri ti combatta e ti batta; non ucciderlo.'
  T['Look into the rats: find the Khajiit Shunari Eye-Fly in the Temple Gardens of Old Mournhold.'] =
    'Indaga sui ratti: trova il Khajiit Shunari Eye-Fly nei Giardini del Tempio della Vecchia Mournhold.'
  T['Lucan Ostorius will appear next to you (spawned by a script) when its trigger fires; deal with it then.'] =
    'Lucan Ostorius comparirà accanto a te (generato da uno script) quando scatta la sua condizione; occupatene allora.'
  T['Meanwhile ask Torasa Aram at the Museum of Artifacts (Godsreach) about compensation for the shield.'] =
    'Nel frattempo chiedi a Torasa Aram al Museo degli Artefatti (Godsreach) di compensation per lo scudo.'
  T['Meet Gidar Verothan on the dock south of Fort Frostmoth and tell him you are ready to go.'] =
    'Incontra Gidar Verothan sul molo a sud di Fort Frostmoth e digli che sei ready to go.'
  T["Mossanon is upstairs in Volmyni Dral's house near Wolverine Hall, Sadrith Mora (hints: Shazgob, Okan-Shei, Flacassia, Iniel, any Dunmer woman there). Promise secrecy to get 2500 gold."] =
    "Mossanon è al piano di sopra nella casa di Volmyni Dral vicino a Wolverine Hall, Sadrith Mora (indizi: Shazgob, Okan-Shei, Flacassia, Iniel, qualsiasi donna Dunmer lì). Prometti il silenzio per avere 2500 d'oro."
  T['Nine-Toes (Balmora) gives moon sugar to low-level Blades members.'] =
    'Nine-Toes (Balmora) dà dello zucchero lunare ai membri delle Lame di basso livello.'
  T['Nothing can be located for this step (the script that advances it is not attached to anything); keep playing the quest.'] =
    'Non si può localizzare niente per questo passo (lo script che lo fa avanzare non è collegato a nulla); continua a giocare la missione.'
  T['Nothing to do here; carry on with the main quest. This entry closes when Dagoth Ur falls.'] =
    'Niente da fare qui; prosegui con la missione principale. Questa voce si chiude quando cade Dagoth Ur.'
  T["Offer four Daedra's Hearts at the Statue of Malacath in the Dagon Fel shrine."] =
    'Offri quattro Cuori di Daedra a Statue of Malacath nel santuario di Dagon Fel.'
  T['Offer muck at the Fields of Kummu shrine.'] = 'Offri della melma al santuario dei Fields of Kummu.'
  T['On Holamayan, speak to Vevrana Aryon.'] = 'A Holamayan, parla con Vevrana Aryon.'
  T['Once you know it is Nammu, take the Ring of the Wind from Galmis Dren and bring it to Lalatia Varian.'] =
    'Una volta scoperto che si tratta di Nammu, prendi Ring of the Wind da Galmis Dren e portalo a Lalatia Varian.'
  T["Open the chest under Fadila's house in Hla Oad with Murudius' key and take the 800 gold."] =
    "Apri lo scrigno sotto la casa di Fadila a Hla Oad con la chiave di Murudius e prendi gli 800 d'oro."
  T["Open the trapdoor in Nedhelas' house and destroy the ghost below (enchanted or silver weapon, or spells)."] =
    "Apri la botola nella casa di Nedhelas e distruggi il fantasma di sotto (arma incantata o d'argento, oppure incantesimi)."
  T['Optional harder route: kill Carecalmo and his bodyguard Meryaran in the shrine, then report to Lalatia.'] =
    'Percorso facoltativo più difficile: uccidi Carecalmo e la sua guardia del corpo Meryaran nel santuario, poi fai rapporto a Lalatia.'
  T['Optional: ask Balur Salvu to teach you about local plants.'] =
    'Facoltativo: chiedi a Balur Salvu di insegnarti qualcosa sulle piante locali.'
  T['Optional: ask Chaplain Ogrul for the restoration spell he owes you.'] =
    "Facoltativo: chiedi a Chaplain Ogrul l'incantesimo di recupero che ti deve."
  T['Optional: give Chaplain Ogrul in Fort Darius (Gnisis) the four Restore Health potions you were given, to learn a spell.'] =
    'Facoltativo: dai a Chaplain Ogrul a Fort Darius (Gnisis) le quattro pozioni di Ripristino salute che ti hanno dato, per imparare un incantesimo.'
  T['Optionally talk to Tenyeminwe for her scrolls.'] =
    'Facoltativo: parla con Tenyeminwe per le sue pergamene.'
  T['Or challenge him to the duel.'] = 'Oppure sfidalo a duello.'
  T["Or keep Antonius' secret."] = 'Oppure mantieni il segreto di Antonius.'
  T['Or kill Tymvaul.'] = 'Oppure uccidi Tymvaul.'
  T['Or kill her if she will not leave.'] = 'Oppure uccidila se non vuole andarsene.'
  T['Or kill him (no reward from Falco).'] = 'Oppure uccidilo (nessuna ricompensa da Falco).'
  T["Or kill the dwarven spirit haunting Jeanne's shop."] =
    'Oppure uccidi lo spirito nanico che infesta il negozio di Jeanne.'
  T['Or pay the 200 gold yourself and hand it over to Eydis Fire-Eye.'] =
    "Oppure paga tu i 200 d'oro e consegnali a Eydis Fire-Eye."
  T['Or pay the 2000 gold yourself to Ranis Athrys.'] = "Oppure paga tu i 2000 d'oro a Ranis Athrys."
  T['Pay Calvus Horatius 250 gold again to renew the 30-day contract.'] =
    "Paga di nuovo 250 d'oro a Calvus Horatius per rinnovare il contratto di 30 giorni."
  T['Pay Manat Shimmabadas the 5 drake ransom.'] = 'Paga a Manat Shimmabadas il riscatto di 5 drake.'
  T['Pay the rent yourself: give Odral Helvi the 100 gold.'] =
    "Paga tu l'affitto: dai a Odral Helvi i 100 d'oro."
  T['Persuade Din to follow you to the healer in Gnisis.'] = 'Convinci Din a seguirti dal guaritore a Gnisis.'
  T['Persuade Orvas Dren to step aside as head of the Camonna Tong.'] =
    'Convinci Orvas Dren a farsi da parte come capo di Camonna Tong.'
  T["Persuade Rolasa Oren in Vivec's Market Canton to buy Hlaalu guar hides."] =
    'Convinci Rolasa Oren nel Cantone del Mercato di Vivec a comprare guar hides degli Hlaalu.'
  T["Persuade Tanusea Veloth in the Vivec arena pit to go to the Corprusarium (quote Saryoni's Sermons)."] =
    "Convinci Tanusea Veloth nella fossa dell'arena di Vivec ad andare al Corprusarium (cita Saryoni's Sermons)."
  T['Persuade Tymvaul to give you the Mantle of Woe.'] = 'Convinci Tymvaul a darti Mantle of Woe.'
  T["Pick five marshmerrow (it grows around Balur Salvu's farm south of Pelagiad and in the Ascadian Isles/Bitter Coast swamps) and take them to Synnolian Tunifus in Ebonheart."] =
    'Cogli cinque marshmerrow (crescono attorno alla fattoria di Balur Salvu a sud di Pelagiad e nelle paludi di Ascadian Isles/Bitter Coast) e portali a Synnolian Tunifus a Ebonheart.'
  T["Pick five willow anther from the flowers around Gurak gro-Bagrat's house on the mainland just north of Vivec's Foreign Quarter, then bring them to Synnolian Tunifus."] =
    'Cogli cinque antere di salice dai fiori attorno alla casa di Gurak gro-Bagrat sulla terraferma appena a nord del Quartiere Straniero di Vivec, poi portale a Synnolian Tunifus.'
  T['Pilgrimage of Courtesy: Puzzle Canal shrine in Vivec (give Krazzt a silver longsword first).'] =
    "Pellegrinaggio della Cortesia: santuario del Puzzle Canal a Vivec (prima dai a Krazzt una spada lunga d'argento)."
  T['Pilgrimage of Daring: Shrine to Stop the Moon in Vivec (levitation potion).'] =
    "Pellegrinaggio dell'Audacia: Shrine to Stop the Moon a Vivec (pozione di levitazione)."
  T['Pilgrimage of Generosity: Palace shrine in Vivec (100 gold).'] =
    "Pellegrinaggio della Generosità: santuario del Palazzo a Vivec (100 d'oro)."
  T['Pilgrimage of Humility: Fields of Kummu shrine (muck).'] =
    "Pellegrinaggio dell'Umiltà: santuario dei Fields of Kummu (melma)."
  T['Pilgrimage of Justice: Shrine of the Mask in Gnisis (Cure Common Disease potion).'] =
    'Pellegrinaggio della Giustizia: Shrine of the Mask a Gnisis (pozione Cura malattie comuni).'
  T['Pilgrimage of Pride: Ghostgate shrine (soul gem).'] =
    "Pellegrinaggio dell'Orgoglio: santuario di Ghostgate (gemma dell'anima)."
  T['Pilgrimage of Valor: Koal Cave shrine (Dreugh wax).'] =
    'Pellegrinaggio del Valore: santuario di Koal Cave (cera di dreugh).'
  T["Press 'Ten-Tongues' Weerhat about his scroll offers."] =
    "Insisti con 'Ten-Tongues' Weerhat sulle sue offerte di pergamene."
  T['Press Manwe again about the dues until she pays.'] = 'Insisti con Manwe sulle quote finché non paga.'
  T['Pretend to escort the messenger, but lead him to Hroldar, whose wolves will kill him.'] =
    'Fingi di scortare il messaggero, ma portalo da Hroldar, i cui lupi lo uccideranno.'
  T["Put Enamor and the note into Salyn Sarethi's chest in the Tower of Dusk, Ghostgate."] =
    'Metti Enamor e il biglietto nello scrigno di Salyn Sarethi nella Tower of Dusk, Ghostgate.'
  T['Put down the slave rebellion in the Abebaal Egg Mine by killing the slave leader Eleedal-Lei.'] =
    'Sedare la rivolta degli schiavi nella Abebaal Egg Mine uccidendo il loro capo Eleedal-Lei.'
  T['Put the Heart of the Wolf into the body of the innocent (open the corpse and place it inside), then talk to Ettiene.'] =
    "Metti il Cuore del Lupo nel corpo dell'innocente (apri il cadavere e mettilo dentro), poi parla con Ettiene."
  T["Put the fake soul gem in Galbedir's desk upstairs in the Balmora Mages Guild."] =
    "Metti la falsa gemma dell'anima nella scrivania di Galbedir al piano di sopra della Gilda dei Maghi di Balmora."
  T["Question Varvur Sarethi in the Sarethi Guard Quarters (Sarethi Manor, Ald'ruhn) about Bralen Carvaren."] =
    "Interroga Varvur Sarethi negli alloggi delle guardie Sarethi (Villa Sarethi, Ald'ruhn) su Bralen Carvaren."
  T["Quote Saryoni's Sermons to Tanusea Veloth in the Vivec arena pit."] =
    "Cita Saryoni's Sermons a Tanusea Veloth nella fossa dell'arena di Vivec."
  T['Ranes Ienith will appear next to you (spawned by a script) when its trigger fires; deal with it then.'] =
    'Ranes Ienith comparirà accanto a te (generato da uno script) quando scatta la sua condizione; occupatene allora.'
  T['Report the failure to Balen Andrano.'] = 'Riferisci il fallimento a Balen Andrano.'
  T['Report to Aryon.'] = 'Fai rapporto a Aryon.'
  T['Report to Athyn Sarethi.'] = 'Fai rapporto a Athyn Sarethi.'
  T["Report to Caius Cosades in Balmora with the three informants' notes."] =
    'Fai rapporto a Caius Cosades a Balmora con gli appunti dei tre informatori.'
  T['Report to Crassius Curio.'] = 'Fai rapporto a Crassius Curio.'
  T['Report to Dhaunayne Aundae in Ashmelech.'] = 'Fai rapporto a Dhaunayne Aundae ad Ashmelech.'
  T['Report to Dovor Oren about Suldreni Salandas.'] = 'Fai rapporto a Dovor Oren su Suldreni Salandas.'
  T['Report to Edryno Arethi.'] = 'Fai rapporto a Edryno Arethi.'
  T['Report to Endryn Llethan in the Vivec High Fane.'] =
    "Fai rapporto a Endryn Llethan nell'Alto Tempio di Vivec."
  T['Report to Eno Hlaalu in the Vivec arena hideout.'] =
    "Fai rapporto a Eno Hlaalu nel nascondiglio dell'arena di Vivec."
  T['Report to Faral Retheran.'] = 'Fai rapporto a Faral Retheran.'
  T['Report to Felisa Ulessen.'] = 'Fai rapporto a Felisa Ulessen.'
  T['Report to Frald the White in the Ebonheart Hawkmoth garrison.'] =
    'Fai rapporto a Frald the White nella guarnigione Hawkmoth di Ebonheart.'
  T['Report to Garisa Llethri.'] = 'Fai rapporto a Garisa Llethri.'
  T['Report to General Darius in the Madach Tradehouse, Gnisis.'] =
    'Fai rapporto al Generale Darius al Madach Tradehouse, Gnisis.'
  T['Report to Kaye once the witch is dead.'] = 'Fai rapporto a Kaye quando la strega è morta.'
  T['Report to Lalatia Varian in Ebonheart (keep the Ice Blade if you found it).'] =
    "Fai rapporto a Lalatia Varian a Ebonheart (tieni la Lama di Ghiaccio se l'hai trovata)."
  T['Report to Lloros Sarano.'] = 'Fai rapporto a Lloros Sarano.'
  T['Report to Neminda.'] = 'Fai rapporto a Neminda.'
  T['Report to Nileno Dorvayn.'] = 'Fai rapporto a Nileno Dorvayn.'
  T['Report to Radd Hard-Heart at Fort Moonmoth.'] = 'Fai rapporto a Radd Hard-Heart a Fort Moonmoth.'
  T['Report to Raven Omayn in the Sadrith Mora council house.'] =
    'Fai rapporto a Raven Omayn nella casa del consiglio di Sadrith Mora.'
  T["Report to Skink-in-Tree's-Shade at Wolverine Hall."] =
    "Fai rapporto a Skink-in-Tree's-Shade a Wolverine Hall."
  T['Report to Tharer Rotheloth in the Molag Mar temple.'] =
    'Fai rapporto a Tharer Rotheloth nel tempio di Molag Mar.'
  T['Report to Theldyn Virith.'] = 'Fai rapporto a Theldyn Virith.'
  T["Report to Tuls Valen in the Ald'ruhn temple and choose 'No. I had to use it.' (the other answer is bugged and never completes the quest)."] =
    "Fai rapporto a Tuls Valen nel tempio di Ald'ruhn e scegli 'No. I had to use it.' (l'altra risposta ha un bug e non completa mai la missione)."
  T["Report to Tuls Valen in the Ald'ruhn temple."] = "Fai rapporto a Tuls Valen nel tempio di Ald'ruhn."
  T['Rest or wait; Hircine will contact you.'] = 'Riposa o attendi; Hircine ti contatterà.'
  T["Return Julielle Aumine's amulet (carried by Ralos Othrenim) to Okur in Hla Oad."] =
    "Restituisci l'amuleto di Julielle Aumine (lo porta Ralos Othrenim) a Okur a Hla Oad."
  T['Return to Aryon (Tel Vos) to be named Archmagister.'] =
    'Torna da Aryon (Tel Vos) per essere nominato Arcimagistro.'
  T["Return to Athyn Sarethi in Ald'ruhn to be named Hortator of House Redoran."] =
    "Torna da Athyn Sarethi ad Ald'ruhn per essere nominato Hortator della Casata Redoran."
  T['Return to Crassius Curio in Vivec (Hlaalu Plaza) with gold or a kiss for his vote; he then names you Hortator.'] =
    "Torna da Crassius Curio a Vivec (Piazza Hlaalu) con dell'oro o un bacio per il suo voto; poi ti nomina Hortator."
  T["Return to Huleen's hut and speak with Listien Bierles."] =
    'Torna alla capanna di Huleen e parla con Listien Bierles.'
  T['Return to Lalatia Varian in the Ebonheart chapels.'] =
    'Torna da Lalatia Varian nelle cappelle di Ebonheart.'
  T['Return to Master Aryon in Tel Vos to be named Hortator of House Telvanni.'] =
    'Torna dal Maestro Aryon a Tel Vos per essere nominato Hortator della Casata Telvanni.'
  T['Return to Nevena Ules in Ules Manor (near Suran) once Orvas Dren is dealt with.'] =
    'Torna da Nevena Ules a Villa Ules (vicino a Suran) dopo esserti occupato di Orvas Dren.'
  T['Return to Sinnammu Mirpal in the Ahemmusa camp and ask her to accompany you to Ald Daedroth.'] =
    "Torna da Sinnammu Mirpal all'accampamento Ahemmusa e chiedile di accompany you ad Ald Daedroth."
  T['Return to Ulfgar in Brodir Grove when ready and fight him; his death sends him to Sovngarde.'] =
    'Torna da Ulfgar a Brodir Grove quando sei pronto e combatti con lui; la sua morte lo manda a Sovngarde.'
  T['Return to Velanda Omani in Omani Manor (Elmas island) once Orvas Dren is dealt with.'] =
    'Torna da Velanda Omani a Villa Omani (isola di Elmas) dopo esserti occupato di Orvas Dren.'
  T['Return to the Altar to Mephala in the Morag Tong hideout under the Vivec arena.'] =
    "Torna da Altar to Mephala nel nascondiglio della Morag Tong sotto l'arena di Vivec."
  T['Return to the Facility Cavern; Azura will appear.'] = 'Torna nella Facility Cavern; comparirà Azura.'
  T['Return to the Statue of Azura and hear her out.'] = 'Torna da Statue of Azura e ascolta cosa ha da dire.'
  T['Return to the Wind Stone beside the Harstrad River and activate it.'] =
    "Torna da Wind Stone accanto all'Harstrad River e attivalo."
  T['Rithleen (Balmora) gives armor to sell to low-level Blades members.'] =
    "Rithleen (Balmora) dà un'armatura da vendere ai membri delle Lame di basso livello."
  T["Search Hlaalo Manor in Balmora and ask the servant Uryne Nirith about the murderer's description."] =
    "Perquisisci Villa Hlaalo a Balmora e chiedi al servitore Uryne Nirith di murderer's description."
  T["Search Sadri Manor below the trap door; Tadera Andules' body lies there."] =
    'Perquisisci Villa Sadri sotto la botola; lì giace il corpo di Tadera Andules.'
  T['Sell the three raw ebony Cunius gave you to a merchant to raise 500 gold, then give it to Iulus Truptor.'] =
    "Vendi a un mercante i tre pezzi di ebano grezzo che ti ha dato Cunius per raccogliere 500 d'oro, poi dalli a Iulus Truptor."
  T['Shoot Falco with the poisoned arrow before the guards return.'] =
    'Colpisci Falco con la freccia avvelenata prima che tornino le guardie.'
  T["Shortcut: keep Mossanon's gold and give Iulus Truptor 1000 gold yourself."] =
    "Scorciatoia: tieni l'oro di Mossanon e dai tu stesso 1000 d'oro a Iulus Truptor."
  T['Sjorvar Horse-Mouth (Balmora) gives a tip to low-level Blades members.'] =
    'Sjorvar Horse-Mouth (Balmora) dà un consiglio ai membri delle Lame di basso livello.'
  T['Sleep (rest) in a bed or camp anywhere except the Seyda Neen census office; a Dark Brotherhood assassin may ambush you.'] =
    "Dormi (riposa) in un letto o accampati ovunque tranne l'ufficio del censimento di Seyda Neen; un assassino della Confraternita Oscura potrebbe tenderti un agguato."
  T['Sleep (rest) in a bed; this happens while you sleep.'] =
    'Dormi (riposa) in un letto; succede mentre dormi.'
  T["Sleep (rest) in a bed; werewolves will carry you to Hircine's Hunt."] =
    'Dormi (riposa) in un letto; i lupi mannari ti porteranno alla Caccia di Hircine.'
  T["Slip into Balyn Omavel's house in Balmora unseen (trapdoor on the roof) and put the poison in his cauldron."] =
    'Entra senza farti vedere nella casa di Balyn Omavel a Balmora (botola sul tetto) e metti il veleno nel suo calderone.'
  T["Sneak into Jeanne's bedroom in her Vivec shop and put the Dwemer bone in the chest without being seen."] =
    "Intrufolati nella camera da letto di Jeanne nel suo negozio a Vivec e metti l'osso dwemer nello scrigno senza farti vedere."
  T["Speak to Archcanon Saryoni in his quarters (back door from the Hall of Wisdom in the Vivec Temple canton) about the Temple's doctrine."] =
    "Parla con l'Arcicanonico Saryoni nei suoi alloggi (porta sul retro dalla Sala della Saggezza nel cantone del Tempio di Vivec) di Temple's doctrine."
  T["Speak to Athyn Sarethi in Sarethi Manor, Ald'ruhn, to be named Archmaster."] =
    "Parla con Athyn Sarethi a Villa Sarethi, Ald'ruhn, per essere nominato Arcimaestro."
  T['Speak to Baladas Demnevanni at the top of Arvs-Drelen, Gnisis, and persuade him to free Ragash.'] =
    'Parla con Baladas Demnevanni in cima ad Arvs-Drelen, Gnisis, e convincilo a liberare Ragash.'
  T["Speak to Galsa Andrano, a healer in Almalexia's Temple, about discontent in the Temple."] =
    'Parla con Galsa Andrano, una guaritrice del Tempio di Almalexia, di discontent in the Temple.'
  T['Speak to Joncis Dalomax once both captors are dead.'] =
    'Parla con Joncis Dalomax quando entrambi i carcerieri sono morti.'
  T['Speak to Karrod (Winged Guar or Royal Palace) for his piece of the blade.'] =
    'Parla con Karrod (Winged Guar o Palazzo Reale) per il suo pezzo della lama.'
  T['Speak with Serjo Avon Oran in Oran Manor in Suran.'] = 'Parla con Serjo Avon Oran a Villa Oran a Suran.'
  T['Stay in the tower with the bow readied; Baslod will attack Falco and draw the guards off.'] =
    "Resta nella torre con l'arco pronto; Baslod attaccherà Falco e attirerà via le guardie."
  T['Steal the Droth Dagger from Thendas Manor.'] = 'Ruba il Pugnale Droth da Villa Thendas.'
  T['Still to do: be named Nerevarine by the Ahemmusa (Sinnammu Mirpal).'] =
    'Ancora da fare: essere nominato Nerevarine dagli Ahemmusa (Sinnammu Mirpal).'
  T['Still to do: be named Nerevarine by the Erabenimsun (Manirai).'] =
    'Ancora da fare: essere nominato Nerevarine dagli Erabenimsun (Manirai).'
  T['Still to do: be named Nerevarine by the Urshilaku (Sul-Matuul).'] =
    'Ancora da fare: essere nominato Nerevarine dagli Urshilaku (Sul-Matuul).'
  T['Still to do: be named Nerevarine by the Zainab (Ashkhan Kaushad).'] =
    'Ancora da fare: essere nominato Nerevarine dagli Zainab (Ashkhan Kaushad).'
  T['Still to do: become Hortator of House Hlaalu (start with Crassius Curio in Vivec).'] =
    'Ancora da fare: diventare Hortator della Casata Hlaalu (comincia da Crassius Curio a Vivec).'
  T['Still to do: become Hortator of House Telvanni (Master Aryon in Tel Vos).'] =
    'Ancora da fare: diventare Hortator della Casata Telvanni (Maestro Aryon a Tel Vos).'
  T['Strike the Heart of Lorkhan with Sunder, then with Keening.'] =
    'Colpisci Heart of Lorkhan con Sunder, poi con Keening.'
  T['Strike the hollow stalagmites to repeat the notes.'] =
    'Colpisci le stalagmiti cave per ripetere le note.'
  T['Surane Leoriane (Caldera) gives a tip to low-level Blades members.'] =
    'Surane Leoriane (Caldera) dà un consiglio ai membri delle Lame di basso livello.'
  T["Take Adusamsi's ring from Llaren Terano (Rotheran arena; he also carries the Ice Blade) and give it back to her."] =
    "Prendi l'anello di Adusamsi da Llaren Terano (arena di Rotheran; ha anche la Lama di Ghiaccio) e restituiscilo a lei."
  T["Take Avon Oran's bribe or not, the queen of the Inanius egg mine still has to die."] =
    'Che tu accetti o meno la mazzetta di Avon Oran, la regina della miniera di uova di Inanius deve comunque morire.'
  T['Take Chimarvamidium to Sirilonwe in the Vivec Mages Guild.'] =
    'Porta Chimarvamidium a Sirilonwe nella Gilda dei Maghi di Vivec.'
  T['Take Gambolpuddy from the antechamber of Ald Daedroth to the Statue of Sheogorath in the inner shrine.'] =
    "Porta Gambolpuddy dall'anticamera di Ald Daedroth a Statue of Sheogorath nel santuario interno."
  T['Take Keening from Dagoth Odros in Citadel Odrosal.'] =
    'Prendi Keening da Dagoth Odros nella Cittadella Odrosal.'
  T['Take Keening from Dagoth Odros in Gate Citadel Odrosal.'] =
    'Prendi Keening da Dagoth Odros nella Cittadella della Porta di Odrosal.'
  T["Take Mossanon's 2500 gold to Canctunian Ponius (East Empire Company Hall, Ebonheart)."] =
    "Porta i 2500 d'oro di Mossanon a Canctunian Ponius (Sala della Compagnia dell'Impero Orientale, Ebonheart)."
  T["Take Nads Tharen's key from his home in St. Delyn Canal South-Two to Stacey."] =
    'Porta la chiave di Nads Tharen da casa sua a St. Delyn Canal South-Two a Stacey.'
  T["Take Sheogorath's Signet Ring back to the Statue of Azura in her shrine."] =
    "Riporta Sheogorath's Signet Ring a Statue of Azura nel suo santuario."
  T['Take Sunder from Dagoth Vemyn in Citadel Vemynal.'] =
    'Prendi Sunder da Dagoth Vemyn nella Cittadella Vemynal.'
  T['Take Sunder from Dagoth Vemyn in Gate Citadel Vemynal.'] =
    'Prendi Sunder da Dagoth Vemyn nella Cittadella della Porta di Vemynal.'
  T["Take Tarer's book to Trebonius Artorius in the Vivec Mages Guild."] =
    'Porta il libro di Tarer a Trebonius Artorius nella Gilda dei Maghi di Vivec.'
  T["Take Wraithguard from Vivec's body to Yagrum Bagarn in the Tel Fyr Corprusarium."] =
    'Porta Wraithguard dal corpo di Vivec a Yagrum Bagarn nel Corprusarium di Tel Fyr.'
  T["Take Yngling Half-Troll's ledger from the manor basement to Stacey."] =
    'Porta il registro di Yngling Mezzo-Troll dal seminterrato della villa a Stacey.'
  T['Take the 100 gold from Rovone Arvel to Odral Helvi in Caldera.'] =
    "Porta i 100 d'oro di Rovone Arvel a Odral Helvi a Caldera."
  T['Take the Dwemer artifact to Divayth Fyr at Tel Fyr (southwest of Sadrith Mora).'] =
    'Porta il manufatto dwemer a Divayth Fyr a Tel Fyr (a sud-ovest di Sadrith Mora).'
  T["Take the Dwemer bone back out of the chest in Jeanne's bedroom; the ghost vanishes."] =
    "Riprendi l'osso dwemer dallo scrigno nella camera di Jeanne; il fantasma svanisce."
  T['Take the Fork of Horripilation back to the Statue of Sheogorath in the Ihinipalit shrine (St. Delyn underworks, Vivec).'] =
    'Riporta Fork of Horripilation a Statue of Sheogorath nel santuario di Ihinipalit (sotterranei di St. Delyn, Vivec).'
  T["Take the Fork of Horripilation from Big Head's table, then land the killing blow on the giant bull netch (island east of the shack) with the Fork equipped."] =
    "Prendi Fork of Horripilation dal tavolo di Big Head, poi dai il colpo di grazia al grande netch maschio (sull'isola a est della baracca) con il Forcone equipaggiato."
  T['Take the Hlervu Locket from Venim Manor to Braynas Hlervu.'] =
    'Porta Hlervu Locket da Villa Venim a Braynas Hlervu.'
  T['Take the Ring of the Wind from Galmis Dren in the cavern Nammu (west of Tel Aruhn, Sunna Guradan) and bring it to Lalatia Varian.'] =
    'Prendi Ring of the Wind da Galmis Dren nella caverna Nammu (a ovest di Tel Aruhn, Sunna Guradan) e portalo a Lalatia Varian.'
  T['Take the Waters of Life back to the Water Stone and activate it.'] =
    'Riporta le Acque della Vita a Water Stone e attivalo.'
  T["Take the ash statue from Varvur's room in the Sarethi Guard Quarters and ask Varvur about the ash statue."] =
    'Prendi ash statue dalla stanza di Varvur negli alloggi delle guardie Sarethi e chiedi a Varvur di ash statue.'
  T['Take the debt money to Tuveso Beleth.'] = 'Porta i soldi del debito a Tuveso Beleth.'
  T['Take the dispel potion recipe to Tusamircil in the Wolverine Hall Mages Guild.'] =
    'Porta potion recipe di dissoluzione a Tusamircil nella Gilda dei Maghi di Wolverine Hall.'
  T['Take the ebony to Segunivus Mantedius at Fort Buckmoth.'] =
    "Porta l'ebano a Segunivus Mantedius a Fort Buckmoth."
  T['Take the sword Bloodskal from the barrow (optional, just a journal note).'] =
    'Prendi la spada Bloodskal dal tumulo (facoltativo, solo una nota nel diario).'
  T['Talk Elvil Vidron out of his claim in Suran (persuasion may take several tries), or kill him.'] =
    'Convinci Elvil Vidron a Suran a rinunciare alla sua pretesa (la persuasione può richiedere vari tentativi), oppure uccidilo.'
  T['Talk to \'Ten-Tongues\' Weerhat about "Ahnia".'] = 'Parla con \'Ten-Tongues\' Weerhat di "Ahnia".'
  T['Talk to \'Ten-Tongues\' Weerhat about "Special Offers".'] =
    'Parla con \'Ten-Tongues\' Weerhat di "Special Offers".'
  T['Talk to \'Ten-Tongues\' Weerhat about "anonymous writer".'] =
    'Parla con \'Ten-Tongues\' Weerhat di "anonymous writer".'
  T['Talk to Adaves Therayn about "Addhiranirr".'] = 'Parla con Adaves Therayn di "Addhiranirr".'
  T['Talk to Addhiranirr (choose: "Apologize.").'] = 'Parla con Addhiranirr (scegli: "Apologize.").'
  T['Talk to Addhiranirr (choose: "Offer 300 gold to help pay taxes.").'] =
    'Parla con Addhiranirr (scegli: "Offer 300 gold to help pay taxes.").'
  T['Talk to Addhiranirr about "Census and Excise agent".'] =
    'Parla con Addhiranirr di "Census and Excise agent".'
  T['Talk to Addhiranirr about "Sixth House cult".'] = 'Parla con Addhiranirr di "Sixth House cult".'
  T['Talk to Addhiranirr.'] = 'Parla con Addhiranirr.'
  T['Talk to Adusamsi Assurnarairan.'] = 'Parla con Adusamsi Assurnarairan.'
  T['Talk to Aengoth the Jeweler about "Anareren\'s Devil Tanto".'] =
    'Parla con Aengoth the Jeweler di "Anareren\'s Devil Tanto".'
  T['Talk to Aengoth the Jeweler about "Boethiah\'s Pillow Book" (choose: "I found it in Arobar Manor").'] =
    'Parla con Aengoth the Jeweler di "Boethiah\'s Pillow Book" (scegli: "I found it in Arobar Manor").'
  T['Talk to Aengoth the Jeweler about "Boethiah\'s Pillow Book" (choose: "I found it somewhere else").'] =
    'Parla con Aengoth the Jeweler di "Boethiah\'s Pillow Book" (scegli: "I found it somewhere else").'
  T['Talk to Aengoth the Jeweler about "Boethiah\'s Pillow Book".'] =
    'Parla con Aengoth the Jeweler di "Boethiah\'s Pillow Book".'
  T['Talk to Aengoth the Jeweler about "Darts of Judgement" (choose: "Keep the darts").'] =
    'Parla con Aengoth the Jeweler di "Darts of Judgement" (scegli: "Keep the darts").'
  T['Talk to Aengoth the Jeweler about "Darts of Judgement".'] =
    'Parla con Aengoth the Jeweler di "Darts of Judgement".'
  T['Talk to Aengoth the Jeweler about "Redoran Master Helm".'] =
    'Parla con Aengoth the Jeweler di "Redoran Master Helm".'
  T['Talk to Aengoth the Jeweler about "Withershins".'] = 'Parla con Aengoth the Jeweler di "Withershins".'
  T['Talk to Aengoth the Jeweler about "alms for the poor".'] =
    'Parla con Aengoth the Jeweler di "alms for the poor".'
  T['Talk to Aengoth the Jeweler about "scrap metal".'] = 'Parla con Aengoth the Jeweler di "scrap metal".'
  T['Talk to Aeta Wave-Breaker about "family heirlooms".'] =
    'Parla con Aeta Wave-Breaker di "family heirlooms".'
  T['Talk to Aeta Wave-Breaker about "some notorious thieves" (choose: "I don\'t have time to run errands for you now.").'] =
    'Parla con Aeta Wave-Breaker di "some notorious thieves" (scegli: "I don\'t have time to run errands for you now.").'
  T['Talk to Aeta Wave-Breaker about "some notorious thieves" (choose: "I\'ll get your jewels back.").'] =
    'Parla con Aeta Wave-Breaker di "some notorious thieves" (scegli: "I\'ll get your jewels back.").'
  T['Talk to Aeta Wave-Breaker about "some notorious thieves".'] =
    'Parla con Aeta Wave-Breaker di "some notorious thieves".'
  T['Talk to Aeta Wave-Breaker.'] = 'Parla con Aeta Wave-Breaker.'
  T['Talk to Afer Flaccus about "hire guards".'] = 'Parla con Afer Flaccus di "hire guards".'
  T['Talk to Ahnassi about "Her profession" (choose: "Give Ahnassi the gift of friendship. > Continue").'] =
    'Parla con Ahnassi di "Her profession" (scegli: "Give Ahnassi the gift of friendship. > Continue").'
  T['Talk to Ahnassi about "Thieves Guild".'] = 'Parla con Ahnassi di "Thieves Guild".'
  T['Talk to Ahnassi about "share a care" (choose: "Continue").'] =
    'Parla con Ahnassi di "share a care" (scegli: "Continue").'
  T['Talk to Ahnassi about "share a care" (choose: "Express concern, but make no commitment.").'] =
    'Parla con Ahnassi di "share a care" (scegli: "Express concern, but make no commitment.").'
  T['Talk to Ahnassi about "share a care" (choose: "I don\'t know, but I will try.").'] =
    'Parla con Ahnassi di "share a care" (scegli: "I don\'t know, but I will try.").'
  T['Talk to Ahnassi about "share a care" (choose: "Offer to take care of the bad person for Ahnassi.").'] =
    'Parla con Ahnassi di "share a care" (scegli: "Offer to take care of the bad person for Ahnassi.").'
  T['Talk to Ahnassi about "share a care".'] = 'Parla con Ahnassi di "share a care".'
  T['Talk to Ahnassi about "share a gift" (choose: "Continue").'] =
    'Parla con Ahnassi di "share a gift" (scegli: "Continue").'
  T['Talk to Ahnassi about "share a gift" (choose: "Thank Ahnassi for the tip.").'] =
    'Parla con Ahnassi di "share a gift" (scegli: "Thank Ahnassi for the tip.").'
  T['Talk to Ahnassi about "share a gift".'] = 'Parla con Ahnassi di "share a gift".'
  T['Talk to Ajira about "Staff of Magnus".'] = 'Parla con Ajira di "Staff of Magnus".'
  T['Talk to Ajira about "Warlock\'s Ring".'] = 'Parla con Ajira di "Warlock\'s Ring".'
  T['Talk to Ajira about "ceramic bowl".'] = 'Parla con Ajira di "ceramic bowl".'
  T['Talk to Ajira about "fake soul gem".'] = 'Parla con Ajira di "fake soul gem".'
  T['Talk to Ajira about "flowers".'] = 'Parla con Ajira di "flowers".'
  T['Talk to Ajira about "mushrooms".'] = 'Parla con Ajira di "mushrooms".'
  T['Talk to Ajira about "stolen reports".'] = 'Parla con Ajira di "stolen reports".'
  T['Talk to Alarvyne Indalas about "dwarven limeware" (choose: "I can\'t help you.").'] =
    'Parla con Alarvyne Indalas di "dwarven limeware" (scegli: "I can\'t help you.").'
  T['Talk to Alarvyne Indalas about "dwarven limeware" (choose: "I\'ll get the limeware for you.").'] =
    'Parla con Alarvyne Indalas di "dwarven limeware" (scegli: "I\'ll get the limeware for you.").'
  T['Talk to Alarvyne Indalas about "dwarven limeware".'] =
    'Parla con Alarvyne Indalas di "dwarven limeware".'
  T['Talk to Aldam Berendus about "estate".'] = 'Parla con Aldam Berendus di "estate".'
  T['Talk to Aldyne Arenim about "Addhiranirr".'] = 'Parla con Aldyne Arenim di "Addhiranirr".'
  T['Talk to Aleri Aren about "join the Royal Guards" (choose: "Mention your Hlaalu connections.").'] =
    'Parla con Aleri Aren di "join the Royal Guards" (scegli: "Mention your Hlaalu connections.").'
  T['Talk to Almalexia about "Ashstorms in Mournhold".'] = 'Parla con Almalexia di "Ashstorms in Mournhold".'
  T['Talk to Almalexia about "End of Times".'] = 'Parla con Almalexia di "End of Times".'
  T['Talk to Almalexia about "Karstangz-Bcharn".'] = 'Parla con Almalexia di "Karstangz-Bcharn".'
  T['Talk to Almalexia about "Trueflame".'] = 'Parla con Almalexia di "Trueflame".'
  T['Talk to Almalexia about "forge the blade".'] = 'Parla con Almalexia di "forge the blade".'
  T['Talk to Almalexia about "found dead".'] = 'Parla con Almalexia di "found dead".'
  T['Talk to Almalexia about "lesson in power".'] = 'Parla con Almalexia di "lesson in power".'
  T['Talk to Almalexia about "missing Hand" (choose: "Continue > Tamed lightning, please!").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Continue > Tamed lightning, please!").'
  T['Talk to Almalexia about "missing Hand" (choose: "Continue > Uh... nothing for me, right now... but thanks.").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Continue > Uh... nothing for me, right now... but thanks.").'
  T['Talk to Almalexia about "missing Hand" (choose: "Continue > Warm, reflected glory, please!").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Continue > Warm, reflected glory, please!").'
  T['Talk to Almalexia about "missing Hand" (choose: "Continue").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Continue").'
  T['Talk to Almalexia about "missing Hand" (choose: "Protection against paralysis, please!").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Protection against paralysis, please!").'
  T['Talk to Almalexia about "missing Hand" (choose: "Skin like iron, please!").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Skin like iron, please!").'
  T['Talk to Almalexia about "missing Hand" (choose: "Uh... nothing for me, right now... but thanks.").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Uh... nothing for me, right now... but thanks.").'
  T['Talk to Almalexia about "missing Hand" (choose: "Warm, reflected glory, please!").'] =
    'Parla con Almalexia di "missing Hand" (scegli: "Warm, reflected glory, please!").'
  T['Talk to Almalexia about "must be stopped" (choose: "I am prepared to go.").'] =
    'Parla con Almalexia di "must be stopped" (scegli: "I am prepared to go.").'
  T['Talk to Almalexia about "must be stopped".'] = 'Parla con Almalexia di "must be stopped".'
  T['Talk to Almalexia about "task".'] = 'Parla con Almalexia di "task".'
  T['Talk to Almalexia about "twin blades".'] = 'Parla con Almalexia di "twin blades".'
  T['Talk to Almalexia about "you are the one".'] = 'Parla con Almalexia di "you are the one".'
  T['Talk to Alof the Easterner about "Orcs at a Daedric ruin".'] =
    'Parla con Alof the Easterner di "Orcs at a Daedric ruin".'
  T['Talk to Alof the Easterner at his farm northeast of Pelagiad about the orcs.'] =
    'Parla con Alof the Easterner nella sua fattoria a nord-est di Pelagiad degli orchi.'
  T['Talk to Alusaron about "competition".'] = 'Parla con Alusaron di "competition".'
  T['Talk to Alusaron about "get that contract" (choose: "I can\'t help you.").'] =
    'Parla con Alusaron di "get that contract" (scegli: "I can\'t help you.").'
  T['Talk to Alusaron about "get that contract" (choose: "I\'ll get that contract for you.").'] =
    'Parla con Alusaron di "get that contract" (scegli: "I\'ll get that contract for you.").'
  T['Talk to Alusaron about "get that contract".'] = 'Parla con Alusaron di "get that contract".'
  T['Talk to Alvan Llarys about "Elbert Nermarc".'] = 'Parla con Alvan Llarys di "Elbert Nermarc".'
  T['Talk to Alvan Llarys about "Golena Sadri".'] = 'Parla con Alvan Llarys di "Golena Sadri".'
  T['Talk to Alvan Llarys.'] = 'Parla con Alvan Llarys.'
  T['Talk to Alvela Saram about "visit anyone" (choose: "Continue").'] =
    'Parla con Alvela Saram di "visit anyone" (scegli: "Continue").'
  T['Talk to Alven Salas about "Black Jinx".'] = 'Parla con Alven Salas di "Black Jinx".'
  T['Talk to Alvis Teri about "Founder\'s Helm".'] = 'Parla con Alvis Teri di "Founder\'s Helm".'
  T['Talk to Alvura Othrenim about "Sixth House".'] = 'Parla con Alvura Othrenim di "Sixth House".'
  T['Talk to Ama Nin about "Divine Intervention".'] = 'Parla con Ama Nin di "Divine Intervention".'
  T['Talk to Ane Teria about "my story".'] = 'Parla con Ane Teria di "my story".'
  T['Talk to Angaredhel about "Gateway haunting".'] = 'Parla con Angaredhel di "Gateway haunting".'
  T['Talk to Angaredhel about "Hospitality Papers" (choose: "I don\'t have 25 gold.").'] =
    'Parla con Angaredhel di "Hospitality Papers" (scegli: "I don\'t have 25 gold.").'
  T['Talk to Angaredhel about "Hospitality Papers" (choose: "Not at the moment, thank you.").'] =
    'Parla con Angaredhel di "Hospitality Papers" (scegli: "Not at the moment, thank you.").'
  T['Talk to Angaredhel about "Hospitality Papers" (choose: "Yes, I\'ll purchase the papers.").'] =
    'Parla con Angaredhel di "Hospitality Papers" (scegli: "Yes, I\'ll purchase the papers.").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and deliver Uleni\'s Papers. > Fighter Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and deliver Uleni\'s Papers. > Fighter Ring").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and deliver Uleni\'s Papers. > Mage Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and deliver Uleni\'s Papers. > Mage Ring").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and deliver Uleni\'s Papers. > Thief Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and deliver Uleni\'s Papers. > Thief Ring").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and include Uleni\'s name. > Fighter Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and include Uleni\'s name. > Fighter Ring").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and include Uleni\'s name. > Mage Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and include Uleni\'s name. > Mage Ring").'
  T['Talk to Angaredhel about "work" (choose: "Explain what happened, and include Uleni\'s name. > Thief Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Explain what happened, and include Uleni\'s name. > Thief Ring").'
  T['Talk to Angaredhel about "work" (choose: "Fighter Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Fighter Ring").'
  T['Talk to Angaredhel about "work" (choose: "Mage Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Mage Ring").'
  T['Talk to Angaredhel about "work" (choose: "Thief Ring").'] =
    'Parla con Angaredhel di "work" (scegli: "Thief Ring").'
  T['Talk to Angaredhel about "work".'] = 'Parla con Angaredhel di "work".'
  T['Talk to Anhaedra about "taunt the Daedra".'] = 'Parla con Anhaedra di "taunt the Daedra".'
  T['Talk to Anrel about "King Llethan\'s death".'] = 'Parla con Anrel di "King Llethan\'s death".'
  T['Talk to Antonius Nuncius about "shipments stopped arriving" (choose: "I\'ll need to report this to Carius.").'] =
    'Parla con Antonius Nuncius di "shipments stopped arriving" (scegli: "I\'ll need to report this to Carius.").'
  T['Talk to Antonius Nuncius about "shipments stopped arriving" (choose: "Your secret is safe with me.").'] =
    'Parla con Antonius Nuncius di "shipments stopped arriving" (scegli: "Your secret is safe with me.").'
  T['Talk to Antonius Nuncius about "shipments stopped arriving".'] =
    'Parla con Antonius Nuncius di "shipments stopped arriving".'
  T['Talk to Apelles Matius about "Asciene Rane".'] = 'Parla con Apelles Matius di "Asciene Rane".'
  T['Talk to Apronia Alfena about "go with you".'] = 'Parla con Apronia Alfena di "go with you".'
  T['Talk to Apronia Alfena about "his saber".'] = 'Parla con Apronia Alfena di "his saber".'
  T['Talk to Arara Uvulas about "Gateway haunting".'] = 'Parla con Arara Uvulas di "Gateway haunting".'
  T['Talk to Arara Uvulas about "Sload Soap" (choose: "Yes, here they are.").'] =
    'Parla con Arara Uvulas di "Sload Soap" (scegli: "Yes, here they are.").'
  T['Talk to Arara Uvulas about "Sload Soap".'] = 'Parla con Arara Uvulas di "Sload Soap".'
  T['Talk to Arara Uvulas about "Staff of the Silver Dawn".'] =
    'Parla con Arara Uvulas di "Staff of the Silver Dawn".'
  T['Talk to Arara Uvulas about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Arara Uvulas di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Arethan Mandas.'] = 'Parla con Arethan Mandas.'
  T['Talk to Arielle Phiencel about "hire a wizard".'] = 'Parla con Arielle Phiencel di "hire a wizard".'
  T['Talk to Arius Rulician about "Talos Cult".'] = 'Parla con Arius Rulician di "Talos Cult".'
  T['Talk to Arnsa Thendas about "know my husband".'] = 'Parla con Arnsa Thendas di "know my husband".'
  T['Talk to Arnsa Thendas about "particular item".'] = 'Parla con Arnsa Thendas di "particular item".'
  T['Talk to Aroa Nethalen about "latest rumors".'] = 'Parla con Aroa Nethalen di "latest rumors".'
  T['Talk to Arvama Rathri about "Nads Tharen".'] = 'Parla con Arvama Rathri di "Nads Tharen".'
  T['Talk to Aryni Orethi about "need wives".'] = 'Parla con Aryni Orethi di "need wives".'
  T['Talk to Aryon about "Banden Indarys".'] = 'Parla con Aryon di "Banden Indarys".'
  T['Talk to Aryon about "Mages Guild monopoly".'] = 'Parla con Aryon di "Mages Guild monopoly".'
  T['Talk to Aryon about "Magister" (choose: "I will topple Gothren from his tower. Proclaim me Magister.").'] =
    'Parla con Aryon di "Magister" (scegli: "I will topple Gothren from his tower. Proclaim me Magister.").'
  T['Talk to Aryon about "Mouth".'] = 'Parla con Aryon di "Mouth".'
  T['Talk to Aryon about "Mudan-Mul Egg Mine" (choose: "Yes, teach me the spell.").'] =
    'Parla con Aryon di "Mudan-Mul Egg Mine" (scegli: "Yes, teach me the spell.").'
  T['Talk to Aryon about "Mudan-Mul Egg Mine".'] = 'Parla con Aryon di "Mudan-Mul Egg Mine".'
  T['Talk to Aryon about "Odirniran".'] = 'Parla con Aryon di "Odirniran".'
  T['Talk to Aryon about "Raynasa Rethan".'] = 'Parla con Aryon di "Raynasa Rethan".'
  T['Talk to Aryon about "Shishi".'] = 'Parla con Aryon di "Shishi".'
  T['Talk to Aryon about "Telvanni Hortator" (choose: "Ask how a Hortator is chosen.").'] =
    'Parla con Aryon di "Telvanni Hortator" (scegli: "Ask how a Hortator is chosen.").'
  T['Talk to Aryon about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Aryon di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Aryon about "Telvanni councilors".'] = 'Parla con Aryon di "Telvanni councilors".'
  T['Talk to Aryon about "join the Council".'] = 'Parla con Aryon di "join the Council".'
  T['Talk to Aryon about "wizard spells".'] = 'Parla con Aryon di "wizard spells".'
  T['Talk to Asciene Rane about "transport to Mournhold" (choose: "I fear I\'ve been marked by the Dark Brotherhood, and I wish to investigate.").'] =
    'Parla con Asciene Rane di "transport to Mournhold" (scegli: "I fear I\'ve been marked by the Dark Brotherhood, and I wish to investigate.").'
  T['Talk to Ashibaal about "ebony trade" (choose: "I want you to sell ebony to House Hlaalu. > If we both sell ebony the price drops.").'] =
    'Parla con Ashibaal di "ebony trade" (scegli: "I want you to sell ebony to House Hlaalu. > If we both sell ebony the price drops.").'
  T['Talk to Ashibaal about "ebony trade" (choose: "The Zainab are now strong enough to sell ebony. > If we both sell ebony the price drops.").'] =
    'Parla con Ashibaal di "ebony trade" (scegli: "The Zainab are now strong enough to sell ebony. > If we both sell ebony the price drops.").'
  T['Talk to Ashumanu Eraishah about "latest rumors".'] = 'Parla con Ashumanu Eraishah di "latest rumors".'
  T['Talk to Ashur-Dan about "trade goods wanted".'] = 'Parla con Ashur-Dan di "trade goods wanted".'
  T['Talk to Assaba-Bentus about "mabrigash" (choose: "Are you afraid of a few women? > So you ARE afraid.").'] =
    'Parla con Assaba-Bentus di "mabrigash" (scegli: "Are you afraid of a few women? > So you ARE afraid.").'
  T['Talk to Assaba-Bentus about "mabrigash" (choose: "Are you sure you can resist their charms? > Then you can enjoy her charms and escape again.").'] =
    'Parla con Assaba-Bentus di "mabrigash" (scegli: "Are you sure you can resist their charms? > Then you can enjoy her charms and escape again.").'
  T['Talk to Assi Serimilk about "Sixth House".'] = 'Parla con Assi Serimilk di "Sixth House".'
  T['Talk to Athanden Girith about "bastard Ashlanders".'] =
    'Parla con Athanden Girith di "bastard Ashlanders".'
  T['Talk to Athanden Girith about "robbed me" (choose: "I\'ll see if I can find your hides for you.").'] =
    'Parla con Athanden Girith di "robbed me" (scegli: "I\'ll see if I can find your hides for you.").'
  T['Talk to Athanden Girith about "robbed me" (choose: "I\'m sorry. You\'ll have to find them yourself.").'] =
    'Parla con Athanden Girith di "robbed me" (scegli: "I\'m sorry. You\'ll have to find them yourself.").'
  T['Talk to Athanden Girith about "robbed me".'] = 'Parla con Athanden Girith di "robbed me".'
  T['Talk to Athanden Girith.'] = 'Parla con Athanden Girith.'
  T['Talk to Athellor about "Elven ancestry".'] = 'Parla con Athellor di "Elven ancestry".'
  T['Talk to Athellor about "absurd notion".'] = 'Parla con Athellor di "absurd notion".'
  T['Talk to Athellor about "hire an explorer" (choose: "Afraid not, Athellor.  I\'ve got more important matters to attend to.").'] =
    'Parla con Athellor di "hire an explorer" (scegli: "Afraid not, Athellor.  I\'ve got more important matters to attend to.").'
  T['Talk to Athellor about "hire an explorer" (choose: "Sounds intriguing, Athellor.  What would you have me do?").'] =
    'Parla con Athellor di "hire an explorer" (scegli: "Sounds intriguing, Athellor.  What would you have me do?").'
  T['Talk to Athellor about "some research".'] = 'Parla con Athellor di "some research".'
  T['Talk to Athyn Sarethi about "Arethan Mandas" (choose: "Continue").'] =
    'Parla con Athyn Sarethi di "Arethan Mandas" (scegli: "Continue").'
  T['Talk to Athyn Sarethi about "Arethan Mandas".'] = 'Parla con Athyn Sarethi di "Arethan Mandas".'
  T['Talk to Athyn Sarethi about "Bolvyn Venim".'] = 'Parla con Athyn Sarethi di "Bolvyn Venim".'
  T['Talk to Athyn Sarethi about "Bralen Carvaren".'] = 'Parla con Athyn Sarethi di "Bralen Carvaren".'
  T['Talk to Athyn Sarethi about "Redoran Hortator" (choose: "Continue").'] =
    'Parla con Athyn Sarethi di "Redoran Hortator" (scegli: "Continue").'
  T['Talk to Athyn Sarethi about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Athyn Sarethi di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Athyn Sarethi about "Redoran Hortator".'] = 'Parla con Athyn Sarethi di "Redoran Hortator".'
  T['Talk to Athyn Sarethi about "Redoran councilors".'] = 'Parla con Athyn Sarethi di "Redoran councilors".'
  T['Talk to Athyn Sarethi about "Shurinbaal".'] = 'Parla con Athyn Sarethi di "Shurinbaal".'
  T['Talk to Athyn Sarethi about "Varvur Sarethi".'] = 'Parla con Athyn Sarethi di "Varvur Sarethi".'
  T['Talk to Athyn Sarethi about "ash statue".'] = 'Parla con Athyn Sarethi di "ash statue".'
  T['Talk to Athyn Sarethi about "slander".'] = 'Parla con Athyn Sarethi di "slander".'
  T["Talk to Athyn Sarethi in Sarethi Manor, Ald'ruhn (rescue his son Varvur from Venim Manor if you are not a Redoran)."] =
    "Parla con Athyn Sarethi a Villa Sarethi, Ald'ruhn (salva suo figlio Varvur da Villa Venim se non sei un Redoran)."
  T['Talk to Athyn Sarethi.'] = 'Parla con Athyn Sarethi.'
  T['Talk to Audenian Valius about "rat infestation" (choose: "I can get rid of those rats for you.").'] =
    'Parla con Audenian Valius di "rat infestation" (scegli: "I can get rid of those rats for you.").'
  T['Talk to Audenian Valius about "rat infestation" (choose: "I can\'t help you.").'] =
    'Parla con Audenian Valius di "rat infestation" (scegli: "I can\'t help you.").'
  T['Talk to Audenian Valius about "rat infestation".'] = 'Parla con Audenian Valius di "rat infestation".'
  T['Talk to Aurane Frernis about "Belan makes the leaflets".'] =
    'Parla con Aurane Frernis di "Belan makes the leaflets".'
  T['Talk to Aurane Frernis about "gold kanet flower" (choose: "As long as you make it worth my while.").'] =
    'Parla con Aurane Frernis di "gold kanet flower" (scegli: "As long as you make it worth my while.").'
  T['Talk to Aurane Frernis about "gold kanet flower".'] = 'Parla con Aurane Frernis di "gold kanet flower".'
  T['Talk to Aurane Frernis about "leaflet".'] = 'Parla con Aurane Frernis di "leaflet".'
  T['Talk to Bacola Closcius about "Caius Cosades".'] = 'Parla con Bacola Closcius di "Caius Cosades".'
  T['Talk to Bacola Closcius about "donate Cyrodilic brandy".'] =
    'Parla con Bacola Closcius di "donate Cyrodilic brandy".'
  T['Talk to Bakh gro-Sham about "disturbing information".'] =
    'Parla con Bakh gro-Sham di "disturbing information".'
  T['Talk to Bakh gro-Sham about "uncle\'s farm".'] = 'Parla con Bakh gro-Sham di "uncle\'s farm".'
  T['Talk to Baladas Demnevanni about "Antecedents of Dwemer Law".'] =
    'Parla con Baladas Demnevanni di "Antecedents of Dwemer Law".'
  T['Talk to Baladas Demnevanni about "Chronicles of Nchuleft".'] =
    'Parla con Baladas Demnevanni di "Chronicles of Nchuleft".'
  T['Talk to Baladas Demnevanni about "Dahrk Mezalf".'] = 'Parla con Baladas Demnevanni di "Dahrk Mezalf".'
  T['Talk to Baladas Demnevanni about "Disappearance of the Dwarves" (choose: "Continue").'] =
    'Parla con Baladas Demnevanni di "Disappearance of the Dwarves" (scegli: "Continue").'
  T['Talk to Baladas Demnevanni about "Disappearance of the Dwarves".'] =
    'Parla con Baladas Demnevanni di "Disappearance of the Dwarves".'
  T['Talk to Baladas Demnevanni about "Divine Metaphysics".'] =
    'Parla con Baladas Demnevanni di "Divine Metaphysics".'
  T['Talk to Baladas Demnevanni about "Dwemer artifacts".'] =
    'Parla con Baladas Demnevanni di "Dwemer artifacts".'
  T['Talk to Baladas Demnevanni about "Dwemer language".'] =
    'Parla con Baladas Demnevanni di "Dwemer language".'
  T['Talk to Baladas Demnevanni about "Egg of Time".'] = 'Parla con Baladas Demnevanni di "Egg of Time".'
  T['Talk to Baladas Demnevanni about "Fire and Faith".'] =
    'Parla con Baladas Demnevanni di "Fire and Faith".'
  T['Talk to Baladas Demnevanni about "Ragash gra-Shuzgub" (choose: "Let her go and no one will trouble you again.").'] =
    'Parla con Baladas Demnevanni di "Ragash gra-Shuzgub" (scegli: "Let her go and no one will trouble you again.").'
  T['Talk to Baladas Demnevanni about "Ragash gra-Shuzgub" (choose: "Ragash learned her lesson.").'] =
    'Parla con Baladas Demnevanni di "Ragash gra-Shuzgub" (scegli: "Ragash learned her lesson.").'
  T['Talk to Baladas Demnevanni about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Baladas Demnevanni di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Baladas Demnevanni about "join the Council".'] =
    'Parla con Baladas Demnevanni di "join the Council".'
  T['Talk to Balen Andrano about "change her luck" (choose: "I can help you.").'] =
    'Parla con Balen Andrano di "change her luck" (scegli: "I can help you.").'
  T['Talk to Balen Andrano about "change her luck" (choose: "I\'m sorry. I cannot help.").'] =
    'Parla con Balen Andrano di "change her luck" (scegli: "I\'m sorry. I cannot help.").'
  T['Talk to Balen Andrano about "change her luck".'] = 'Parla con Balen Andrano di "change her luck".'
  T['Talk to Balver Sarethan about "latest rumors".'] = 'Parla con Balver Sarethan di "latest rumors".'
  T['Talk to Banor Seran about "donate Cyrodilic brandy".'] =
    'Parla con Banor Seran di "donate Cyrodilic brandy".'
  T['Talk to Baradras about "alms for the poor".'] = 'Parla con Baradras di "alms for the poor".'
  T['Talk to Barenziah about "Barilzar\'s Mazed Band".'] = 'Parla con Barenziah di "Barilzar\'s Mazed Band".'
  T['Talk to Barenziah about "Karrod".'] = 'Parla con Barenziah di "Karrod".'
  T['Talk to Barenziah about "plot".'] = 'Parla con Barenziah di "plot".'
  T['Talk to Barilzar.'] = 'Parla con Barilzar.'
  T['Talk to Barnand Erelie about "Maurrie Aurmine".'] = 'Parla con Barnand Erelie di "Maurrie Aurmine".'
  T['Talk to Baro Egnatius about "extra payment".'] = 'Parla con Baro Egnatius di "extra payment".'
  T['Talk to Baro Egnatius about "his saber".'] = 'Parla con Baro Egnatius di "his saber".'
  T['Talk to Bashuk gra-Bat about "note from Bugrol".'] = 'Parla con Bashuk gra-Bat di "note from Bugrol".'
  T['Talk to Basks-In-The-Sun.'] = 'Parla con Basks-In-The-Sun.'
  T['Talk to Baurin about "latest rumors".'] = 'Parla con Baurin di "latest rumors".'
  T['Talk to Bedal Alen about "evidence of conspiracy" (choose: "Warn Bedal Alen, and let him escape.").'] =
    'Parla con Bedal Alen di "evidence of conspiracy" (scegli: "Warn Bedal Alen, and let him escape.").'
  T['Talk to Beden Giladren about "Beden Giladren".'] = 'Parla con Beden Giladren di "Beden Giladren".'
  T['Talk to Beden Giladren.'] = 'Parla con Beden Giladren.'
  T['Talk to Bedraflod about "alms for the poor".'] = 'Parla con Bedraflod di "alms for the poor".'
  T['Talk to Benunius Agrudilius about "donate Cyrodilic brandy".'] =
    'Parla con Benunius Agrudilius di "donate Cyrodilic brandy".'
  T['Talk to Bereditte Jastal.'] = 'Parla con Bereditte Jastal.'
  T['Talk to Berwen about "Corprus Stalker" (choose: "Yes, I am.").'] =
    'Parla con Berwen di "Corprus Stalker" (scegli: "Yes, I am.").'
  T['Talk to Berwen about "Corprus Stalker".'] = 'Parla con Berwen di "Corprus Stalker".'
  T['Talk to Berwen about "Girith\'s guar hides".'] = 'Parla con Berwen di "Girith\'s guar hides".'
  T['Talk to Bethes Sarothril about "who are you" (choose: "No, I\'m here to loot this shrine.").'] =
    'Parla con Bethes Sarothril di "who are you" (scegli: "No, I\'m here to loot this shrine.").'
  T['Talk to Bevene Releth about "work".'] = 'Parla con Bevene Releth di "work".'
  T['Talk to Big Head about "Fork of Horripilation".'] = 'Parla con Big Head di "Fork of Horripilation".'
  T['Talk to Big Head about "giant bull netch".'] = 'Parla con Big Head di "giant bull netch".'
  T['Talk to Big Head.'] = 'Parla con Big Head.'
  T['Talk to Big Helende about "Felen Maryon\'s staff" (choose: "I\'ll keep the staff.").'] =
    'Parla con Big Helende di "Felen Maryon\'s staff" (scegli: "I\'ll keep the staff.").'
  T['Talk to Big Helende about "Felen Maryon\'s staff" (choose: "I\'ll let someone else handle it.").'] =
    'Parla con Big Helende di "Felen Maryon\'s staff" (scegli: "I\'ll let someone else handle it.").'
  T['Talk to Big Helende about "Felen Maryon\'s staff" (choose: "I\'ll pass on this one.").'] =
    'Parla con Big Helende di "Felen Maryon\'s staff" (scegli: "I\'ll pass on this one.").'
  T['Talk to Big Helende about "Felen Maryon\'s staff" (choose: "I\'m interested.").'] =
    'Parla con Big Helende di "Felen Maryon\'s staff" (scegli: "I\'m interested.").'
  T['Talk to Big Helende about "Felen Maryon\'s staff".'] =
    'Parla con Big Helende di "Felen Maryon\'s staff".'
  T['Talk to Big Helende about "Grandmaster\'s Retort".'] =
    'Parla con Big Helende di "Grandmaster\'s Retort".'
  T['Talk to Big Helende about "Redoran Cooking Secrets".'] =
    'Parla con Big Helende di "Redoran Cooking Secrets".'
  T['Talk to Big Helende about "hire a wizard".'] = 'Parla con Big Helende di "hire a wizard".'
  T['Talk to Big Helende about "potion recipe".'] = 'Parla con Big Helende di "potion recipe".'
  T['Talk to Bivale Teneran about "work".'] = 'Parla con Bivale Teneran di "work".'
  T['Talk to Blatta Hateria about "go fishing" (choose: "Yes").'] =
    'Parla con Blatta Hateria di "go fishing" (scegli: "Yes").'
  T['Talk to Boderi Farano about "wanted to know".'] = 'Parla con Boderi Farano di "wanted to know".'
  T['Talk to Bolrin about "dwarven limeware" (choose: "I must be mistaken.").'] =
    'Parla con Bolrin di "dwarven limeware" (scegli: "I must be mistaken.").'
  T['Talk to Bolrin about "further assistance".'] = 'Parla con Bolrin di "further assistance".'
  T['Talk to Bolrin about "information gathering" (choose: "I cannot help you.").'] =
    'Parla con Bolrin di "information gathering" (scegli: "I cannot help you.").'
  T['Talk to Bolrin about "information gathering" (choose: "I will help you get the list.").'] =
    'Parla con Bolrin di "information gathering" (scegli: "I will help you get the list.").'
  T['Talk to Bolrin about "information gathering".'] = 'Parla con Bolrin di "information gathering".'
  T['Talk to Bols Indalen about "Ilnori Faustus".'] = 'Parla con Bols Indalen di "Ilnori Faustus".'
  T['Talk to Bols Indalen about "adamantium armor".'] = 'Parla con Bols Indalen di "adamantium armor".'
  T['Talk to Bols Indalen about "ebony armor".'] = 'Parla con Bols Indalen di "ebony armor".'
  T['Talk to Bols Indalen about "glass armor".'] = 'Parla con Bols Indalen di "glass armor".'
  T['Talk to Bolvyn Venim about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Bolvyn Venim di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Bolvyn Venim about "Redoran Hortator".'] = 'Parla con Bolvyn Venim di "Redoran Hortator".'
  T['Talk to Bolvyn Venim in Venim Manor; he will challenge you to a duel in the Vivec Arena.'] =
    "Parla con Bolvyn Venim a Villa Venim; ti sfiderà a duello nell'Arena di Vivec."
  T['Talk to Bolvyn Venim.'] = 'Parla con Bolvyn Venim.'
  T['Talk to Botrir about "Widowmaker" (choose: "This is truly an axe fit for a warrior. That warrior is me.").'] =
    'Parla con Botrir di "Widowmaker" (scegli: "This is truly an axe fit for a warrior. That warrior is me.").'
  T['Talk to Botrir about "witch nearby" (choose: "I\'ll help you recover your axe.").'] =
    'Parla con Botrir di "witch nearby" (scegli: "I\'ll help you recover your axe.").'
  T['Talk to Botrir about "witch nearby" (choose: "Sorry. You\'re on your own.").'] =
    'Parla con Botrir di "witch nearby" (scegli: "Sorry. You\'re on your own.").'
  T['Talk to Botrir about "witch nearby".'] = 'Parla con Botrir di "witch nearby".'
  T['Talk to Botrir.'] = 'Parla con Botrir.'
  T['Talk to Brandr about "Mirisa never returned".'] = 'Parla con Brandr di "Mirisa never returned".'
  T['Talk to Brerama Selas about "Shishi report".'] = 'Parla con Brerama Selas di "Shishi report".'
  T['Talk to Briring about "alms for the poor".'] = 'Parla con Briring di "alms for the poor".'
  T['Talk to Brynjolfr about "Mirisa never returned".'] = 'Parla con Brynjolfr di "Mirisa never returned".'
  T['Talk to Brynjolfr about "snow bear armor".'] = 'Parla con Brynjolfr di "snow bear armor".'
  T['Talk to Brynjolfr about "snow bears".'] = 'Parla con Brynjolfr di "snow bears".'
  T['Talk to Brynjolfr about "snow wolf armor".'] = 'Parla con Brynjolfr di "snow wolf armor".'
  T['Talk to Brynjolfr about "snow wolves".'] = 'Parla con Brynjolfr di "snow wolves".'
  T['Talk to Bugdul gro-Kharbush.'] = 'Parla con Bugdul gro-Kharbush.'
  T['Talk to Bugrol gro-Bagul about "help me" (choose: "Don\'t take note from Bugrol.").'] =
    'Parla con Bugrol gro-Bagul di "help me" (scegli: "Don\'t take note from Bugrol.").'
  T['Talk to Bugrol gro-Bagul about "help me" (choose: "Take note from Bugrol.").'] =
    'Parla con Bugrol gro-Bagul di "help me" (scegli: "Take note from Bugrol.").'
  T['Talk to Bugrol gro-Bagul about "note from Bashuk".'] =
    'Parla con Bugrol gro-Bagul di "note from Bashuk".'
  T['Talk to Bugrol gro-Bagul about "present".'] = 'Parla con Bugrol gro-Bagul di "present".'
  T['Talk to Bugrol gro-Bagul.'] = 'Parla con Bugrol gro-Bagul.'
  T['Talk to Busheeus about "latest rumors".'] = 'Parla con Busheeus di "latest rumors".'
  T['Talk to Caius Cosades about "Blades Apprentice".'] = 'Parla con Caius Cosades di "Blades Apprentice".'
  T['Talk to Caius Cosades about "Elone".'] = 'Parla con Caius Cosades di "Elone".'
  T['Talk to Caius Cosades about "Fast Eddie".'] = 'Parla con Caius Cosades di "Fast Eddie".'
  T['Talk to Caius Cosades about "Gildan".'] = 'Parla con Caius Cosades di "Gildan".'
  T['Talk to Caius Cosades about "Morrowind history".'] = 'Parla con Caius Cosades di "Morrowind history".'
  T['Talk to Caius Cosades about "Nine-Toes".'] = 'Parla con Caius Cosades di "Nine-Toes".'
  T['Talk to Caius Cosades about "Orders" (choose: " I\'m ready for anything. > Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: " I\'m ready for anything. > Continue").'
  T['Talk to Caius Cosades about "Orders" (choose: " I\'m ready. > Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: " I\'m ready. > Continue").'
  T['Talk to Caius Cosades about "Orders" (choose: " I\'m willing, but cautious. > Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: " I\'m willing, but cautious. > Continue").'
  T['Talk to Caius Cosades about "Orders" (choose: " I\'m willing, but cautious.").'] =
    'Parla con Caius Cosades di "Orders" (scegli: " I\'m willing, but cautious.").'
  T['Talk to Caius Cosades about "Orders" (choose: "Continue > Continue > Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: "Continue > Continue > Continue").'
  T['Talk to Caius Cosades about "Orders" (choose: "Continue > Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: "Continue > Continue").'
  T['Talk to Caius Cosades about "Orders" (choose: "Continue").'] =
    'Parla con Caius Cosades di "Orders" (scegli: "Continue").'
  T['Talk to Caius Cosades about "Orders".'] = 'Parla con Caius Cosades di "Orders".'
  T['Talk to Caius Cosades about "Report to Caius Cosades" (choose: "No").'] =
    'Parla con Caius Cosades di "Report to Caius Cosades" (scegli: "No").'
  T['Talk to Caius Cosades about "Report to Caius Cosades" (choose: "Yes > No").'] =
    'Parla con Caius Cosades di "Report to Caius Cosades" (scegli: "Yes > No").'
  T['Talk to Caius Cosades about "Report to Caius Cosades" (choose: "Yes > Yes").'] =
    'Parla con Caius Cosades di "Report to Caius Cosades" (scegli: "Yes > Yes").'
  T['Talk to Caius Cosades about "Report to Caius Cosades" (choose: "Yes").'] =
    'Parla con Caius Cosades di "Report to Caius Cosades" (scegli: "Yes").'
  T['Talk to Caius Cosades about "Rithleen".'] = 'Parla con Caius Cosades di "Rithleen".'
  T['Talk to Caius Cosades about "Sixth House base".'] = 'Parla con Caius Cosades di "Sixth House base".'
  T['Talk to Caius Cosades about "Sjorvar Horse-Mouth".'] =
    'Parla con Caius Cosades di "Sjorvar Horse-Mouth".'
  T['Talk to Caius Cosades about "Surane Leoriane".'] = 'Parla con Caius Cosades di "Surane Leoriane".'
  T['Talk to Caius Cosades about "Tel Fyr".'] = 'Parla con Caius Cosades di "Tel Fyr".'
  T['Talk to Caius Cosades about "Tyermaillin".'] = 'Parla con Caius Cosades di "Tyermaillin".'
  T['Talk to Caius Cosades about "attacked while sleeping".'] =
    'Parla con Caius Cosades di "attacked while sleeping".'
  T['Talk to Caius Cosades about "promoted to Operative".'] =
    'Parla con Caius Cosades di "promoted to Operative".'
  T['Talk to Calvus Horatius.'] = 'Parla con Calvus Horatius.'
  T['Talk to Canctunian Ponius about "1000-drake pledge" (choose: "Offer to track down the clerk and recover the gold.").'] =
    'Parla con Canctunian Ponius di "1000-drake pledge" (scegli: "Offer to track down the clerk and recover the gold.").'
  T['Talk to Canctunian Ponius about "1000-drake pledge".'] =
    'Parla con Canctunian Ponius di "1000-drake pledge".'
  T['Talk to Canctunian Ponius about "Mossanon" (choose: "I found him in Sadrith Mora living with a Telvanni woman.").'] =
    'Parla con Canctunian Ponius di "Mossanon" (scegli: "I found him in Sadrith Mora living with a Telvanni woman.").'
  T['Talk to Canctunian Ponius about "Mossanon" (choose: "I found him, but I won\'t say where.").'] =
    'Parla con Canctunian Ponius di "Mossanon" (scegli: "I found him, but I won\'t say where.").'
  T['Talk to Canctunian Ponius about "Mossanon".'] = 'Parla con Canctunian Ponius di "Mossanon".'
  T['Talk to Canctunian Ponius about "ebony trade".'] = 'Parla con Canctunian Ponius di "ebony trade".'
  T['Talk to Canctunian Ponius about "embezzled funds".'] =
    'Parla con Canctunian Ponius di "embezzled funds".'
  T['Talk to Canctunian Ponius about "generous pledge" (choose: "Offer to track down the clerk and recover the gold.").'] =
    'Parla con Canctunian Ponius di "generous pledge" (scegli: "Offer to track down the clerk and recover the gold.").'
  T['Talk to Canctunian Ponius about "generous pledge".'] =
    'Parla con Canctunian Ponius di "generous pledge".'
  T['Talk to Captain Falx Carius about "Antonius Nuncius".'] =
    'Parla con Captain Falx Carius di "Antonius Nuncius".'
  T['Talk to Captain Falx Carius about "bit of help".'] = 'Parla con Captain Falx Carius di "bit of help".'
  T['Talk to Captain Falx Carius about "edgy".'] = 'Parla con Captain Falx Carius di "edgy".'
  T['Talk to Captain Falx Carius about "find our way" (choose: "Let us go together.").'] =
    'Parla con Captain Falx Carius di "find our way" (scegli: "Let us go together.").'
  T['Talk to Captain Falx Carius about "find our way" (choose: "Only one of us can survive. It will be me.").'] =
    'Parla con Captain Falx Carius di "find our way" (scegli: "Only one of us can survive. It will be me.").'
  T['Talk to Captain Falx Carius about "morale has been low".'] =
    'Parla con Captain Falx Carius di "morale has been low".'
  T['Talk to Captain Falx Carius about "weapons being smuggled".'] =
    'Parla con Captain Falx Carius di "weapons being smuggled".'
  T['Talk to Captain Falx Carius.'] = 'Parla con Captain Falx Carius.'
  T['Talk to Carecalmo about "ultimatum".'] = 'Parla con Carecalmo di "ultimatum".'
  T['Talk to Carnius Magius about "Baslod".'] = 'Parla con Carnius Magius di "Baslod".'
  T['Talk to Carnius Magius about "Graring".'] = 'Parla con Carnius Magius di "Graring".'
  T['Talk to Carnius Magius about "Seler Favelnim".'] = 'Parla con Carnius Magius di "Seler Favelnim".'
  T['Talk to Carnius Magius about "Skaal attack".'] = 'Parla con Carnius Magius di "Skaal attack".'
  T['Talk to Carnius Magius about "Spriggans".'] = 'Parla con Carnius Magius di "Spriggans".'
  T['Talk to Carnius Magius about "Stalhrim".'] = 'Parla con Carnius Magius di "Stalhrim".'
  T['Talk to Carnius Magius about "Uryn Maren".'] = 'Parla con Carnius Magius di "Uryn Maren".'
  T['Talk to Carnius Magius about "aiding me" (choose: "I\'ll do as you wish.").'] =
    'Parla con Carnius Magius di "aiding me" (scegli: "I\'ll do as you wish.").'
  T['Talk to Carnius Magius about "aiding me".'] = 'Parla con Carnius Magius di "aiding me".'
  T['Talk to Carnius Magius about "assassinated".'] = 'Parla con Carnius Magius di "assassinated".'
  T['Talk to Carnius Magius about "assignment".'] = 'Parla con Carnius Magius di "assignment".'
  T['Talk to Carnius Magius about "decision".'] = 'Parla con Carnius Magius di "decision".'
  T['Talk to Carnius Magius about "drastic measures".'] = 'Parla con Carnius Magius di "drastic measures".'
  T['Talk to Carnius Magius about "explanation".'] = 'Parla con Carnius Magius di "explanation".'
  T['Talk to Carnius Magius about "hire guards".'] = 'Parla con Carnius Magius di "hire guards".'
  T['Talk to Carnius Magius about "messenger".'] = 'Parla con Carnius Magius di "messenger".'
  T['Talk to Carnius Magius about "report".'] = 'Parla con Carnius Magius di "report".'
  T['Talk to Carnius Magius about "slaughter".'] = 'Parla con Carnius Magius di "slaughter".'
  T['Talk to Carnius Magius.'] = 'Parla con Carnius Magius.'
  T['Talk to Caryarel.'] = 'Parla con Caryarel.'
  T['Talk to Cassius Olcinius about "latest rumors".'] = 'Parla con Cassius Olcinius di "latest rumors".'
  T['Talk to Cassius Olcinius about "made invisible" (choose: "I will try to help you.").'] =
    'Parla con Cassius Olcinius di "made invisible" (scegli: "I will try to help you.").'
  T['Talk to Cassius Olcinius about "made invisible" (choose: "There\'s nothing I can do for you.").'] =
    'Parla con Cassius Olcinius di "made invisible" (scegli: "There\'s nothing I can do for you.").'
  T['Talk to Cassius Olcinius about "made invisible".'] = 'Parla con Cassius Olcinius di "made invisible".'
  T['Talk to Cassius Olcinius.'] = 'Parla con Cassius Olcinius.'
  T['Talk to Chaplain Ogrul about "return your favor" (choose: "No spell for me, thanks.").'] =
    'Parla con Chaplain Ogrul di "return your favor" (scegli: "No spell for me, thanks.").'
  T['Talk to Chaplain Ogrul about "return your favor" (choose: "Restore luck, please.").'] =
    'Parla con Chaplain Ogrul di "return your favor" (scegli: "Restore luck, please.").'
  T['Talk to Chaplain Ogrul about "return your favor" (choose: "Restore speed, please.").'] =
    'Parla con Chaplain Ogrul di "return your favor" (scegli: "Restore speed, please.").'
  T['Talk to Codus Callonus about "alms for the poor".'] = 'Parla con Codus Callonus di "alms for the poor".'
  T['Talk to Conoon Chodala about "my story".'] = 'Parla con Conoon Chodala di "my story".'
  T['Talk to Constans Atrius about "estate".'] = 'Parla con Constans Atrius di "estate".'
  T['Talk to Constans Atrius about "report".'] = 'Parla con Constans Atrius di "report".'
  T['Talk to Constans Atrius.'] = 'Parla con Constans Atrius.'
  T['Talk to Crassius Curio about "Banden Indarys".'] = 'Parla con Crassius Curio di "Banden Indarys".'
  T['Talk to Crassius Curio about "Dram Bero".'] = 'Parla con Crassius Curio di "Dram Bero".'
  T['Talk to Crassius Curio about "Hlaalu Hortator" (choose: "Tell your story and ask to be confirmed as Hortator. > Continue > Oh, all right...").'] =
    'Parla con Crassius Curio di "Hlaalu Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator. > Continue > Oh, all right...").'
  T['Talk to Crassius Curio about "Hlaalu Hortator".'] = 'Parla con Crassius Curio di "Hlaalu Hortator".'
  T['Talk to Crassius Curio about "Reynel Uvirith".'] = 'Parla con Crassius Curio di "Reynel Uvirith".'
  T['Talk to Crassius Curio about "Velfred the Outlaw".'] =
    'Parla con Crassius Curio di "Velfred the Outlaw".'
  T['Talk to Crassius Curio about "business" for his next assignment (find Dram Bero).'] =
    'Parla con Crassius Curio di "business" per il suo prossimo incarico (trovare Dram Bero).'
  T['Talk to Crassius Curio about "business".'] = 'Parla con Crassius Curio di "business".'
  T['Talk to Crassius Curio about "new play".'] = 'Parla con Crassius Curio di "new play".'
  T['Talk to Crassius Curio about "rent and taxes".'] = 'Parla con Crassius Curio di "rent and taxes".'
  T['Talk to Crassius Curio about "theater troupe".'] = 'Parla con Crassius Curio di "theater troupe".'
  T['Talk to Crassius Curio.'] = 'Parla con Crassius Curio.'
  T['Talk to Crazy-Legs Arantamo about "little secret".'] =
    'Parla con Crazy-Legs Arantamo di "little secret".'
  T['Talk to Crulius Pontanian about "essential supplies".'] =
    'Parla con Crulius Pontanian di "essential supplies".'
  T['Talk to Cunius Pelelius about "donate 500 drakes" (choose: "Demand the money he promised.").'] =
    'Parla con Cunius Pelelius di "donate 500 drakes" (scegli: "Demand the money he promised.").'
  T['Talk to Cunius Pelelius about "evidence of corruption".'] =
    'Parla con Cunius Pelelius di "evidence of corruption".'
  T['Talk to Dagoth Endus about "Dagoth brandy" (choose: "Yes, give me some.").'] =
    'Parla con Dagoth Endus di "Dagoth brandy" (scegli: "Yes, give me some.").'
  T['Talk to Dagoth Gares about "Dagoth Ur".'] = 'Parla con Dagoth Gares di "Dagoth Ur".'
  T['Talk to Dagoth Gares about "Ilunibi shrine".'] = 'Parla con Dagoth Gares di "Ilunibi shrine".'
  T['Talk to Dagoth Gares about "Sixth House servants".'] =
    'Parla con Dagoth Gares di "Sixth House servants".'
  T['Talk to Dagoth Gares about "Sixth House".'] = 'Parla con Dagoth Gares di "Sixth House".'
  T['Talk to Dagoth Gares about "our enemy".'] = 'Parla con Dagoth Gares di "our enemy".'
  T['Talk to Dagoth Ur about "final questions" (choose: "How do you justify your crimes? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "How do you justify your crimes? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dagoth Ur about "final questions" (choose: "What happened to the Dwemer? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "What happened to the Dwemer? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dagoth Ur about "final questions" (choose: "What is your plan for the Dunmer? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "What is your plan for the Dunmer? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dagoth Ur about "final questions" (choose: "What is your plan for the Heart? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "What is your plan for the Heart? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dagoth Ur about "final questions" (choose: "What is your plan for the Sixth House? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "What is your plan for the Sixth House? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dagoth Ur about "final questions" (choose: "Why are you building Akulakhan? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'] =
    'Parla con Dagoth Ur di "final questions" (scegli: "Why are you building Akulakhan? > Continue > Why are you building Akulakhan? > Continue > I\'m finished talking, Defend yourself.").'
  T['Talk to Dahleena about "evidence of corruption".'] = 'Parla con Dahleena di "evidence of corruption".'
  T['Talk to Dahleena about "go free" (choose: "Unlock the slaves\' bracers.").'] =
    'Parla con Dahleena di "go free" (scegli: "Unlock the slaves\' bracers.").'
  T['Talk to Dandras Vules.'] = 'Parla con Dandras Vules.'
  T['Talk to Dandsa about "travel together" (choose: "Follow me").'] =
    'Parla con Dandsa di "travel together" (scegli: "Follow me").'
  T['Talk to Dangor about "flin".'] = 'Parla con Dangor di "flin".'
  T['Talk to Danso Indules about "Dwemer goblet" (choose: "Give her the goblet. > I stole it from Berel Sala.").'] =
    'Parla con Danso Indules di "Dwemer goblet" (scegli: "Give her the goblet. > I stole it from Berel Sala.").'
  T['Talk to Danso Indules about "latest rumors".'] = 'Parla con Danso Indules di "latest rumors".'
  T['Talk to Danso Indules about "meet the archcanon" (choose: "Continue").'] =
    'Parla con Danso Indules di "meet the archcanon" (scegli: "Continue").'
  T['Talk to Danso Indules in the Vivec Temple canton about meeting the archcanon.'] =
    "Parla con Danso Indules nel cantone del Tempio di Vivec per incontrare l'arcicanonico."
  T['Talk to Daren Adryn about "Ahnassi".'] = 'Parla con Daren Adryn di "Ahnassi".'
  T['Talk to Daric Bielle about "Hides His Eyes is Haj-Ei".'] =
    'Parla con Daric Bielle di "Hides His Eyes is Haj-Ei".'
  T['Talk to Daric Bielle about "Stupid slaves" (choose: "I can find this slave you\'re looking for.").'] =
    'Parla con Daric Bielle di "Stupid slaves" (scegli: "I can find this slave you\'re looking for.").'
  T['Talk to Daric Bielle about "Stupid slaves" (choose: "I\'m not going to find the slave for you.").'] =
    'Parla con Daric Bielle di "Stupid slaves" (scegli: "I\'m not going to find the slave for you.").'
  T['Talk to Daric Bielle about "Stupid slaves".'] = 'Parla con Daric Bielle di "Stupid slaves".'
  T['Talk to Daric Bielle.'] = 'Parla con Daric Bielle.'
  T['Talk to Darius about "Anumidium" (choose: "Yes, take it.").'] =
    'Parla con Darius di "Anumidium" (scegli: "Yes, take it.").'
  T['Talk to Darius about "Anumidium".'] = 'Parla con Darius di "Anumidium".'
  T['Talk to Darius about "Eggmine" (choose: "Yes, sir.").'] =
    'Parla con Darius di "Eggmine" (scegli: "Yes, sir.").'
  T['Talk to Darius about "Eggmine".'] = 'Parla con Darius di "Eggmine".'
  T['Talk to Darius about "Madura Seran".'] = 'Parla con Darius di "Madura Seran".'
  T['Talk to Darius about "Orders".'] = 'Parla con Darius di "Orders".'
  T['Talk to Darius about "Ragash gra-Shuzgub".'] = 'Parla con Darius di "Ragash gra-Shuzgub".'
  T['Talk to Darius about "land deed".'] = 'Parla con Darius di "land deed".'
  T['Talk to Daroso Sethri about "latest rumors".'] = 'Parla con Daroso Sethri di "latest rumors".'
  T['Talk to Darvame Hleran about "Vodunius Nuccius".'] = 'Parla con Darvame Hleran di "Vodunius Nuccius".'
  T['Talk to Daynasa Telandas about "Sixth House".'] = 'Parla con Daynasa Telandas di "Sixth House".'
  T['Talk to Daynes Redothril about "work".'] = 'Parla con Daynes Redothril di "work".'
  T['Talk to Deldrise Andoren about "see my husband" (choose: "No, sorry, I don\'t have time.").'] =
    'Parla con Deldrise Andoren di "see my husband" (scegli: "No, sorry, I don\'t have time.").'
  T['Talk to Deldrise Andoren about "see my husband" (choose: "Yes, I will help you.").'] =
    'Parla con Deldrise Andoren di "see my husband" (scegli: "Yes, I will help you.").'
  T['Talk to Deldrise Andoren about "see my husband".'] = 'Parla con Deldrise Andoren di "see my husband".'
  T['Talk to Deldrise Andoren.'] = 'Parla con Deldrise Andoren.'
  T['Talk to Delyna Mandas about "my locket".'] = 'Parla con Delyna Mandas di "my locket".'
  T['Talk to Delyna Mandas about "travel together" (choose: "No, keep folllowing me.").'] =
    'Parla con Delyna Mandas di "travel together" (scegli: "No, keep folllowing me.").'
  T['Talk to Delyna Mandas about "travel together" (choose: "Yes, folllow me.").'] =
    'Parla con Delyna Mandas di "travel together" (scegli: "Yes, folllow me.").'
  T['Talk to Denegor about "causing problems" (choose: "Sir, why don\'t you calm down a bit?").'] =
    'Parla con Denegor di "causing problems" (scegli: "Sir, why don\'t you calm down a bit?").'
  T['Talk to Derar Hlervu about "lifeless one".'] = 'Parla con Derar Hlervu di "lifeless one".'
  T['Talk to Detritus Caria about "my collection" (choose: "I\'d be happy to help.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "I\'d be happy to help.").'
  T['Talk to Detritus Caria about "my collection" (choose: "I\'ve got more important work than chasing after utensils.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "I\'ve got more important work than chasing after utensils.").'
  T['Talk to Detritus Caria about "my collection" (choose: "No thanks. Once was enough.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "No thanks. Once was enough.").'
  T['Talk to Detritus Caria about "my collection" (choose: "No, I\'m not.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "No, I\'m not.").'
  T['Talk to Detritus Caria about "my collection" (choose: "Yes, I am.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "Yes, I am.").'
  T['Talk to Detritus Caria about "my collection" (choose: "Yes, I\'m interested.").'] =
    'Parla con Detritus Caria di "my collection" (scegli: "Yes, I\'m interested.").'
  T['Talk to Deval Beleth about "travel together" (choose: "Follow me").'] =
    'Parla con Deval Beleth di "travel together" (scegli: "Follow me").'
  T['Talk to Dhaunayne Aundae about "Kjeld".'] = 'Parla con Dhaunayne Aundae di "Kjeld".'
  T['Talk to Dhaunayne Aundae about "about my family" (choose: "I cannot help you.").'] =
    'Parla con Dhaunayne Aundae di "about my family" (scegli: "I cannot help you.").'
  T['Talk to Dhaunayne Aundae about "about my family" (choose: "I will find out about your child.").'] =
    'Parla con Dhaunayne Aundae di "about my family" (scegli: "I will find out about your child.").'
  T['Talk to Dhaunayne Aundae about "about my family".'] = 'Parla con Dhaunayne Aundae di "about my family".'
  T['Talk to Dhaunayne Aundae about "plan to serve me".'] =
    'Parla con Dhaunayne Aundae di "plan to serve me".'
  T['Talk to Dhaunayne Aundae about "vampire hunter".'] = 'Parla con Dhaunayne Aundae di "vampire hunter".'
  T['Talk to Dilborn.'] = 'Parla con Dilborn.'
  T['Talk to Din about "cast that spell" (choose: "Perhaps you\'d better follow me to the healer.").'] =
    'Parla con Din di "cast that spell" (scegli: "Perhaps you\'d better follow me to the healer.").'
  T['Talk to Din about "catch some slaughterfish".'] = 'Parla con Din di "catch some slaughterfish".'
  T['Talk to Din about "muddled" (choose: "I\'m sorry, there\'s nothing I can do to help you.").'] =
    'Parla con Din di "muddled" (scegli: "I\'m sorry, there\'s nothing I can do to help you.").'
  T['Talk to Din about "muddled" (choose: "Perhaps I can cast a spell to cure your disease.").'] =
    'Parla con Din di "muddled" (scegli: "Perhaps I can cast a spell to cure your disease.").'
  T['Talk to Din about "muddled" (choose: "Perhaps you\'d better follow me to the healer in Gnisis. I think she can help you.").'] =
    'Parla con Din di "muddled" (scegli: "Perhaps you\'d better follow me to the healer in Gnisis. I think she can help you.").'
  T['Talk to Din about "muddled".'] = 'Parla con Din di "muddled".'
  T['Talk to Din.'] = 'Parla con Din.'
  T['Talk to Dinara Othrelas about "Redoran Cooking Secrets".'] =
    'Parla con Dinara Othrelas di "Redoran Cooking Secrets".'
  T['Talk to Dinok about "scrib jelly".'] = 'Parla con Dinok di "scrib jelly".'
  T['Talk to Divayth Fyr (choose: "Politely show him the piece, then put it away.").'] =
    'Parla con Divayth Fyr (scegli: "Politely show him the piece, then put it away.").'
  T['Talk to Divayth Fyr about "Delyna Mandas".'] = 'Parla con Divayth Fyr di "Delyna Mandas".'
  T['Talk to Divayth Fyr about "Dwemer piece" (choose: "Politely show him the piece, then put it away.").'] =
    'Parla con Divayth Fyr di "Dwemer piece" (scegli: "Politely show him the piece, then put it away.").'
  T['Talk to Divayth Fyr about "coded message" (choose: "Give him the message. > Wait.").'] =
    'Parla con Divayth Fyr di "coded message" (scegli: "Give him the message. > Wait.").'
  T['Talk to Divayth Fyr about "corprus disease" (choose: "Explain that you may fulfill the Nerevarine prophecies. > Continue").'] =
    'Parla con Divayth Fyr di "corprus disease" (scegli: "Explain that you may fulfill the Nerevarine prophecies. > Continue").'
  T['Talk to Divayth Fyr about "corprus disease" (choose: "Tell him you know nothing about the Nerevarine prophecies. > Continue").'] =
    'Parla con Divayth Fyr di "corprus disease" (scegli: "Tell him you know nothing about the Nerevarine prophecies. > Continue").'
  T['Talk to Divayth Fyr about "corprus disease".'] = 'Parla con Divayth Fyr di "corprus disease".'
  T['Talk to Divayth Fyr about "potion" (choose: "No, I\'m not ready.").'] =
    'Parla con Divayth Fyr di "potion" (scegli: "No, I\'m not ready.").'
  T['Talk to Divayth Fyr about "potion" (choose: "No, give me the potion, but let me use it as I please.").'] =
    'Parla con Divayth Fyr di "potion" (scegli: "No, give me the potion, but let me use it as I please.").'
  T['Talk to Divayth Fyr about "potion" (choose: "Yes, give me the potion > Continue > Continue").'] =
    'Parla con Divayth Fyr di "potion" (scegli: "Yes, give me the potion > Continue > Continue").'
  T['Talk to Divayth Fyr.'] = 'Parla con Divayth Fyr.'
  T['Talk to Domalen about "Belan makes the leaflets".'] = 'Parla con Domalen di "Belan makes the leaflets".'
  T['Talk to Domalen about "leaflet" (choose: "These are all lies. Frernis is an honest woman.").'] =
    'Parla con Domalen di "leaflet" (scegli: "These are all lies. Frernis is an honest woman.").'
  T['Talk to Domalen.'] = 'Parla con Domalen.'
  T['Talk to Dondos Driler about "Shurdan-Raplay".'] = 'Parla con Dondos Driler di "Shurdan-Raplay".'
  T['Talk to Dondos Driler about "egg mining".'] = 'Parla con Dondos Driler di "egg mining".'
  T['Talk to Dondos Driler about "guard against bandits" (third phase).'] =
    'Parla con Dondos Driler di "guard against bandits" (terza fase).'
  T['Talk to Dondos Driler about "recruit some miners".'] =
    'Parla con Dondos Driler di "recruit some miners".'
  T['Talk to Dondos Driler about "stronghold".'] = 'Parla con Dondos Driler di "stronghold".'
  T['Talk to Donus Serethi about "King Llethan\'s death".'] =
    'Parla con Donus Serethi di "King Llethan\'s death".'
  T['Talk to Dovor Oren about "Soscean".'] = 'Parla con Dovor Oren di "Soscean".'
  T['Talk to Dovor Oren about "Suldreni Salandas".'] = 'Parla con Dovor Oren di "Suldreni Salandas".'
  T['Talk to Dovor Oren about "assist".'] = 'Parla con Dovor Oren di "assist".'
  T['Talk to Dovor Oren about "business".'] = 'Parla con Dovor Oren di "business".'
  T['Talk to Dralas Gilu about "Sixth House".'] = 'Parla con Dralas Gilu di "Sixth House".'
  T['Talk to Dralas Gilu.'] = 'Parla con Dralas Gilu.'
  T['Talk to Dralora Favelnim about "my husband".'] = 'Parla con Dralora Favelnim di "my husband".'
  T['Talk to Dram Bero about "Hlaalu Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Dram Bero di "Hlaalu Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Dram Bero about "Hlaalu Hortator".'] = 'Parla con Dram Bero di "Hlaalu Hortator".'
  T['Talk to Dram Bero about "Vassir Didanat Mine" (choose: "Tell the location of Vassir-Didanat.").'] =
    'Parla con Dram Bero di "Vassir Didanat Mine" (scegli: "Tell the location of Vassir-Didanat.").'
  T['Talk to Dram Bero about "support on the Council".'] = 'Parla con Dram Bero di "support on the Council".'
  T['Talk to Dranas Sarathram about "Haj-Ei".'] = 'Parla con Dranas Sarathram di "Haj-Ei".'
  T['Talk to Dranas Sarathram about "Not his real name".'] =
    'Parla con Dranas Sarathram di "Not his real name".'
  T['Talk to Drarayne Girith about "Sixth House".'] = 'Parla con Drarayne Girith di "Sixth House".'
  T['Talk to Drarayne Girith.'] = 'Parla con Drarayne Girith.'
  T['Talk to Drarayne Thelas about "cave rat".'] = 'Parla con Drarayne Thelas di "cave rat".'
  T['Talk to Dratha about "Flesh Made Whole".'] = 'Parla con Dratha di "Flesh Made Whole".'
  T['Talk to Dratha about "Telvanni Hortator" (choose: "Hurl yourself at her feet and plead for a hearing. > Continue with your story.").'] =
    'Parla con Dratha di "Telvanni Hortator" (scegli: "Hurl yourself at her feet and plead for a hearing. > Continue with your story.").'
  T['Talk to Dratha about "Telvanni Hortator" (choose: "Hurl yourself at her feet and plead for a hearing.").'] =
    'Parla con Dratha di "Telvanni Hortator" (scegli: "Hurl yourself at her feet and plead for a hearing.").'
  T['Talk to Dratha about "Telvanni Hortator" (choose: "Leave before something terrible happens.").'] =
    'Parla con Dratha di "Telvanni Hortator" (scegli: "Leave before something terrible happens.").'
  T['Talk to Dratha about "Telvanni Hortator" (choose: "Strike a manly pose and wink invitingly.").'] =
    'Parla con Dratha di "Telvanni Hortator" (scegli: "Strike a manly pose and wink invitingly.").'
  T['Talk to Dratha about "Telvanni Hortator".'] = 'Parla con Dratha di "Telvanni Hortator".'
  T['Talk to Drathas Nerus about "owe me money" (choose: "Could you lower his ransom at all?").'] =
    'Parla con Drathas Nerus di "owe me money" (scegli: "Could you lower his ransom at all?").'
  T['Talk to Drathas Nerus about "owe me money".'] = 'Parla con Drathas Nerus di "owe me money".'
  T['Talk to Drathas Nerus.'] = 'Parla con Drathas Nerus.'
  T['Talk to Drathas Reyas.'] = 'Parla con Drathas Reyas.'
  T['Talk to Draugr Lord Aesliip about "greater purpose" (choose: "I am honor-bound to end your life.").'] =
    'Parla con Draugr Lord Aesliip di "greater purpose" (scegli: "I am honor-bound to end your life.").'
  T['Talk to Draugr Lord Aesliip about "greater purpose" (choose: "Let us destroy these creatures together.").'] =
    'Parla con Draugr Lord Aesliip di "greater purpose" (scegli: "Let us destroy these creatures together.").'
  T['Talk to Draugr Lord Aesliip about "greater purpose".'] =
    'Parla con Draugr Lord Aesliip di "greater purpose".'
  T['Talk to Draugr Lord Aesliip about "grew old".'] = 'Parla con Draugr Lord Aesliip di "grew old".'
  T['Talk to Draugr Lord Aesliip about "must act".'] = 'Parla con Draugr Lord Aesliip di "must act".'
  T['Talk to Draugr Lord Aesliip about "my story".'] = 'Parla con Draugr Lord Aesliip di "my story".'
  T['Talk to Draugr Lord Aesliip.'] = 'Parla con Draugr Lord Aesliip.'
  T['Talk to Dravasa Andrethi\'s  about "Sixth House".'] = 'Parla con Dravasa Andrethi\'s  di "Sixth House".'
  T["Talk to Dravasa Andrethi's ."] = "Parla con Dravasa Andrethi's ."
  T['Talk to Drerel Indaren about "wild nix hounds" (choose: "Yes, let\'s go try and find your wife.").'] =
    'Parla con Drerel Indaren di "wild nix hounds" (scegli: "Yes, let\'s go try and find your wife.").'
  T['Talk to Drerel Indaren about "wild nix hounds".'] = 'Parla con Drerel Indaren di "wild nix hounds".'
  T['Talk to Drerel Indaren and offer to take him to his wife.'] =
    'Parla con Drerel Indaren e offriti di portarlo da sua moglie.'
  T['Talk to Drerel Indaren.'] = 'Parla con Drerel Indaren.'
  T['Talk to Dro\'Zhirr about "Nord woman" (choose: "I\'ll bring them back to her, then give you half of what she pays me.").'] =
    'Parla con Dro\'Zhirr di "Nord woman" (scegli: "I\'ll bring them back to her, then give you half of what she pays me.").'
  T['Talk to Drolora Salen about "kindly Redguard".'] = 'Parla con Drolora Salen di "kindly Redguard".'
  T['Talk to Drores Arvel about "who are you" (choose: "No, I\'m here to loot this shrine.").'] =
    'Parla con Drores Arvel di "who are you" (scegli: "No, I\'m here to loot this shrine.").'
  T['Talk to Drulene Falen about "hostile mudcrabs" (choose: "No").'] =
    'Parla con Drulene Falen di "hostile mudcrabs" (scegli: "No").'
  T['Talk to Drulene Falen about "hostile mudcrabs" (choose: "Yes").'] =
    'Parla con Drulene Falen di "hostile mudcrabs" (scegli: "Yes").'
  T['Talk to Drulene Falen about "hostile mudcrabs".'] = 'Parla con Drulene Falen di "hostile mudcrabs".'
  T['Talk to Drulene Falen about "trouble with bandits" (choose: "Accept some Hackle-lo.").'] =
    'Parla con Drulene Falen di "trouble with bandits" (scegli: "Accept some Hackle-lo.").'
  T['Talk to Drulene Falen about "trouble with bandits" (choose: "No thanks.").'] =
    'Parla con Drulene Falen di "trouble with bandits" (scegli: "No thanks.").'
  T['Talk to Drulene Falen about "trouble with bandits".'] =
    'Parla con Drulene Falen di "trouble with bandits".'
  T['Talk to Duke Vedam Dren about "Camonna Tong".'] = 'Parla con Duke Vedam Dren di "Camonna Tong".'
  T['Talk to Duke Vedam Dren about "control the Ordinators".'] =
    'Parla con Duke Vedam Dren di "control the Ordinators".'
  T['Talk to Dular gro-Buzga about "alms for the poor".'] =
    'Parla con Dular gro-Buzga di "alms for the poor".'
  T['Talk to Dulk about "death of the horkers".'] = 'Parla con Dulk di "death of the horkers".'
  T['Talk to Dulk.'] = 'Parla con Dulk.'
  T['Talk to Dulnea Ralaal about "donate Cyrodilic brandy".'] =
    'Parla con Dulnea Ralaal di "donate Cyrodilic brandy".'
  T['Talk to Duma gro-Lag about "sculptor" (choose: "I wish for you to recreate the Shrine of Boethiah.").'] =
    'Parla con Duma gro-Lag di "sculptor" (scegli: "I wish for you to recreate the Shrine of Boethiah.").'
  T['Talk to Duma gro-Lag about "sculptor" (choose: "No, I\'m not interested in your work.").'] =
    'Parla con Duma gro-Lag di "sculptor" (scegli: "No, I\'m not interested in your work.").'
  T['Talk to Duma gro-Lag about "sculptor".'] = 'Parla con Duma gro-Lag di "sculptor".'
  T['Talk to Duma gro-Lag.'] = 'Parla con Duma gro-Lag.'
  T['Talk to Durbul gro-Rush.'] = 'Parla con Durbul gro-Rush.'
  T['Talk to Dutadalk about "Nerevarine".'] = 'Parla con Dutadalk di "Nerevarine".'
  T['Talk to Duvianus Platorius about "Addhiranirr" (choose: "I think you might find her in the underworks.").'] =
    'Parla con Duvianus Platorius di "Addhiranirr" (scegli: "I think you might find her in the underworks.").'
  T['Talk to Duvianus Platorius about "Addhiranirr" (choose: "[Lie.] Yes, she just took a gondola to the mainland.").'] =
    'Parla con Duvianus Platorius di "Addhiranirr" (scegli: "[Lie.] Yes, she just took a gondola to the mainland.").'
  T['Talk to Edd "Fast Eddie" Theman about "Amulet of Unity".'] =
    'Parla con Edd "Fast Eddie" Theman di "Amulet of Unity".'
  T['Talk to Edd "Fast Eddie" Theman about "Ring of Equity".'] =
    'Parla con Edd "Fast Eddie" Theman di "Ring of Equity".'
  T['Talk to Edras Oril (choose: "I suppose. Follow me.").'] =
    'Parla con Edras Oril (scegli: "I suppose. Follow me.").'
  T['Talk to Edras Oril (choose: "No. Never mind.").'] = 'Parla con Edras Oril (scegli: "No. Never mind.").'
  T['Talk to Edras Oril about "kagouti".'] = 'Parla con Edras Oril di "kagouti".'
  T['Talk to Edras Oril about "my friend" (choose: "Another way? Such as? > Nothing comes to mind. I\'ll try and get rid of the kagouti for you.").'] =
    'Parla con Edras Oril di "my friend" (scegli: "Another way? Such as? > Nothing comes to mind. I\'ll try and get rid of the kagouti for you.").'
  T['Talk to Edras Oril about "my friend" (choose: "Follow me.").'] =
    'Parla con Edras Oril di "my friend" (scegli: "Follow me.").'
  T['Talk to Edras Oril about "my friend" (choose: "I don\'t have time for this. You\'re on your own.").'] =
    'Parla con Edras Oril di "my friend" (scegli: "I don\'t have time for this. You\'re on your own.").'
  T['Talk to Edras Oril about "my friend" (choose: "I\'ll get rid of the kagouti.").'] =
    'Parla con Edras Oril di "my friend" (scegli: "I\'ll get rid of the kagouti.").'
  T['Talk to Edras Oril about "my friend".'] = 'Parla con Edras Oril di "my friend".'
  T['Talk to Edras Oril.'] = 'Parla con Edras Oril.'
  T['Talk to Edryno Arethi about "Murudius Flaeus" (choose: "Murudius Flaeus is dead.").'] =
    'Parla con Edryno Arethi di "Murudius Flaeus" (scegli: "Murudius Flaeus is dead.").'
  T['Talk to Edryno Arethi about "Murudius Flaeus".'] = 'Parla con Edryno Arethi di "Murudius Flaeus".'
  T['Talk to Edryno Arethi about "Odirniran".'] = 'Parla con Edryno Arethi di "Odirniran".'
  T['Talk to Edryno Arethi about "Prelude".'] = 'Parla con Edryno Arethi di "Prelude".'
  T['Talk to Edryno Arethi about "Ralen Tilvur".'] = 'Parla con Edryno Arethi di "Ralen Tilvur".'
  T['Talk to Edryno Arethi about "Tarvyn Faren".'] = 'Parla con Edryno Arethi di "Tarvyn Faren".'
  T['Talk to Edryno Arethi about "ebony trade".'] = 'Parla con Edryno Arethi di "ebony trade".'
  T['Talk to Edryno Arethi about "game rats".'] = 'Parla con Edryno Arethi di "game rats".'
  T['Talk to Edryno Arethi about "sealed report".'] = 'Parla con Edryno Arethi di "sealed report".'
  T['Talk to Edwinna Elbert about "Bethamez".'] = 'Parla con Edwinna Elbert di "Bethamez".'
  T['Talk to Edwinna Elbert about "Chimarvamidium" (choose: "Yes.").'] =
    'Parla con Edwinna Elbert di "Chimarvamidium" (scegli: "Yes.").'
  T['Talk to Edwinna Elbert about "Chimarvamidium".'] = 'Parla con Edwinna Elbert di "Chimarvamidium".'
  T['Talk to Edwinna Elbert about "Chronicles of Nchuleft" (choose: "Yes.").'] =
    'Parla con Edwinna Elbert di "Chronicles of Nchuleft" (scegli: "Yes.").'
  T['Talk to Edwinna Elbert about "Detect Creatures Potion".'] =
    'Parla con Edwinna Elbert di "Detect Creatures Potion".'
  T['Talk to Edwinna Elbert about "Dwemer Tube" (choose: "Yes.").'] =
    'Parla con Edwinna Elbert di "Dwemer Tube" (scegli: "Yes.").'
  T['Talk to Edwinna Elbert about "Huleen\'s hut" (choose: "He summoned a Scamp and it killed him.").'] =
    'Parla con Edwinna Elbert di "Huleen\'s hut" (scegli: "He summoned a Scamp and it killed him.").'
  T['Talk to Edwinna Elbert about "Huleen\'s hut" (choose: "I killed the little runt.").'] =
    'Parla con Edwinna Elbert di "Huleen\'s hut" (scegli: "I killed the little runt.").'
  T['Talk to Edwinna Elbert about "Huleen\'s hut" (choose: "Yes.").'] =
    'Parla con Edwinna Elbert di "Huleen\'s hut" (scegli: "Yes.").'
  T['Talk to Edwinna Elbert about "Huleen\'s hut".'] = 'Parla con Edwinna Elbert di "Huleen\'s hut".'
  T['Talk to Edwinna Elbert about "alms for the poor".'] = 'Parla con Edwinna Elbert di "alms for the poor".'
  T['Talk to Edwinna Elbert about "blueprints".'] = 'Parla con Edwinna Elbert di "blueprints".'
  T['Talk to Edwinna Elbert about "duties".'] = 'Parla con Edwinna Elbert di "duties".'
  T['Talk to Edwinna Elbert about "excavation report".'] = 'Parla con Edwinna Elbert di "excavation report".'
  T['Talk to Eiruki Hearth-Healer about "alms for the poor".'] =
    'Parla con Eiruki Hearth-Healer di "alms for the poor".'
  T['Talk to Elam Andas about "seven victims" (choose: "Continue").'] =
    'Parla con Elam Andas di "seven victims" (scegli: "Continue").'
  T['Talk to Elam Andas about "witnesses".'] = 'Parla con Elam Andas di "witnesses".'
  T['Talk to Elam Andas about "work" (choose: "Continue > I\'d like the belt.").'] =
    'Parla con Elam Andas di "work" (scegli: "Continue > I\'d like the belt.").'
  T['Talk to Elam Andas about "work" (choose: "Continue > I\'d like the helm and cuirass.").'] =
    'Parla con Elam Andas di "work" (scegli: "Continue > I\'d like the helm and cuirass.").'
  T['Talk to Elbert Nermarc about "stolen book".'] = 'Parla con Elbert Nermarc di "stolen book".'
  T['Talk to Elbert Nermarc about "strange devices".'] = 'Parla con Elbert Nermarc di "strange devices".'
  T['Talk to Eleedal-Lei about "slave rebellion" (choose: "Listen to their grievances. > Keep listening. > Agree to free them.").'] =
    'Parla con Eleedal-Lei di "slave rebellion" (scegli: "Listen to their grievances. > Keep listening. > Agree to free them.").'
  T['Talk to Elone about "Balmora".'] = 'Parla con Elone di "Balmora".'
  T['Talk to Emusette Bracques about "Maurrie Aurmine".'] =
    'Parla con Emusette Bracques di "Maurrie Aurmine".'
  T['Talk to Enar Releth about "Mouth".'] = 'Parla con Enar Releth di "Mouth".'
  T['Talk to Enar Releth about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Enar Releth di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Endris Dilmyn about "Sixth House".'] = 'Parla con Endris Dilmyn di "Sixth House".'
  T['Talk to Endryn Llethan about "Ihinipalit".'] = 'Parla con Endryn Llethan di "Ihinipalit".'
  T['Talk to Endryn Llethan about "Sanctus Shrine" (choose: "Take vow of silence").'] =
    'Parla con Endryn Llethan di "Sanctus Shrine" (scegli: "Take vow of silence").'
  T['Talk to Endryn Llethan about "Sanctus Shrine".'] = 'Parla con Endryn Llethan di "Sanctus Shrine".'
  T['Talk to Endryn Llethan about "Shoes of St. Rilms".'] =
    'Parla con Endryn Llethan di "Shoes of St. Rilms".'
  T['Talk to Endryn Llethan about "duties".'] = 'Parla con Endryn Llethan di "duties".'
  T['Talk to Endryn Llethan about "leave Vivec City".'] = 'Parla con Endryn Llethan di "leave Vivec City".'
  T['Talk to Eno Hlaalu about "Ald Sotha".'] = 'Parla con Eno Hlaalu di "Ald Sotha".'
  T['Talk to Eno Hlaalu about "Assernerairan".'] = 'Parla con Eno Hlaalu di "Assernerairan".'
  T['Talk to Eno Hlaalu about "Dark Brotherhood".'] = 'Parla con Eno Hlaalu di "Dark Brotherhood".'
  T['Talk to Eno Hlaalu about "Grandmaster" (choose: "Allow him to retire.").'] =
    'Parla con Eno Hlaalu di "Grandmaster" (scegli: "Allow him to retire.").'
  T['Talk to Eno Hlaalu about "Grandmaster".'] = 'Parla con Eno Hlaalu di "Grandmaster".'
  T['Talk to Eno Hlaalu about "Movis Darys".'] = 'Parla con Eno Hlaalu di "Movis Darys".'
  T['Talk to Eno Hlaalu about "Sanguine Fleetness".'] = 'Parla con Eno Hlaalu di "Sanguine Fleetness".'
  T['Talk to Eno Hlaalu about "Sanguine Sublime Wisdom".'] =
    'Parla con Eno Hlaalu di "Sanguine Sublime Wisdom".'
  T['Talk to Eno Hlaalu about "join the Morag Tong" (choose: "What do you stand for? > Yes. I wish to bring honor to the Guild.").'] =
    'Parla con Eno Hlaalu di "join the Morag Tong" (scegli: "What do you stand for? > Yes. I wish to bring honor to the Guild.").'
  T['Talk to Eno Hlaalu about "join the Morag Tong" (choose: "Yes, I will join.").'] =
    'Parla con Eno Hlaalu di "join the Morag Tong" (scegli: "Yes, I will join.").'
  T['Talk to Eno Hlaalu about "join the Morag Tong".'] = 'Parla con Eno Hlaalu di "join the Morag Tong".'
  T['Talk to Eno Hlaalu about "ultimatum".'] = 'Parla con Eno Hlaalu di "ultimatum".'
  T['Talk to Eno Romari about "End of Times".'] = 'Parla con Eno Romari di "End of Times".'
  T['Talk to Eno Romari about "the Cleansing".'] = 'Parla con Eno Romari di "the Cleansing".'
  T['Talk to Eralane Hledas about "Sixth House".'] = 'Parla con Eralane Hledas di "Sixth House".'
  T['Talk to Eralane Hledas.'] = 'Parla con Eralane Hledas.'
  T['Talk to Eraldil about "latest rumors".'] = 'Parla con Eraldil di "latest rumors".'
  T['Talk to Eraldil about "love letter".'] = 'Parla con Eraldil di "love letter".'
  T['Talk to Erich the Unworthy about "Mirisa never returned".'] =
    'Parla con Erich the Unworthy di "Mirisa never returned".'
  T['Talk to Erna the Quiet about "Mirisa never returned".'] =
    'Parla con Erna the Quiet di "Mirisa never returned".'
  T['Talk to Erranil about "alms for the poor".'] = 'Parla con Erranil di "alms for the poor".'
  T['Talk to Erur-Dan about "my story".'] = 'Parla con Erur-Dan di "my story".'
  T['Talk to Estoril about "alms for the poor".'] = 'Parla con Estoril di "alms for the poor".'
  T['Talk to Ethys Savil about "filthy lizard".'] = 'Parla con Ethys Savil di "filthy lizard".'
  T['Talk to Ethys Savil.'] = 'Parla con Ethys Savil.'
  T['Talk to Ettiene of Glenmoril Wyrd (choose: "No, I\'d like to keep my gift of lycanthropy.").'] =
    'Parla con Ettiene of Glenmoril Wyrd (scegli: "No, I\'d like to keep my gift of lycanthropy.").'
  T['Talk to Ettiene of Glenmoril Wyrd (choose: "Yes, I\'d like to rid myself of lycanthropy forever.").'] =
    'Parla con Ettiene of Glenmoril Wyrd (scegli: "Yes, I\'d like to rid myself of lycanthropy forever.").'
  T['Talk to Ettiene of Glenmoril Wyrd.'] = 'Parla con Ettiene of Glenmoril Wyrd.'
  T['Talk to Eydis Fire-Eye about "Dura gra-Bol".'] = 'Parla con Eydis Fire-Eye di "Dura gra-Bol".'
  T['Talk to Eydis Fire-Eye about "Orcs at a Daedric ruin".'] =
    'Parla con Eydis Fire-Eye di "Orcs at a Daedric ruin".'
  T['Talk to Eydis Fire-Eye about "Sarano Tomb".'] = 'Parla con Eydis Fire-Eye di "Sarano Tomb".'
  T['Talk to Eydis Fire-Eye about "Shulk Egg Mine".'] = 'Parla con Eydis Fire-Eye di "Shulk Egg Mine".'
  T['Talk to Eydis Fire-Eye about "Telvanni agents".'] = 'Parla con Eydis Fire-Eye di "Telvanni agents".'
  T['Talk to Eydis Fire-Eye about "Verethi Gang".'] = 'Parla con Eydis Fire-Eye di "Verethi Gang".'
  T['Talk to Eydis Fire-Eye about "cave rat".'] = 'Parla con Eydis Fire-Eye di "cave rat".'
  T['Talk to Eydis Fire-Eye about "code book".'] = 'Parla con Eydis Fire-Eye di "code book".'
  T['Talk to Eydis Fire-Eye about "debt money".'] = 'Parla con Eydis Fire-Eye di "debt money".'
  T['Talk to Eydis Fire-Eye about "egg poachers".'] = 'Parla con Eydis Fire-Eye di "egg poachers".'
  T['Talk to Fainertil about "Caryarel".'] = 'Parla con Fainertil di "Caryarel".'
  T['Talk to Falanaamo about "shirt and vest".'] = 'Parla con Falanaamo di "shirt and vest".'
  T['Talk to Falanu Indaren about "wild nix hounds" (choose: "I\'ll look for your husband.").'] =
    'Parla con Falanu Indaren di "wild nix hounds" (scegli: "I\'ll look for your husband.").'
  T['Talk to Falanu Indaren about "wild nix hounds" (choose: "I\'m sorry. There is nothing I can do for you.").'] =
    'Parla con Falanu Indaren di "wild nix hounds" (scegli: "I\'m sorry. There is nothing I can do for you.").'
  T['Talk to Falanu Indaren about "wild nix hounds".'] = 'Parla con Falanu Indaren di "wild nix hounds".'
  T['Talk to Falanu Indaren.'] = 'Parla con Falanu Indaren.'
  T['Talk to Falco Galenus about "Elberoth".'] = 'Parla con Falco Galenus di "Elberoth".'
  T['Talk to Falco Galenus about "Seler Favelnim".'] = 'Parla con Falco Galenus di "Seler Favelnim".'
  T['Talk to Falco Galenus about "Skaal attack".'] = 'Parla con Falco Galenus di "Skaal attack".'
  T['Talk to Falco Galenus about "Spriggans".'] = 'Parla con Falco Galenus di "Spriggans".'
  T['Talk to Falco Galenus about "Uryn Maren".'] = 'Parla con Falco Galenus di "Uryn Maren".'
  T['Talk to Falco Galenus about "aiding me" (choose: "Yes. I will help you.").'] =
    'Parla con Falco Galenus di "aiding me" (scegli: "Yes. I will help you.").'
  T['Talk to Falco Galenus about "aiding me".'] = 'Parla con Falco Galenus di "aiding me".'
  T['Talk to Falco Galenus about "assassinated".'] = 'Parla con Falco Galenus di "assassinated".'
  T['Talk to Falco Galenus about "assignment".'] = 'Parla con Falco Galenus di "assignment".'
  T['Talk to Falco Galenus about "decision".'] = 'Parla con Falco Galenus di "decision".'
  T['Talk to Falco Galenus about "discovery".'] = 'Parla con Falco Galenus di "discovery".'
  T['Talk to Falco Galenus about "estate".'] = 'Parla con Falco Galenus di "estate".'
  T['Talk to Falco Galenus about "extra payment".'] = 'Parla con Falco Galenus di "extra payment".'
  T['Talk to Falco Galenus about "get rid of him".'] = 'Parla con Falco Galenus di "get rid of him".'
  T['Talk to Falco Galenus about "grove".'] = 'Parla con Falco Galenus di "grove".'
  T['Talk to Falco Galenus about "hire guards" (choose: "Afer Flaccus and Garnas Uvalen.").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Afer Flaccus and Garnas Uvalen.").'
  T['Talk to Falco Galenus about "hire guards" (choose: "Afer Flaccus and Gratian Caerellius.").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Afer Flaccus and Gratian Caerellius.").'
  T['Talk to Falco Galenus about "hire guards" (choose: "Afer Flaccus, Gratian Caerellius, and Garnas Uvalen").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Afer Flaccus, Gratian Caerellius, and Garnas Uvalen").'
  T['Talk to Falco Galenus about "hire guards" (choose: "Afer Flaccus.").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Afer Flaccus.").'
  T['Talk to Falco Galenus about "hire guards" (choose: "Garnas Uvalen.").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Garnas Uvalen.").'
  T['Talk to Falco Galenus about "hire guards" (choose: "Gratian Caerellius and Garnas Uvalen.").'] =
    'Parla con Falco Galenus di "hire guards" (scegli: "Gratian Caerellius and Garnas Uvalen.").'
  T['Talk to Falco Galenus about "hire guards".'] = 'Parla con Falco Galenus di "hire guards".'
  T['Talk to Falco Galenus about "pick axes".'] = 'Parla con Falco Galenus di "pick axes".'
  T['Talk to Falco Galenus about "report".'] = 'Parla con Falco Galenus di "report".'
  T['Talk to Falco Galenus about "seen anything".'] = 'Parla con Falco Galenus di "seen anything".'
  T['Talk to Falco Galenus.'] = 'Parla con Falco Galenus.'
  T['Talk to Falena Hlaren about "Hrundi\'s woman".'] = 'Parla con Falena Hlaren di "Hrundi\'s woman".'
  T['Talk to Fallaise of Glenmoril Wyrd.'] = 'Parla con Fallaise of Glenmoril Wyrd.'
  T['Talk to Faral Retheran about "Dagoth Tanis" (choose: "Dagoth Tanis is dead, but I did not find the ring.").'] =
    'Parla con Faral Retheran di "Dagoth Tanis" (scegli: "Dagoth Tanis is dead, but I did not find the ring.").'
  T['Talk to Faral Retheran about "Dagoth Tanis".'] = 'Parla con Faral Retheran di "Dagoth Tanis".'
  T['Talk to Faral Retheran about "Raynasa Rethan".'] = 'Parla con Faral Retheran di "Raynasa Rethan".'
  T['Talk to Faral Retheran about "Redas Tomb".'] = 'Parla con Faral Retheran di "Redas Tomb".'
  T['Talk to Faral Retheran about "Reynel Uvirith".'] = 'Parla con Faral Retheran di "Reynel Uvirith".'
  T['Talk to Faral Retheran about "duel".'] = 'Parla con Faral Retheran di "duel".'
  T['Talk to Faral Retheran about "slander".'] = 'Parla con Faral Retheran di "slander".'
  T['Talk to Fargoth about "ring".'] = 'Parla con Fargoth di "ring".'
  T['Talk to Farvyn Oreyn about "Kharag gro-Khar".'] = 'Parla con Farvyn Oreyn di "Kharag gro-Khar".'
  T['Talk to Fasele Viralaine about "latest rumors".'] = 'Parla con Fasele Viralaine di "latest rumors".'
  T['Talk to Fathasa Llethri about "convinced my son".'] = 'Parla con Fathasa Llethri di "convinced my son".'
  T["Talk to Fathasa Llethri in Llethri Manor, Ald'ruhn."] =
    "Parla con Fathasa Llethri a Villa Llethri, Ald'ruhn."
  T['Talk to Favel Gobor about "filthy lizard".'] = 'Parla con Favel Gobor di "filthy lizard".'
  T['Talk to Faves Andas about "Shishi".'] = 'Parla con Faves Andas di "Shishi".'
  T['Talk to Fedris Hler about "Altmer trainers".'] = 'Parla con Fedris Hler di "Altmer trainers".'
  T['Talk to Fedris Hler about "Barilzar\'s Mazed Band".'] =
    'Parla con Fedris Hler di "Barilzar\'s Mazed Band".'
  T['Talk to Fedris Hler about "goblin army".'] = 'Parla con Fedris Hler di "goblin army".'
  T['Talk to Fedris Hler about "investigate the disturbance".'] =
    'Parla con Fedris Hler di "investigate the disturbance".'
  T['Talk to Fedris Hler about "new recruits".'] = 'Parla con Fedris Hler di "new recruits".'
  T['Talk to Fedris Hler about "service to our Lady".'] = 'Parla con Fedris Hler di "service to our Lady".'
  T['Talk to Fedris Hler.'] = 'Parla con Fedris Hler.'
  T['Talk to Fedris Tharen.'] = 'Parla con Fedris Tharen.'
  T['Talk to Felisa Ulessen about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Felisa Ulessen di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Felisa Ulessen about "new clothes".'] = 'Parla con Felisa Ulessen di "new clothes".'
  T['Talk to Felisa Ulessen about "slave rebellion".'] = 'Parla con Felisa Ulessen di "slave rebellion".'
  T['Talk to Felvan Ienith about "scared".'] = 'Parla con Felvan Ienith di "scared".'
  T['Talk to Felvan Ienith.'] = 'Parla con Felvan Ienith.'
  T['Talk to Fevyn Ralen about "Cassius Olcinius".'] = 'Parla con Fevyn Ralen di "Cassius Olcinius".'
  T['Talk to Fevyn Ralen about "debt to pay" (choose: "He should learn to pay his own debts.").'] =
    'Parla con Fevyn Ralen di "debt to pay" (scegli: "He should learn to pay his own debts.").'
  T['Talk to Fjol about "murderous outlaws" (choose: "Give Fjol 100 septims").'] =
    'Parla con Fjol di "murderous outlaws" (scegli: "Give Fjol 100 septims").'
  T['Talk to Fjol about "murderous outlaws" (choose: "Give Fjol 100 septims.").'] =
    'Parla con Fjol di "murderous outlaws" (scegli: "Give Fjol 100 septims.").'
  T['Talk to Fjol about "murderous outlaws".'] = 'Parla con Fjol di "murderous outlaws".'
  T['Talk to Flacassia Fauseius about "Mossanon".'] = 'Parla con Flacassia Fauseius di "Mossanon".'
  T['Talk to Flame Atronach about "riddle" (choose: "Lead.").'] =
    'Parla con Flame Atronach di "riddle" (scegli: "Lead.").'
  T['Talk to Fonus Rathryon about "help a poor pilgrim" (choose: "I can escort you to Koal Cave.").'] =
    'Parla con Fonus Rathryon di "help a poor pilgrim" (scegli: "I can escort you to Koal Cave.").'
  T['Talk to Fonus Rathryon about "help a poor pilgrim" (choose: "I\'m sorry. I cannot help you.").'] =
    'Parla con Fonus Rathryon di "help a poor pilgrim" (scegli: "I\'m sorry. I cannot help you.").'
  T['Talk to Fonus Rathryon about "help a poor pilgrim".'] =
    'Parla con Fonus Rathryon di "help a poor pilgrim".'
  T['Talk to Fonus Rathryon.'] = 'Parla con Fonus Rathryon.'
  T['Talk to Forven Berano about "evidence of conspiracy" (choose: "Warn Forven Berano, and let him escape.").'] =
    'Parla con Forven Berano di "evidence of conspiracy" (scegli: "Warn Forven Berano, and let him escape.").'
  T['Talk to Foryn Gilnith about "murder of Processus Vitellius" (choose: "I believe what you say. I\'ll say nothing to the authorities.").'] =
    'Parla con Foryn Gilnith di "murder of Processus Vitellius" (scegli: "I believe what you say. I\'ll say nothing to the authorities.").'
  T['Talk to Foryn Gilnith about "murder of Processus Vitellius" (choose: "Sorry, that is no excuse for murder, and your punishment has been decided.").'] =
    'Parla con Foryn Gilnith di "murder of Processus Vitellius" (scegli: "Sorry, that is no excuse for murder, and your punishment has been decided.").'
  T['Talk to Foryn Gilnith about "murder of Processus Vitellius".'] =
    'Parla con Foryn Gilnith di "murder of Processus Vitellius".'
  T['Talk to Frald the White about "Honthjolf".'] = 'Parla con Frald the White di "Honthjolf".'
  T['Talk to Frald the White about "Saprius Entius".'] = 'Parla con Frald the White di "Saprius Entius".'
  T['Talk to Frald the White about "courtesy".'] = 'Parla con Frald the White di "courtesy".'
  T['Talk to Frald the White about "slander".'] = 'Parla con Frald the White di "slander".'
  T['Talk to Frelene Acques about "escape" (choose: "Let\'s make a run for it.").'] =
    'Parla con Frelene Acques di "escape" (scegli: "Let\'s make a run for it.").'
  T['Talk to Frost  Atronach about "riddle" (choose: "You will slay me with your sword.").'] =
    'Parla con Frost  Atronach di "riddle" (scegli: "You will slay me with your sword.").'
  T['Talk to Furius Acilius about "Lord\'s Mail".'] = 'Parla con Furius Acilius di "Lord\'s Mail".'
  T['Talk to Gadayn Andarys about "backup plan" (choose: "I\'ll deliver the potion for you.").'] =
    'Parla con Gadayn Andarys di "backup plan" (scegli: "I\'ll deliver the potion for you.").'
  T['Talk to Gadayn Andarys about "backup plan" (choose: "Perhaps you might speak to her cousin, instead.").'] =
    'Parla con Gadayn Andarys di "backup plan" (scegli: "Perhaps you might speak to her cousin, instead.").'
  T['Talk to Gadayn Andarys about "backup plan".'] = 'Parla con Gadayn Andarys di "backup plan".'
  T['Talk to Gadayn Andarys about "deliver the potion".'] =
    'Parla con Gadayn Andarys di "deliver the potion".'
  T['Talk to Gadayn Andarys about "love letter".'] = 'Parla con Gadayn Andarys di "love letter".'
  T['Talk to Gadayn Andarys about "nothing could be better".'] =
    'Parla con Gadayn Andarys di "nothing could be better".'
  T['Talk to Gadayn Andarys about "spoken to Eraldil".'] = 'Parla con Gadayn Andarys di "spoken to Eraldil".'
  T['Talk to Gadayn Andarys.'] = 'Parla con Gadayn Andarys.'
  T['Talk to Gadela Andus about "Nads Tharen".'] = 'Parla con Gadela Andus di "Nads Tharen".'
  T['Talk to Gaea Artoria about "Nord village".'] = 'Parla con Gaea Artoria di "Nord village".'
  T['Talk to Gaea Artoria about "assist you" (choose: "I would like you to work with me.").'] =
    'Parla con Gaea Artoria di "assist you" (scegli: "I would like you to work with me.").'
  T['Talk to Gaea Artoria about "find the Captain".'] = 'Parla con Gaea Artoria di "find the Captain".'
  T['Talk to Gaea Artoria about "weapons being smuggled".'] =
    'Parla con Gaea Artoria di "weapons being smuggled".'
  T['Talk to Gaenor about "Favor".'] = 'Parla con Gaenor di "Favor".'
  T['Talk to Galms Seles about "game of shells" (choose: "You\'re going to have to stop, Galms. I know you\'re hustling people.").'] =
    'Parla con Galms Seles di "game of shells" (scegli: "You\'re going to have to stop, Galms. I know you\'re hustling people.").'
  T['Talk to Galos Mathendis about "Cure Blight".'] = 'Parla con Galos Mathendis di "Cure Blight".'
  T['Talk to Galos Mathendis about "Daedra Skin".'] = 'Parla con Galos Mathendis di "Daedra Skin".'
  T['Talk to Galos Mathendis about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Galos Mathendis di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Galos Mathendis about "coded message".'] = 'Parla con Galos Mathendis di "coded message".'
  T['Talk to Galsa Andrano about "discontent in the Temple" (choose: "Listen patiently and sympathetically. > Ask about the Temple and King Helseth").'] =
    'Parla con Galsa Andrano di "discontent in the Temple" (scegli: "Listen patiently and sympathetically. > Ask about the Temple and King Helseth").'
  T['Talk to Galsa Andrano about "discontent in the Temple" (choose: "Mention Mehra Milo and the Dissident Priests.").'] =
    'Parla con Galsa Andrano di "discontent in the Temple" (scegli: "Mention Mehra Milo and the Dissident Priests.").'
  T['Talk to Galsa Gindu about "attract more settlers".'] =
    'Parla con Galsa Gindu di "attract more settlers".'
  T['Talk to Galsa Gindu about "hire guards".'] = 'Parla con Galsa Gindu di "hire guards".'
  T['Talk to Galsa Gindu about "stronghold".'] = 'Parla con Galsa Gindu di "stronghold".'
  T['Talk to Galthragoth about "alms for the poor".'] = 'Parla con Galthragoth di "alms for the poor".'
  T['Talk to Galtis Guvron about "ash statue".'] = 'Parla con Galtis Guvron di "ash statue".'
  T['Talk to Galuro Belan about "leaflet" (choose: "I will expose your lies.").'] =
    'Parla con Galuro Belan di "leaflet" (scegli: "I will expose your lies.").'
  T['Talk to Galuro Belan about "leaflet" (choose: "I\'ll keep your secret.").'] =
    'Parla con Galuro Belan di "leaflet" (scegli: "I\'ll keep your secret.").'
  T['Talk to Galuro Belan about "leaflet".'] = 'Parla con Galuro Belan di "leaflet".'
  T['Talk to Galyn Arvel about "need wives" (choose: "The Twin Lamps light the way to freedom. Send your slaves to Indarys Manor.").'] =
    'Parla con Galyn Arvel di "need wives" (scegli: "The Twin Lamps light the way to freedom. Send your slaves to Indarys Manor.").'
  T['Talk to Galyn Arvel about "slavery".'] = 'Parla con Galyn Arvel di "slavery".'
  T['Talk to Gamin Girith about "seen anything".'] = 'Parla con Gamin Girith di "seen anything".'
  T['Talk to Garisa Llethri about "Caldera ebony mines".'] =
    'Parla con Garisa Llethri di "Caldera ebony mines".'
  T['Talk to Garisa Llethri about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Garisa Llethri di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Garisa Llethri about "Redoran Hortator".'] = 'Parla con Garisa Llethri di "Redoran Hortator".'
  T['Talk to Garnas Uvalen about "hire guards".'] = 'Parla con Garnas Uvalen di "hire guards".'
  T['Talk to Gashnakh gra-Mughol.'] = 'Parla con Gashnakh gra-Mughol.'
  T['Talk to Gavas Drin about "Barilzar\'s Mazed Band".'] =
    'Parla con Gavas Drin di "Barilzar\'s Mazed Band".'
  T['Talk to Gavas Drin about "Shrine of the Dead".'] = 'Parla con Gavas Drin di "Shrine of the Dead".'
  T['Talk to Gavas Drin about "must be cleansed".'] = 'Parla con Gavas Drin di "must be cleansed".'
  T['Talk to Gavas Drin about "service to our Lady".'] = 'Parla con Gavas Drin di "service to our Lady".'
  T['Talk to Gavis Velas about "my unfortunate brother".'] =
    'Parla con Gavis Velas di "my unfortunate brother".'
  T['Talk to Gee-Pop Varis about "Trels Varis".'] = 'Parla con Gee-Pop Varis di "Trels Varis".'
  T['Talk to Geilir the Mumbling about "eternal wakefulness".'] =
    'Parla con Geilir the Mumbling di "eternal wakefulness".'
  T['Talk to Geilir the Mumbling about "my only friend" (choose: "I\'ll rescue Oddfrid for you, Geilir.").'] =
    'Parla con Geilir the Mumbling di "my only friend" (scegli: "I\'ll rescue Oddfrid for you, Geilir.").'
  T['Talk to Gentleman Jim Stacey about "Bal Molagmer".'] =
    'Parla con Gentleman Jim Stacey di "Bal Molagmer".'
  T['Talk to Gentleman Jim Stacey about "Bitter Cup" (choose: "Yeah. I blew it.").'] =
    'Parla con Gentleman Jim Stacey di "Bitter Cup" (scegli: "Yeah. I blew it.").'
  T['Talk to Gentleman Jim Stacey about "Bitter Cup".'] = 'Parla con Gentleman Jim Stacey di "Bitter Cup".'
  T['Talk to Gentleman Jim Stacey about "Brallion\'s Ring".'] =
    'Parla con Gentleman Jim Stacey di "Brallion\'s Ring".'
  T['Talk to Gentleman Jim Stacey about "Dwemer goblet".'] =
    'Parla con Gentleman Jim Stacey di "Dwemer goblet".'
  T['Talk to Gentleman Jim Stacey about "Enamor".'] = 'Parla con Gentleman Jim Stacey di "Enamor".'
  T['Talk to Gentleman Jim Stacey about "Hlervu Locket".'] =
    'Parla con Gentleman Jim Stacey di "Hlervu Locket".'
  T['Talk to Gentleman Jim Stacey about "Hrundi\'s woman".'] =
    'Parla con Gentleman Jim Stacey di "Hrundi\'s woman".'
  T['Talk to Gentleman Jim Stacey about "Ienith".'] = 'Parla con Gentleman Jim Stacey di "Ienith".'
  T['Talk to Gentleman Jim Stacey about "Nads Tharen".'] = 'Parla con Gentleman Jim Stacey di "Nads Tharen".'
  T['Talk to Gentleman Jim Stacey about "Sjoring Hard-Heart".'] =
    'Parla con Gentleman Jim Stacey di "Sjoring Hard-Heart".'
  T['Talk to Gentleman Jim Stacey about "corruption".'] = 'Parla con Gentleman Jim Stacey di "corruption".'
  T['Talk to Gentleman Jim Stacey about "forged land deed".'] =
    'Parla con Gentleman Jim Stacey di "forged land deed".'
  T['Talk to Gentleman Jim Stacey about "help us fight".'] =
    'Parla con Gentleman Jim Stacey di "help us fight".'
  T['Talk to Gentleman Jim Stacey about "history books".'] =
    'Parla con Gentleman Jim Stacey di "history books".'
  T['Talk to Gentleman Jim Stacey about "join our cause".'] =
    'Parla con Gentleman Jim Stacey di "join our cause".'
  T['Talk to Geon Auline about "Droth Dagger" (choose: "Yes, I\'ll help.").'] =
    'Parla con Geon Auline di "Droth Dagger" (scegli: "Yes, I\'ll help.").'
  T['Talk to Geon Auline about "Droth Dagger".'] = 'Parla con Geon Auline di "Droth Dagger".'
  T['Talk to Geon Auline about "collector".'] = 'Parla con Geon Auline di "collector".'
  T['Talk to Ghost of Ulfgar the Unending.'] = 'Parla con Ghost of Ulfgar the Unending.'
  T['Talk to Gidar Verothan about "ready to go" (choose: "I\'m ready. Let\'s go.").'] =
    'Parla con Gidar Verothan di "ready to go" (scegli: "I\'m ready. Let\'s go.").'
  T['Talk to Gilvas Barelo about "Apographa".'] = 'Parla con Gilvas Barelo di "Apographa".'
  T['Talk to Gilvas Barelo about "Dagoth Ur".'] = 'Parla con Gilvas Barelo di "Dagoth Ur".'
  T['Talk to Gilvas Barelo about "Dissident Priests".'] = 'Parla con Gilvas Barelo di "Dissident Priests".'
  T['Talk to Gilvas Barelo about "Nerevar".'] = 'Parla con Gilvas Barelo di "Nerevar".'
  T['Talk to Gilvas Barelo about "Nerevarine".'] = 'Parla con Gilvas Barelo di "Nerevarine".'
  T['Talk to Gilvas Barelo about "Sixth House".'] = 'Parla con Gilvas Barelo di "Sixth House".'
  T['Talk to Gilvas Barelo about "The Lost Prophecy" (choose: "Continue").'] =
    'Parla con Gilvas Barelo di "The Lost Prophecy" (scegli: "Continue").'
  T['Talk to Gilvas Barelo about "The Seven Curses" (choose: "Continue > Continue").'] =
    'Parla con Gilvas Barelo di "The Seven Curses" (scegli: "Continue > Continue").'
  T['Talk to Gilvas Barelo about "lost prophecies" (choose: "Continue").'] =
    'Parla con Gilvas Barelo di "lost prophecies" (scegli: "Continue").'
  T['Talk to Gilvas Barelo.'] = 'Parla con Gilvas Barelo.'
  T['Talk to Gindrala Hleran about "strange man".'] = 'Parla con Gindrala Hleran di "strange man".'
  T['Talk to Giras Indaram about "armor repair debts" (choose: "I accept your challenge.").'] =
    'Parla con Giras Indaram di "armor repair debts" (scegli: "I accept your challenge.").'
  T['Talk to Giras Indaram about "armor repair debts" (choose: "Nevermind.").'] =
    'Parla con Giras Indaram di "armor repair debts" (scegli: "Nevermind.").'
  T['Talk to Giras Indaram about "armor repair debts".'] = 'Parla con Giras Indaram di "armor repair debts".'
  T['Talk to Golena Sadri.'] = 'Parla con Golena Sadri.'
  T['Talk to Gothren about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Gothren di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Grand Inquisitor about "proper authorization".'] =
    'Parla con Grand Inquisitor di "proper authorization".'
  T['Talk to Granny Varis about "Trels Varis".'] = 'Parla con Granny Varis di "Trels Varis".'
  T['Talk to Graring about "Stalhrim".'] = 'Parla con Graring di "Stalhrim".'
  T['Talk to Graring about "misuse it".'] = 'Parla con Graring di "misuse it".'
  T['Talk to Gratian Caerellius about "hire guards".'] = 'Parla con Gratian Caerellius di "hire guards".'
  T['Talk to Gualtierus Spurius about "make a deal" (choose: "I can\'t let you do that.").'] =
    'Parla con Gualtierus Spurius di "make a deal" (scegli: "I can\'t let you do that.").'
  T['Talk to Gualtierus Spurius about "make a deal" (choose: "You can go. Don\'t come back.").'] =
    'Parla con Gualtierus Spurius di "make a deal" (scegli: "You can go. Don\'t come back.").'
  T['Talk to Gualtierus Spurius about "make a deal".'] = 'Parla con Gualtierus Spurius di "make a deal".'
  T['Talk to Guard about "Antonius Nuncius".'] = 'Parla con Guard di "Antonius Nuncius".'
  T['Talk to Hainab Lasamsi about "pants".'] = 'Parla con Hainab Lasamsi di "pants".'
  T['Talk to Hairan about "guar hide shipment" (choose: "Thank you, friends. I will return the hides to the trader.").'] =
    'Parla con Hairan di "guar hide shipment" (scegli: "Thank you, friends. I will return the hides to the trader.").'
  T['Talk to Hairan about "guar hide shipment".'] = 'Parla con Hairan di "guar hide shipment".'
  T['Talk to Han-Ammu about "name you Nerevarine".'] = 'Parla con Han-Ammu di "name you Nerevarine".'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Give Robe of Erur-Dan the Wise and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Give Robe of Erur-Dan the Wise and make a little speech.").'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Give Sanit-Kil\'s Heart of Fire and make a little speech.").'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Give the Axe of Airan-Ammu and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Give the Axe of Airan-Ammu and make a little speech.").'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Show the amulet and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Show the amulet and make a little speech.").'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Show the axe and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Show the axe and make a little speech.").'
  T['Talk to Han-Ammu about "want to be ashkhan" (choose: "Show the robe and make a little speech.").'] =
    'Parla con Han-Ammu di "want to be ashkhan" (scegli: "Show the robe and make a little speech.").'
  T['Talk to Hanarai Assutlanipal about "ash statue".'] = 'Parla con Hanarai Assutlanipal di "ash statue".'
  T['Talk to Hannat Zainsubani about "armed escort" (choose: "No, keep folllowing me.").'] =
    'Parla con Hannat Zainsubani di "armed escort" (scegli: "No, keep folllowing me.").'
  T['Talk to Hannat Zainsubani about "armed escort" (choose: "Yes. Follow me.").'] =
    'Parla con Hannat Zainsubani di "armed escort" (scegli: "Yes. Follow me.").'
  T['Talk to Hannat Zainsubani.'] = 'Parla con Hannat Zainsubani.'
  T['Talk to Hasphat Antabolis about "Favor".'] = 'Parla con Hasphat Antabolis di "Favor".'
  T['Talk to Hasphat Antabolis about "Morrowind history".'] =
    'Parla con Hasphat Antabolis di "Morrowind history".'
  T['Talk to Hasphat Antabolis about "Nchuleftingth".'] = 'Parla con Hasphat Antabolis di "Nchuleftingth".'
  T['Talk to Hasphat Antabolis about "Sixth House".'] = 'Parla con Hasphat Antabolis di "Sixth House".'
  T['Talk to Hassour Zainsubani about "Ashlanders".'] = 'Parla con Hassour Zainsubani di "Ashlanders".'
  T['Talk to Hassour Zainsubani about "Hannat Zainsubani".'] =
    'Parla con Hassour Zainsubani di "Hannat Zainsubani".'
  T['Talk to Hassour Zainsubani about "thoughtful gift".'] =
    'Parla con Hassour Zainsubani di "thoughtful gift".'
  T['Talk to Hecerinde about "South Wall".'] = 'Parla con Hecerinde di "South Wall".'
  T['Talk to Heidmir about "alms for the poor".'] = 'Parla con Heidmir di "alms for the poor".'
  T['Talk to Helviane Desele about "debt money".'] = 'Parla con Helviane Desele di "debt money".'
  T['Talk to Helviane Desele about "latest rumors".'] = 'Parla con Helviane Desele di "latest rumors".'
  T['Talk to Helviane Desele about "need wives" (choose: "No, not for me, I need women to go to Indarys Manor.").'] =
    'Parla con Helviane Desele di "need wives" (scegli: "No, not for me, I need women to go to Indarys Manor.").'
  T['Talk to Hentus Yansurnummu about "pants".'] = 'Parla con Hentus Yansurnummu di "pants".'
  T['Talk to Hession about "all the problems out there" (choose: "Yes, I\'ve taken care of everything.").'] =
    'Parla con Hession di "all the problems out there" (scegli: "Yes, I\'ve taken care of everything.").'
  T['Talk to Hession about "some work" (choose: "No thanks. I don\'t have the time.").'] =
    'Parla con Hession di "some work" (scegli: "No thanks. I don\'t have the time.").'
  T['Talk to Hession about "some work" (choose: "Yes, I can do that.").'] =
    'Parla con Hession di "some work" (scegli: "Yes, I can do that.").'
  T['Talk to Hetman Abelmawia about "taxes from Gnisis".'] =
    'Parla con Hetman Abelmawia di "taxes from Gnisis".'
  T['Talk to Hetman Guls about "attract more settlers".'] =
    'Parla con Hetman Guls di "attract more settlers".'
  T['Talk to Hetman Guls about "need wives".'] = 'Parla con Hetman Guls di "need wives".'
  T['Talk to Hides His Eyes about "Hides His Eyes is Haj-Ei" (choose: "I am honor-bound to tell Bielle what I have learned.").'] =
    'Parla con Hides His Eyes di "Hides His Eyes is Haj-Ei" (scegli: "I am honor-bound to tell Bielle what I have learned.").'
  T['Talk to Hides His Eyes about "Hides His Eyes is Haj-Ei" (choose: "Your secret is save with me, friend.").'] =
    'Parla con Hides His Eyes di "Hides His Eyes is Haj-Ei" (scegli: "Your secret is save with me, friend.").'
  T['Talk to Hides His Eyes about "Hides His Eyes is Haj-Ei".'] =
    'Parla con Hides His Eyes di "Hides His Eyes is Haj-Ei".'
  T['Talk to Hides-His-Foot about "travel together" (choose: "Follow me.").'] =
    'Parla con Hides-His-Foot di "travel together" (scegli: "Follow me.").'
  T['Talk to High Ordinator.'] = 'Parla con High Ordinator.'
  T['Talk to High-Pockets (choose: "Continue").'] = 'Parla con High-Pockets (scegli: "Continue").'
  T['Talk to High-Pockets about "clay-brained Nord".'] = 'Parla con High-Pockets di "clay-brained Nord".'
  T['Talk to High-Pockets about "had my revenge" (choose: "No, I don\'t have time for this.").'] =
    'Parla con High-Pockets di "had my revenge" (scegli: "No, I don\'t have time for this.").'
  T['Talk to High-Pockets about "had my revenge" (choose: "Ok, let\'s go.").'] =
    'Parla con High-Pockets di "had my revenge" (scegli: "Ok, let\'s go.").'
  T['Talk to Hisin Deep-Raed about "enchantment" (choose: "I can help you. I\'ll find you a potion that will cure your paralyzation.").'] =
    'Parla con Hisin Deep-Raed di "enchantment" (scegli: "I can help you. I\'ll find you a potion that will cure your paralyzation.").'
  T['Talk to Hisin Deep-Raed about "enchantment" (choose: "I should be able to cure your paralyzation with a spell.").'] =
    'Parla con Hisin Deep-Raed di "enchantment" (scegli: "I should be able to cure your paralyzation with a spell.").'
  T['Talk to Hisin Deep-Raed about "enchantment" (choose: "Sorry, there\'s nothing I can do for you. You\'ll just have to wait for it to wear off.").'] =
    'Parla con Hisin Deep-Raed di "enchantment" (scegli: "Sorry, there\'s nothing I can do for you. You\'ll just have to wait for it to wear off.").'
  T['Talk to Hisin Deep-Raed about "enchantment".'] = 'Parla con Hisin Deep-Raed di "enchantment".'
  T['Talk to Hisin Deep-Raed about "spell to Cure Disease".'] =
    'Parla con Hisin Deep-Raed di "spell to Cure Disease".'
  T['Talk to Hisin Deep-Raed.'] = 'Parla con Hisin Deep-Raed.'
  T['Talk to Hlaren Ramoran about "Nalvilie Saren".'] = 'Parla con Hlaren Ramoran di "Nalvilie Saren".'
  T['Talk to Hlaren Ramoran about "Nalvyna Sarinith" (choose: "Tell him that Nalvyna cares for him. > Try to convince him.").'] =
    'Parla con Hlaren Ramoran di "Nalvyna Sarinith" (scegli: "Tell him that Nalvyna cares for him. > Try to convince him.").'
  T['Talk to Hlaren Ramoran about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Hlaren Ramoran di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Hlaren Ramoran about "Redoran Hortator".'] = 'Parla con Hlaren Ramoran di "Redoran Hortator".'
  T['Talk to Hlaren Ramoran about "taxes from Gnisis".'] = 'Parla con Hlaren Ramoran di "taxes from Gnisis".'
  T['Talk to Hloggar the Bloody about "evidence of conspiracy" (choose: "Warn Hloggar the Bloody, and let him escape.").'] =
    'Parla con Hloggar the Bloody di "evidence of conspiracy" (scegli: "Warn Hloggar the Bloody, and let him escape.").'
  T['Talk to Hlormar Wine-Sot about "Cloudcleaver" (choose: "It belongs with a true warrior. Me.").'] =
    'Parla con Hlormar Wine-Sot di "Cloudcleaver" (scegli: "It belongs with a true warrior. Me.").'
  T['Talk to Hlormar Wine-Sot about "Sosia\'s offer" (choose: "I believe Sosia.").'] =
    'Parla con Hlormar Wine-Sot di "Sosia\'s offer" (scegli: "I believe Sosia.").'
  T['Talk to Hlormar Wine-Sot about "Sosia\'s offer" (choose: "I\'ll side with you.").'] =
    'Parla con Hlormar Wine-Sot di "Sosia\'s offer" (scegli: "I\'ll side with you.").'
  T['Talk to Hlormar Wine-Sot about "bloody lies" (choose: "I believe Sosia.").'] =
    'Parla con Hlormar Wine-Sot di "bloody lies" (scegli: "I believe Sosia.").'
  T['Talk to Hlormar Wine-Sot about "bloody lies" (choose: "I\'ll side with you.").'] =
    'Parla con Hlormar Wine-Sot di "bloody lies" (scegli: "I\'ll side with you.").'
  T['Talk to Hlormar Wine-Sot about "festering witch" (choose: "I have too much else to do.").'] =
    'Parla con Hlormar Wine-Sot di "festering witch" (scegli: "I have too much else to do.").'
  T['Talk to Hlormar Wine-Sot about "festering witch" (choose: "I will help you find her.").'] =
    'Parla con Hlormar Wine-Sot di "festering witch" (scegli: "I will help you find her.").'
  T['Talk to Hlormar Wine-Sot about "festering witch".'] = 'Parla con Hlormar Wine-Sot di "festering witch".'
  T['Talk to Hlormar Wine-Sot about "taking Cloudcleaver" (choose: "Here\'s your axe, Hlormar.").'] =
    'Parla con Hlormar Wine-Sot di "taking Cloudcleaver" (scegli: "Here\'s your axe, Hlormar.").'
  T['Talk to Hlormar Wine-Sot about "taking Cloudcleaver" (choose: "It belongs with a true warrior. Me.").'] =
    'Parla con Hlormar Wine-Sot di "taking Cloudcleaver" (scegli: "It belongs with a true warrior. Me.").'
  T['Talk to Hoki about "alms for the poor".'] = 'Parla con Hoki di "alms for the poor".'
  T['Talk to Holmar about "back for another round" (choose: "Holmar, you\'re obviously drunk. Why don\'t you head out and sober up?").'] =
    'Parla con Holmar di "back for another round" (scegli: "Holmar, you\'re obviously drunk. Why don\'t you head out and sober up?").'
  T['Talk to Hort Ledd about "my story".'] = 'Parla con Hort Ledd di "my story".'
  T['Talk to Hrisskar Flat-Foot about "Fargoth\'s hiding place" (choose: "I\'ll do it.").'] =
    'Parla con Hrisskar Flat-Foot di "Fargoth\'s hiding place" (scegli: "I\'ll do it.").'
  T['Talk to Hrisskar Flat-Foot about "Fargoth\'s hiding place" (choose: "No thanks.").'] =
    'Parla con Hrisskar Flat-Foot di "Fargoth\'s hiding place" (scegli: "No thanks.").'
  T['Talk to Hrisskar Flat-Foot about "Fargoth\'s hiding place".'] =
    'Parla con Hrisskar Flat-Foot di "Fargoth\'s hiding place".'
  T['Talk to Hroldar the Strange.'] = 'Parla con Hroldar the Strange.'
  T['Talk to Hroldar; he hands you a letter from Carnius.'] =
    'Parla con Hroldar; ti consegna una lettera di Carnius.'
  T['Talk to Hrundi about "Corprus Stalker".'] = 'Parla con Hrundi di "Corprus Stalker".'
  T['Talk to Hrundi about "Dissapla Mine".'] = 'Parla con Hrundi di "Dissapla Mine".'
  T['Talk to Hrundi about "Dunirai Caverns".'] = 'Parla con Hrundi di "Dunirai Caverns".'
  T['Talk to Hrundi about "Engaer".'] = 'Parla con Hrundi di "Engaer".'
  T['Talk to Hrundi about "Nchurdamz".'] = 'Parla con Hrundi di "Nchurdamz".'
  T['Talk to Hrundi about "Pudai Egg Mine".'] = 'Parla con Hrundi di "Pudai Egg Mine".'
  T['Talk to Hrundi about "Rels Tenim".'] = 'Parla con Hrundi di "Rels Tenim".'
  T['Talk to Hrundi about "Sondaale of Shimmerene".'] = 'Parla con Hrundi di "Sondaale of Shimmerene".'
  T['Talk to Hrundi about "join our cause".'] = 'Parla con Hrundi di "join our cause".'
  T['Talk to Huleeya about "Nerevarine cult".'] = 'Parla con Huleeya di "Nerevarine cult".'
  T['Talk to Huleeya about "friend\'s bookstore".'] = 'Parla con Huleeya di "friend\'s bookstore".'
  T['Talk to Huleeya about "travel together" (choose: "Yes, please follow me to Jobasha\'s Rare Books.").'] =
    'Parla con Huleeya di "travel together" (scegli: "Yes, please follow me to Jobasha\'s Rare Books.").'
  T['Talk to Huleeya about "troublesome fools".'] = 'Parla con Huleeya di "troublesome fools".'
  T['Talk to Idrenie Nerothan about "my story".'] = 'Parla con Idrenie Nerothan di "my story".'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Offer a drink of brandy and a sympathetic ear. > Continue > Continue").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Offer a drink of brandy and a sympathetic ear. > Continue > Continue").'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Offer a drink of whiskey and a sympathetic ear. > Continue > Continue").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Offer a drink of whiskey and a sympathetic ear. > Continue > Continue").'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Offer a quote from \'Saryoni\'s Sermons\' and a sympathetic ear. > Continue > Continue > Continue").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Offer a quote from \'Saryoni\'s Sermons\' and a sympathetic ear. > Continue > Continue > Continue").'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Offer a sympathetic ear and friendly advice. > Continue > Continue").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Offer a sympathetic ear and friendly advice. > Continue > Continue").'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Take no immediate action.").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Take no immediate action.").'
  T['Talk to Ienas Sarandas about "overdue payment" (choose: "Threaten to take the merchant\'s goods by violence.").'] =
    'Parla con Ienas Sarandas di "overdue payment" (scegli: "Threaten to take the merchant\'s goods by violence.").'
  T['Talk to Ignatius Flaccus about "friendly wager" (choose: "Yes, I would. > I\'ll take the sphere bot. > 1000 septims.").'] =
    'Parla con Ignatius Flaccus di "friendly wager" (scegli: "Yes, I would. > I\'ll take the sphere bot. > 1000 septims.").'
  T['Talk to Ignatius Flaccus about "friendly wager" (choose: "Yes, I would. > I\'ll take the sphere bot. > 250 septims.").'] =
    'Parla con Ignatius Flaccus di "friendly wager" (scegli: "Yes, I would. > I\'ll take the sphere bot. > 250 septims.").'
  T['Talk to Ignatius Flaccus about "friendly wager" (choose: "Yes, I would. > I\'ll take the steam centurion. > 1000 septims.").'] =
    'Parla con Ignatius Flaccus di "friendly wager" (scegli: "Yes, I would. > I\'ll take the steam centurion. > 1000 septims.").'
  T['Talk to Ignatius Flaccus about "friendly wager" (choose: "Yes, I would. > I\'ll take the steam centurion. > 250 septims.").'] =
    'Parla con Ignatius Flaccus di "friendly wager" (scegli: "Yes, I would. > I\'ll take the steam centurion. > 250 septims.").'
  T['Talk to Ignatius Flaccus about "repair my bots" (choose: "No, sorry. I don\'t have time.").'] =
    'Parla con Ignatius Flaccus di "repair my bots" (scegli: "No, sorry. I don\'t have time.").'
  T['Talk to Ignatius Flaccus about "repair my bots" (choose: "Yes, I will help you.").'] =
    'Parla con Ignatius Flaccus di "repair my bots" (scegli: "Yes, I will help you.").'
  T['Talk to Ignatius Flaccus.'] = 'Parla con Ignatius Flaccus.'
  T['Talk to Ilasour Tansumiran about "recruit some miners" (choose: "I need miners in the Shurdan-Raplay mine.").'] =
    'Parla con Ilasour Tansumiran di "recruit some miners" (scegli: "I need miners in the Shurdan-Raplay mine.").'
  T['Talk to Ilmeni Dren about "people cannot read".'] = 'Parla con Ilmeni Dren di "people cannot read".'
  T['Talk to Ilmeni Dren about "slavery" (choose: "They light the way to freedom.").'] =
    'Parla con Ilmeni Dren di "slavery" (scegli: "They light the way to freedom.").'
  T['Talk to Ilmeni Dren about "slavery".'] = 'Parla con Ilmeni Dren di "slavery".'
  T['Talk to Ilmeni Dren in Vivec (St. Delyn) about "people cannot read".'] =
    'Parla con Ilmeni Dren a Vivec (St. Delyn) di "people cannot read".'
  T['Talk to Ilnori Faustus about "become an adventurer".'] =
    'Parla con Ilnori Faustus di "become an adventurer".'
  T['Talk to Im-Kilaya about "Rabinna".'] = 'Parla con Im-Kilaya di "Rabinna".'
  T['Talk to Im-Kilaya about "Reeh-Jah".'] = 'Parla con Im-Kilaya di "Reeh-Jah".'
  T['Talk to Im-Kilaya about "alms for the poor".'] = 'Parla con Im-Kilaya di "alms for the poor".'
  T['Talk to Imsin the Dreamer about "Drinar Varyon".'] = 'Parla con Imsin the Dreamer di "Drinar Varyon".'
  T['Talk to Imsin the Dreamer about "Joncis Dalomax".'] = 'Parla con Imsin the Dreamer di "Joncis Dalomax".'
  T['Talk to Imsin the Dreamer about "Vorar Helas".'] = 'Parla con Imsin the Dreamer di "Vorar Helas".'
  T['Talk to Imsin the Dreamer about "maiden\'s token".'] =
    'Parla con Imsin the Dreamer di "maiden\'s token".'
  T['Talk to Ingmar about "Mirisa never returned".'] = 'Parla con Ingmar di "Mirisa never returned".'
  T['Talk to Ingmar about "Valbrandr draugr".'] = 'Parla con Ingmar di "Valbrandr draugr".'
  T['Talk to Ingmar.'] = 'Parla con Ingmar.'
  T['Talk to Ingokning about "alms for the poor".'] = 'Parla con Ingokning di "alms for the poor".'
  T['Talk to Iniel about "family crest".'] = 'Parla con Iniel di "family crest".'
  T['Talk to Inwold (choose: "Let him keep the skirt and hat.").'] =
    'Parla con Inwold (scegli: "Let him keep the skirt and hat.").'
  T['Talk to Inwold (choose: "Take hat, but refuse skirt.").'] =
    'Parla con Inwold (scegli: "Take hat, but refuse skirt.").'
  T['Talk to Inwold (choose: "Take skirt and hat.").'] = 'Parla con Inwold (scegli: "Take skirt and hat.").'
  T['Talk to Inwold (choose: "Take skirt, but refuse hat.").'] =
    'Parla con Inwold (scegli: "Take skirt, but refuse hat.").'
  T['Talk to Inwold.'] = 'Parla con Inwold.'
  T['Talk to Irarak about "material gains" (choose: "I\'ll let you live, for a price.").'] =
    'Parla con Irarak di "material gains" (scegli: "I\'ll let you live, for a price.").'
  T['Talk to Irarak about "material gains" (choose: "You are a buffoon. You must die.").'] =
    'Parla con Irarak di "material gains" (scegli: "You are a buffoon. You must die.").'
  T['Talk to Irarak about "material gains".'] = 'Parla con Irarak di "material gains".'
  T['Talk to Itermerel about "Itermerel\'s notes".'] = 'Parla con Itermerel di "Itermerel\'s notes".'
  T['Talk to Itermerel about "travel together" (choose: "Follow me.").'] =
    'Parla con Itermerel di "travel together" (scegli: "Follow me.").'
  T['Talk to Itermerel at the Eight Plates in Balmora about traveling together.'] =
    "Parla con Itermerel all'Eight Plates di Balmora per viaggiare insieme."
  T['Talk to Iulus Truptor (choose: "I have something else to ask about.").'] =
    'Parla con Iulus Truptor (scegli: "I have something else to ask about.").'
  T['Talk to Iulus Truptor (choose: "I\'m ready for an almoner project.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m ready for an almoner project.").'
  T['Talk to Iulus Truptor (choose: "I\'m sorry, but I can\'t get Canctunian Ponius to redeem his pledge.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m sorry, but I can\'t get Canctunian Ponius to redeem his pledge.").'
  T['Talk to Iulus Truptor (choose: "I\'m sorry, but I can\'t get Cunius Pelelius to make the donation.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m sorry, but I can\'t get Cunius Pelelius to make the donation.").'
  T['Talk to Iulus Truptor (choose: "I\'m sorry, but I can\'t seem to find the shirt and vest.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m sorry, but I can\'t seem to find the shirt and vest.").'
  T['Talk to Iulus Truptor (choose: "I\'m sorry, but I can\'t seem to get publicans to donate enough Cyrodilic brandy.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m sorry, but I can\'t seem to get publicans to donate enough Cyrodilic brandy.").'
  T['Talk to Iulus Truptor (choose: "I\'m sorry, but I can\'t seem to raise the gold.").'] =
    'Parla con Iulus Truptor (scegli: "I\'m sorry, but I can\'t seem to raise the gold.").'
  T['Talk to Iulus Truptor in the Ebonheart chapels for the next almoner mission.'] =
    'Parla con Iulus Truptor nelle cappelle di Ebonheart per la prossima missione da elemosiniere.'
  T['Talk to Ivulen Irano about "join the Royal Guards" (choose: "Ask about King Helseth.").'] =
    'Parla con Ivulen Irano di "join the Royal Guards" (scegli: "Ask about King Helseth.").'
  T['Talk to Ivulen Irano about "join the Royal Guards" (choose: "Mention your Hlaalu connections.").'] =
    'Parla con Ivulen Irano di "join the Royal Guards" (scegli: "Mention your Hlaalu connections.").'
  T['Talk to J\'Dhannar about "cure skooma addict".'] = 'Parla con J\'Dhannar di "cure skooma addict".'
  T['Talk to J\'Rasha about "woman with a dagger".'] = 'Parla con J\'Rasha di "woman with a dagger".'
  T['Talk to J\'Saddha about "travel together" (choose: "No, keep following me.").'] =
    'Parla con J\'Saddha di "travel together" (scegli: "No, keep following me.").'
  T['Talk to J\'Saddha about "travel together" (choose: "Yes, follow me.").'] =
    'Parla con J\'Saddha di "travel together" (scegli: "Yes, follow me.").'
  T['Talk to Janand Maulinie about "latest rumors".'] = 'Parla con Janand Maulinie di "latest rumors".'
  T['Talk to Jeanne about "terrible haunting".'] = 'Parla con Jeanne di "terrible haunting".'
  T['Talk to Jeleen about "Mirisa never returned".'] = 'Parla con Jeleen di "Mirisa never returned".'
  T['Talk to Jeleen about "silly song".'] = 'Parla con Jeleen di "silly song".'
  T['Talk to Jeleen.'] = 'Parla con Jeleen.'
  T['Talk to Jobasha about "Fire and Faith".'] = 'Parla con Jobasha di "Fire and Faith".'
  T['Talk to Jobasha about "Twin Lamps".'] = 'Parla con Jobasha di "Twin Lamps".'
  T['Talk to Jocien Ancois.'] = 'Parla con Jocien Ancois.'
  T['Talk to Jon Hawker about "Divine Intervention".'] = 'Parla con Jon Hawker di "Divine Intervention".'
  T['Talk to Joncis Dalomax.'] = 'Parla con Joncis Dalomax.'
  T['Talk to Kaushad about "Nerevarine" (choose: "Continue").'] =
    'Parla con Kaushad di "Nerevarine" (scegli: "Continue").'
  T['Talk to Kaushad about "Nerevarine" (choose: "Tell your story, show your proofs, and ask to be named Nerevarine. > Ask Kaushad to set you a task.").'] =
    'Parla con Kaushad di "Nerevarine" (scegli: "Tell your story, show your proofs, and ask to be named Nerevarine. > Ask Kaushad to set you a task.").'
  T['Talk to Kaushad about "Nerevarine".'] = 'Parla con Kaushad di "Nerevarine".'
  T['Talk to Kaushad about "Telvanni bride".'] = 'Parla con Kaushad di "Telvanni bride".'
  T['Talk to Kausi about "Nerevarine".'] = 'Parla con Kausi di "Nerevarine".'
  T['Talk to Kaye (choose: "I have something else to ask about.").'] =
    'Parla con Kaye (scegli: "I have something else to ask about.").'
  T['Talk to Kaye (choose: "I took care of everything just as Okur told me.").'] =
    'Parla con Kaye (scegli: "I took care of everything just as Okur told me.").'
  T['Talk to Kaye (choose: "I\'m ready for a shrine sergeant assignment.").'] =
    'Parla con Kaye (scegli: "I\'m ready for a shrine sergeant assignment.").'
  T['Talk to Kaye (choose: "I\'m sorry, but I can\'t seem to find that bowl.").'] =
    'Parla con Kaye (scegli: "I\'m sorry, but I can\'t seem to find that bowl.").'
  T['Talk to Kaye (choose: "I\'m sorry, but this mission is just too hard for me.").'] =
    'Parla con Kaye (scegli: "I\'m sorry, but this mission is just too hard for me.").'
  T['Talk to Kaye (choose: "I\'m sorry, but this mission is too dangerous for me.").'] =
    'Parla con Kaye (scegli: "I\'m sorry, but this mission is too dangerous for me.").'
  T['Talk to Kaye (choose: "I\'m sorry, but this mission is too difficullt for me.").'] =
    'Parla con Kaye (scegli: "I\'m sorry, but this mission is too difficullt for me.").'
  T['Talk to Kaye (choose: "The witch Thelsa Dral is dead.").'] =
    'Parla con Kaye (scegli: "The witch Thelsa Dral is dead.").'
  T['Talk to Kaye (choose: "Yes, I took care of the haunted house.").'] =
    'Parla con Kaye (scegli: "Yes, I took care of the haunted house.").'
  T['Talk to Kaye about "Silver Staff of Shaming".'] = 'Parla con Kaye di "Silver Staff of Shaming".'
  T['Talk to Kaye in the Ebonheart chapels for the next shrine sergeant job.'] =
    'Parla con Kaye nelle cappelle di Ebonheart per il prossimo incarico da sergente dei santuari.'
  T['Talk to King Hlaalu Helseth about "Karrod".'] = 'Parla con King Hlaalu Helseth di "Karrod".'
  T['Talk to King Hlaalu Helseth about "fight my champion".'] =
    'Parla con King Hlaalu Helseth di "fight my champion".'
  T['Talk to King Hlaalu Helseth about "learn more about the attacks".'] =
    'Parla con King Hlaalu Helseth di "learn more about the attacks".'
  T['Talk to King Hlaalu Helseth about "protect Barenziah".'] =
    'Parla con King Hlaalu Helseth di "protect Barenziah".'
  T['Talk to King Hlaalu Helseth about "this matter".'] = 'Parla con King Hlaalu Helseth di "this matter".'
  T['Talk to Kjolver about "dark business" (choose: "I\'ll do it.  Business is business, after all.").'] =
    'Parla con Kjolver di "dark business" (scegli: "I\'ll do it.  Business is business, after all.").'
  T['Talk to Kjolver about "dark business" (choose: "I\'m no assassin, Kjolver.  Get somebody else to do your dirty work.").'] =
    'Parla con Kjolver di "dark business" (scegli: "I\'m no assassin, Kjolver.  Get somebody else to do your dirty work.").'
  T['Talk to Kjolver about "dark business".'] = 'Parla con Kjolver di "dark business".'
  T['Talk to Kolfinna about "wergild" (choose: "I\'m sorry, Kolfinna, but no.  Your family matter does not concern me.").'] =
    'Parla con Kolfinna di "wergild" (scegli: "I\'m sorry, Kolfinna, but no.  Your family matter does not concern me.").'
  T['Talk to Kolfinna about "wergild" (choose: "You will have your retribution, Kolfinna. I will bring you the gem Pinetear.").'] =
    'Parla con Kolfinna di "wergild" (scegli: "You will have your retribution, Kolfinna. I will bring you the gem Pinetear.").'
  T['Talk to Kolfinna about "wergild".'] = 'Parla con Kolfinna di "wergild".'
  T['Talk to Korst Wind-Eye about "Aesliip".'] = 'Parla con Korst Wind-Eye di "Aesliip".'
  T['Talk to Korst Wind-Eye about "Castle Karstaag".'] = 'Parla con Korst Wind-Eye di "Castle Karstaag".'
  T['Talk to Korst Wind-Eye about "Engar Ice-Mane".'] = 'Parla con Korst Wind-Eye di "Engar Ice-Mane".'
  T['Talk to Korst Wind-Eye about "Hunter\'s plan".'] = 'Parla con Korst Wind-Eye di "Hunter\'s plan".'
  T['Talk to Korst Wind-Eye about "Ristaag".'] = 'Parla con Korst Wind-Eye di "Ristaag".'
  T['Talk to Korst Wind-Eye about "Ritual of the Gifts".'] =
    'Parla con Korst Wind-Eye di "Ritual of the Gifts".'
  T['Talk to Korst Wind-Eye about "Totem of Claw and Fang".'] =
    'Parla con Korst Wind-Eye di "Totem of Claw and Fang".'
  T['Talk to Korst Wind-Eye about "been infected".'] = 'Parla con Korst Wind-Eye di "been infected".'
  T['Talk to Korst Wind-Eye about "ominous signs".'] = 'Parla con Korst Wind-Eye di "ominous signs".'
  T['Talk to Korst Wind-Eye about "please the All-Maker".'] =
    'Parla con Korst Wind-Eye di "please the All-Maker".'
  T['Talk to Korst Wind-Eye about "prove your strength".'] =
    'Parla con Korst Wind-Eye di "prove your strength".'
  T['Talk to Korst Wind-Eye about "restore the power of the Skaal".'] =
    'Parla con Korst Wind-Eye di "restore the power of the Skaal".'
  T['Talk to Korst Wind-Eye about "the power of the Skaal".'] =
    'Parla con Korst Wind-Eye di "the power of the Skaal".'
  T['Talk to Korst Wind-Eye about "three signs".'] = 'Parla con Korst Wind-Eye di "three signs".'
  T['Talk to Korst Wind-Eye.'] = 'Parla con Korst Wind-Eye.'
  T['Talk to Krish about "death of the horkers".'] = 'Parla con Krish di "death of the horkers".'
  T['Talk to Krish about "get upstairs".'] = 'Parla con Krish di "get upstairs".'
  T['Talk to Krish about "my own problems".'] = 'Parla con Krish di "my own problems".'
  T['Talk to Krish about "take over".'] = 'Parla con Krish di "take over".'
  T['Talk to Krish.'] = 'Parla con Krish.'
  T['Talk to Kurapli about "Zallay Subaddamael".'] = 'Parla con Kurapli di "Zallay Subaddamael".'
  T['Talk to Kurapli about "personal vengeance".'] = 'Parla con Kurapli di "personal vengeance".'
  T['Talk to Lalatia Varian about "Oracle\'s Quests" (choose: "I am resolved to swear, and defy the risks. > I swear to dedicate myself to the Oracle\'s Quests.").'] =
    'Parla con Lalatia Varian di "Oracle\'s Quests" (scegli: "I am resolved to swear, and defy the risks. > I swear to dedicate myself to the Oracle\'s Quests.").'
  T['Talk to Lalatia Varian about "Oracle\'s Quests" (choose: "I swear to dedicate myself to the Oracle\'s Quests.").'] =
    'Parla con Lalatia Varian di "Oracle\'s Quests" (scegli: "I swear to dedicate myself to the Oracle\'s Quests.").'
  T['Talk to Lalatia Varian about "Oracle\'s Quests" (choose: "I\'ll be careful. Let me try. > I swear to dedicate myself to the Oracle\'s Quests.").'] =
    'Parla con Lalatia Varian di "Oracle\'s Quests" (scegli: "I\'ll be careful. Let me try. > I swear to dedicate myself to the Oracle\'s Quests.").'
  T['Talk to Lalatia Varian about "Ring in Darkness" (choose: "Continue").'] =
    'Parla con Lalatia Varian di "Ring in Darkness" (scegli: "Continue").'
  T['Talk to Lalatia Varian about "Ring in Darkness" (choose: "Mention your rescue of Jon Hawker and your reward.").'] =
    'Parla con Lalatia Varian di "Ring in Darkness" (scegli: "Mention your rescue of Jon Hawker and your reward.").'
  T['Talk to Lalatia Varian about "Ring in Darkness" (choose: "Say nothing about Jon Hawker.").'] =
    'Parla con Lalatia Varian di "Ring in Darkness" (scegli: "Say nothing about Jon Hawker.").'
  T['Talk to Lalatia Varian about "Ring in Darkness".'] = 'Parla con Lalatia Varian di "Ring in Darkness".'
  T['Talk to Lalatia Varian.'] = 'Parla con Lalatia Varian.'
  T['Talk to Larienna Macrina about "explore together" (choose: "I cannot help you.").'] =
    'Parla con Larienna Macrina di "explore together" (scegli: "I cannot help you.").'
  T['Talk to Larienna Macrina about "explore together" (choose: "I\'m ready.").'] =
    'Parla con Larienna Macrina di "explore together" (scegli: "I\'m ready.").'
  T['Talk to Larienna Macrina about "explore together" (choose: "Let\'s go.").'] =
    'Parla con Larienna Macrina di "explore together" (scegli: "Let\'s go.").'
  T['Talk to Larrius Varro about "bloodbath".'] = 'Parla con Larrius Varro di "bloodbath".'
  T['Talk to Larrius Varro about "careless travelers".'] = 'Parla con Larrius Varro di "careless travelers".'
  T['Talk to Larrius Varro about "little story" (choose: "Continue > Continue > Continue > Continue").'] =
    'Parla con Larrius Varro di "little story" (scegli: "Continue > Continue > Continue > Continue").'
  T['Talk to Larrius Varro about "nice present".'] = 'Parla con Larrius Varro di "nice present".'
  T['Talk to Larrius Varro about "work".'] = 'Parla con Larrius Varro di "work".'
  T['Talk to Lassnr about "old man\'s anguish" (choose: "(Lie) I found Tymvaul\'s body at the bottom of the well.  I gave him a proper burial in the ice caves. I am so sorry, Lassnr.").'] =
    'Parla con Lassnr di "old man\'s anguish" (scegli: "(Lie) I found Tymvaul\'s body at the bottom of the well.  I gave him a proper burial in the ice caves. I am so sorry, Lassnr.").'
  T['Talk to Lassnr about "old man\'s anguish" (choose: "I can\'t help you, Lassnr.").'] =
    'Parla con Lassnr di "old man\'s anguish" (scegli: "I can\'t help you, Lassnr.").'
  T['Talk to Lassnr about "old man\'s anguish" (choose: "I\'ll help you, Lassnr.  It\'s possible Tymvaul still lives.").'] =
    'Parla con Lassnr di "old man\'s anguish" (scegli: "I\'ll help you, Lassnr.  It\'s possible Tymvaul still lives.").'
  T['Talk to Lassnr about "old man\'s anguish" (choose: "Tymvaul lives! He has given up his study of the dark arts, and is leaving Solstheim to study legitimate magicka. He said he will return some day and make you proud.").'] =
    'Parla con Lassnr di "old man\'s anguish" (scegli: "Tymvaul lives! He has given up his study of the dark arts, and is leaving Solstheim to study legitimate magicka. He said he will return some day and make you proud.").'
  T['Talk to Lassnr about "old man\'s anguish".'] = 'Parla con Lassnr di "old man\'s anguish".'
  T['Talk to Lirielle Stoine about "alms for the poor".'] =
    'Parla con Lirielle Stoine di "alms for the poor".'
  T['Talk to Lirielle Stoine about "debt money".'] = 'Parla con Lirielle Stoine di "debt money".'
  T['Talk to Llaalam Dredil about "Boots of the Apostle".'] =
    'Parla con Llaalam Dredil di "Boots of the Apostle".'
  T['Talk to Llaalam Dredil about "Ring of the Wind".'] = 'Parla con Llaalam Dredil di "Ring of the Wind".'
  T['Talk to Llaalam Dredil about "running an errand" (choose: "I can\'t help you.").'] =
    'Parla con Llaalam Dredil di "running an errand" (scegli: "I can\'t help you.").'
  T['Talk to Llaalam Dredil about "running an errand" (choose: "I\'ll deliver it for you.").'] =
    'Parla con Llaalam Dredil di "running an errand" (scegli: "I\'ll deliver it for you.").'
  T['Talk to Llaalam Dredil about "running an errand".'] = 'Parla con Llaalam Dredil di "running an errand".'
  T['Talk to Llandras Belaal about "Sixth House".'] = 'Parla con Llandras Belaal di "Sixth House".'
  T['Talk to Llandras Belaal.'] = 'Parla con Llandras Belaal.'
  T['Talk to Llarar Bereloth about "join us".'] = 'Parla con Llarar Bereloth di "join us".'
  T['Talk to Llerar Mandas about "Delyna Mandas".'] = 'Parla con Llerar Mandas di "Delyna Mandas".'
  T['Talk to Llether Vari about "work".'] = 'Parla con Llether Vari di "work".'
  T['Talk to Lloros Sarano about "Andasreth".'] = 'Parla con Lloros Sarano di "Andasreth".'
  T['Talk to Lloros Sarano about "Beden Giladren".'] = 'Parla con Lloros Sarano di "Beden Giladren".'
  T['Talk to Lloros Sarano about "Bralen Carvaren".'] = 'Parla con Lloros Sarano di "Bralen Carvaren".'
  T['Talk to Lloros Sarano about "Fedris Tharen".'] = 'Parla con Lloros Sarano di "Fedris Tharen".'
  T['Talk to Lloros Sarano about "ash statue".'] = 'Parla con Lloros Sarano di "ash statue".'
  T['Talk to Llovyn Andus about "rent and taxes".'] = 'Parla con Llovyn Andus di "rent and taxes".'
  T['Talk to Llunela Hleran about "Dwemer Animunculi" (choose: "Yes, here it is.").'] =
    'Parla con Llunela Hleran di "Dwemer Animunculi" (scegli: "Yes, here it is.").'
  T['Talk to Llunela Hleran about "Dwemer Animunculi".'] = 'Parla con Llunela Hleran di "Dwemer Animunculi".'
  T['Talk to Llunela Hleran about "strong souls".'] = 'Parla con Llunela Hleran di "strong souls".'
  T['Talk to Llunela Hleran about "stronghold".'] = 'Parla con Llunela Hleran di "stronghold".'
  T['Talk to Lorbumol gro-Aglakh about "Adraria Vandacia".'] =
    'Parla con Lorbumol gro-Aglakh di "Adraria Vandacia".'
  T['Talk to Lorbumol gro-Aglakh about "Dro\'Sakhar".'] = 'Parla con Lorbumol gro-Aglakh di "Dro\'Sakhar".'
  T['Talk to Lorbumol gro-Aglakh about "Juicedaw Feather Ring".'] =
    'Parla con Lorbumol gro-Aglakh di "Juicedaw Feather Ring".'
  T['Talk to Lorbumol gro-Aglakh about "Orders".'] = 'Parla con Lorbumol gro-Aglakh di "Orders".'
  T['Talk to Lorbumol gro-Aglakh about "Rufinus Alleius".'] =
    'Parla con Lorbumol gro-Aglakh di "Rufinus Alleius".'
  T['Talk to Lorbumol gro-Aglakh about "Tongue-Toad".'] = 'Parla con Lorbumol gro-Aglakh di "Tongue-Toad".'
  T['Talk to Lorbumol gro-Aglakh about "debt money".'] = 'Parla con Lorbumol gro-Aglakh di "debt money".'
  T['Talk to Louis Beauchamp about "crew has failed me" (choose: "No, Louis, I can\'t help you.  I have other matters to attend to.").'] =
    'Parla con Louis Beauchamp di "crew has failed me" (scegli: "No, Louis, I can\'t help you.  I have other matters to attend to.").'
  T['Talk to Louis Beauchamp about "crew has failed me" (choose: "You have a deal, Louis.  I\'ll head to Solstheim.  I\'ll bring back some evidence that shows what happened to your airship, and recover the Amulet of Infectious Charm.").'] =
    'Parla con Louis Beauchamp di "crew has failed me" (scegli: "You have a deal, Louis.  I\'ll head to Solstheim.  I\'ll bring back some evidence that shows what happened to your airship, and recover the Amulet of Infectious Charm.").'
  T['Talk to Louis Beauchamp about "crew has failed me".'] =
    'Parla con Louis Beauchamp di "crew has failed me".'
  T['Talk to Louis Beauchamp about "my airship".'] = 'Parla con Louis Beauchamp di "my airship".'
  T['Talk to Louis Beauchamp.'] = 'Parla con Louis Beauchamp.'
  T['Talk to Lucan Ostorius about "brother in need" (choose: "I can help you, brother.").'] =
    'Parla con Lucan Ostorius di "brother in need" (scegli: "I can help you, brother.").'
  T['Talk to Lucan Ostorius about "brother in need" (choose: "I\'m sorry, brother, I cannot help you with this.").'] =
    'Parla con Lucan Ostorius di "brother in need" (scegli: "I\'m sorry, brother, I cannot help you with this.").'
  T['Talk to Lucan Ostorius about "brother in need".'] = 'Parla con Lucan Ostorius di "brother in need".'
  T['Talk to Lucan Ostorius about "do me a favor" (choose: "I swear by Zenithar that I will deliver your goods.").'] =
    'Parla con Lucan Ostorius di "do me a favor" (scegli: "I swear by Zenithar that I will deliver your goods.").'
  T['Talk to Lucan Ostorius about "do me a favor" (choose: "I will not swear an oath.").'] =
    'Parla con Lucan Ostorius di "do me a favor" (scegli: "I will not swear an oath.").'
  T['Talk to Lucan Ostorius about "do me a favor".'] = 'Parla con Lucan Ostorius di "do me a favor".'
  T['Talk to Lucretinaus Olcinius about "Cassius Olcinius".'] =
    'Parla con Lucretinaus Olcinius di "Cassius Olcinius".'
  T['Talk to Lucretinaus Olcinius about "debt to pay".'] = 'Parla con Lucretinaus Olcinius di "debt to pay".'
  T['Talk to Madura Seran about "travel together" (choose: "Follow me.").'] =
    'Parla con Madura Seran di "travel together" (scegli: "Follow me.").'
  T['Talk to Malexa about "escape from cultists".'] = 'Parla con Malexa di "escape from cultists".'
  T['Talk to Malexa about "unholy ritual" (choose: "Follow me. I\'ll get you out of here.").'] =
    'Parla con Malexa di "unholy ritual" (scegli: "Follow me. I\'ll get you out of here.").'
  T['Talk to Malexa about "unholy ritual" (choose: "Sorry. I have no wish to get involved with this business.").'] =
    'Parla con Malexa di "unholy ritual" (scegli: "Sorry. I have no wish to get involved with this business.").'
  T['Talk to Malexa about "unholy ritual".'] = 'Parla con Malexa di "unholy ritual".'
  T['Talk to Malexa.'] = 'Parla con Malexa.'
  T['Talk to Mallam Ryon about "Nchuleft".'] = 'Parla con Mallam Ryon di "Nchuleft".'
  T['Talk to Mallam Ryon about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Mallam Ryon di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Mallam Ryon about "chores".'] = 'Parla con Mallam Ryon di "chores".'
  T['Talk to Mallam Ryon about "three questions".'] = 'Parla con Mallam Ryon di "three questions".'
  T['Talk to Malpenix Blonia about "alms for the poor".'] =
    'Parla con Malpenix Blonia di "alms for the poor".'
  T['Talk to Manat Shimmabadas about "Beden Giladren" (choose: "Who? > He is not famous.").'] =
    'Parla con Manat Shimmabadas di "Beden Giladren" (scegli: "Who? > He is not famous.").'
  T['Talk to Manat Varnan-Adda about "rent and taxes".'] = 'Parla con Manat Varnan-Adda di "rent and taxes".'
  T['Talk to Manirai about "Nerevarine prophecies" (choose: "Continue").'] =
    'Parla con Manirai di "Nerevarine prophecies" (scegli: "Continue").'
  T['Talk to Manirai about "Nerevarine prophecies".'] = 'Parla con Manirai di "Nerevarine prophecies".'
  T['Talk to Mansilamat Vabdas about "Lugrub gro-Ogdum".'] =
    'Parla con Mansilamat Vabdas di "Lugrub gro-Ogdum".'
  T['Talk to Manwe about "Guild Dues" (choose: "Yes.").'] =
    'Parla con Manwe di "Guild Dues" (scegli: "Yes.").'
  T['Talk to Manwe about "Guild Dues".'] = 'Parla con Manwe di "Guild Dues".'
  T['Talk to Marara about "rid me of this unlife".'] = 'Parla con Marara di "rid me of this unlife".'
  T['Talk to Marara about "worthy enough" (choose: "I will end your existence.").'] =
    'Parla con Marara di "worthy enough" (scegli: "I will end your existence.").'
  T['Talk to Marara about "worthy enough" (choose: "I will play no part in your death.").'] =
    'Parla con Marara di "worthy enough" (scegli: "I will play no part in your death.").'
  T['Talk to Marcel Maurard about "line of work".'] = 'Parla con Marcel Maurard di "line of work".'
  T['Talk to Marcel Maurard about "theater troupe".'] = 'Parla con Marcel Maurard di "theater troupe".'
  T['Talk to Marena Gilnith about "Fons Beren".'] = 'Parla con Marena Gilnith di "Fons Beren".'
  T['Talk to Marena Gilnith about "Goval Ralen".'] = 'Parla con Marena Gilnith di "Goval Ralen".'
  T['Talk to Marena Gilnith about "Meet someone new".'] = 'Parla con Marena Gilnith di "Meet someone new".'
  T['Talk to Marena Gilnith about "Sunel Hlas".'] = 'Parla con Marena Gilnith di "Sunel Hlas".'
  T['Talk to Marena Gilnith in the Great Bazaar and offer to find her someone.'] =
    'Parla con Marena Gilnith al Grande Bazar e offriti di trovarle qualcuno.'
  T['Talk to Marsus Tullius about "guar hide shipment".'] =
    'Parla con Marsus Tullius di "guar hide shipment".'
  T['Talk to Marsus Tullius about "thieving Ashlanders" (choose: "I\'ll help you recover your hides.").'] =
    'Parla con Marsus Tullius di "thieving Ashlanders" (scegli: "I\'ll help you recover your hides.").'
  T['Talk to Marsus Tullius about "thieving Ashlanders".'] =
    'Parla con Marsus Tullius di "thieving Ashlanders".'
  T['Talk to Marsus Tullius.'] = 'Parla con Marsus Tullius.'
  T['Talk to Master Aryon in Tel Vos (levitate to his chambers).'] =
    'Parla con il Maestro Aryon a Tel Vos (levita fino alle sue stanze).'
  T['Talk to Mastrius about "Spell Breaker".'] = 'Parla con Mastrius di "Spell Breaker".'
  T['Talk to Mastrius about "my imprisonment".'] = 'Parla con Mastrius di "my imprisonment".'
  T['Talk to Mastrius about "one thing further" (choose: "No. I will not allow this.").'] =
    'Parla con Mastrius di "one thing further" (scegli: "No. I will not allow this.").'
  T['Talk to Mastrius about "one thing further" (choose: "Yes. Drain my power so you may complete your escape.").'] =
    'Parla con Mastrius di "one thing further" (scegli: "Yes. Drain my power so you may complete your escape.").'
  T['Talk to Mastrius about "one thing further".'] = 'Parla con Mastrius di "one thing further".'
  T['Talk to Mastrius about "way to escape" (choose: "I will help to free you.").'] =
    'Parla con Mastrius di "way to escape" (scegli: "I will help to free you.").'
  T['Talk to Mastrius about "way to escape" (choose: "No. I will not attempt to meddle in the affairs of a Daedra Prince.").'] =
    'Parla con Mastrius di "way to escape" (scegli: "No. I will not attempt to meddle in the affairs of a Daedra Prince.").'
  T['Talk to Mastrius about "way to escape".'] = 'Parla con Mastrius di "way to escape".'
  T['Talk to Mastrius.'] = 'Parla con Mastrius.'
  T['Talk to Mathis Dalobar about "travel together" (choose: "Follow me").'] =
    'Parla con Mathis Dalobar di "travel together" (scegli: "Follow me").'
  T['Talk to Maurrie Aurmine about "Maurrie\'s jewels" (choose: "I have no times for your foolish games, girl.").'] =
    'Parla con Maurrie Aurmine di "Maurrie\'s jewels" (scegli: "I have no times for your foolish games, girl.").'
  T['Talk to Maurrie Aurmine about "Maurrie\'s jewels" (choose: "I will try and find this man, if only for love\'s sake.").'] =
    'Parla con Maurrie Aurmine di "Maurrie\'s jewels" (scegli: "I will try and find this man, if only for love\'s sake.").'
  T['Talk to Maurrie Aurmine about "Maurrie\'s jewels".'] =
    'Parla con Maurrie Aurmine di "Maurrie\'s jewels".'
  T['Talk to Maurrie Aurmine about "bandit nearby".'] = 'Parla con Maurrie Aurmine di "bandit nearby".'
  T['Talk to Maurrie Aurmine about "jewels" (choose: "I have no times for your foolish games, girl.").'] =
    'Parla con Maurrie Aurmine di "jewels" (scegli: "I have no times for your foolish games, girl.").'
  T['Talk to Maurrie Aurmine about "jewels" (choose: "I will try and find this man, if only for love\'s sake.").'] =
    'Parla con Maurrie Aurmine di "jewels" (scegli: "I will try and find this man, if only for love\'s sake.").'
  T['Talk to Maurrie Aurmine about "jewels".'] = 'Parla con Maurrie Aurmine di "jewels".'
  T['Talk to Maurrie Aurmine.'] = 'Parla con Maurrie Aurmine.'
  T['Talk to Mehra Helas about "latest rumors".'] = 'Parla con Mehra Helas di "latest rumors".'
  T['Talk to Mehra Milo about "Nerevarine cult".'] = 'Parla con Mehra Milo di "Nerevarine cult".'
  T['Talk to Mehra Milo about "Progress of Truth".'] = 'Parla con Mehra Milo di "Progress of Truth".'
  T['Talk to Mehra Milo about "watched by Ordinators".'] = 'Parla con Mehra Milo di "watched by Ordinators".'
  T['Talk to Mehra Milo.'] = 'Parla con Mehra Milo.'
  T['Talk to Meralyn Othan about "End of Times".'] = 'Parla con Meralyn Othan di "End of Times".'
  T['Talk to Meralyn Othan about "Sevil".'] = 'Parla con Meralyn Othan di "Sevil".'
  T['Talk to Meril Hlaano about "slander".'] = 'Parla con Meril Hlaano di "slander".'
  T['Talk to Merthierry Laelippe about "alms for the poor".'] =
    'Parla con Merthierry Laelippe di "alms for the poor".'
  T['Talk to Meryn Othralas about "assassin would attack" (choose: "Go on. > Continue").'] =
    'Parla con Meryn Othralas di "assassin would attack" (scegli: "Go on. > Continue").'
  T['Talk to Meryn Othralas about "looks like Tarvus" (choose: "No thanks, I don\'t have time.").'] =
    'Parla con Meryn Othralas di "looks like Tarvus" (scegli: "No thanks, I don\'t have time.").'
  T['Talk to Meryn Othralas about "looks like Tarvus" (choose: "Yes, I\'d love to help.").'] =
    'Parla con Meryn Othralas di "looks like Tarvus" (scegli: "Yes, I\'d love to help.").'
  T['Talk to Meryn Othralas.'] = 'Parla con Meryn Othralas.'
  T['Talk to Mevure Hlen about "bureaucracy" (choose: "I won\'t get involved in this.").'] =
    'Parla con Mevure Hlen di "bureaucracy" (scegli: "I won\'t get involved in this.").'
  T['Talk to Mevure Hlen about "bureaucracy" (choose: "Perhaps I can help you.").'] =
    'Parla con Mevure Hlen di "bureaucracy" (scegli: "Perhaps I can help you.").'
  T['Talk to Mevure Hlen about "bureaucracy".'] = 'Parla con Mevure Hlen di "bureaucracy".'
  T['Talk to Mevure Hlen about "prices are a bit high".'] =
    'Parla con Mevure Hlen di "prices are a bit high".'
  T['Talk to Milyn Faram about "Odirniran" (choose: "Listen to what he has to say. > Keep listening").'] =
    'Parla con Milyn Faram di "Odirniran" (scegli: "Listen to what he has to say. > Keep listening").'
  T['Talk to Milyn Faram about "Odirniran".'] = 'Parla con Milyn Faram di "Odirniran".'
  T['Talk to Minabibi Assardarainat about "arrange a meeting".'] =
    'Parla con Minabibi Assardarainat di "arrange a meeting".'
  T['Talk to Miner Arobar about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator. > That\'s correct.").'] =
    'Parla con Miner Arobar di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator. > That\'s correct.").'
  T['Talk to Miner Arobar about "Redoran Hortator".'] = 'Parla con Miner Arobar di "Redoran Hortator".'
  T['Talk to Miner Arobar.'] = 'Parla con Miner Arobar.'
  T['Talk to Mirisa about "held prisoner".'] = 'Parla con Mirisa di "held prisoner".'
  T['Talk to Mirisa about "travel together" (choose: "Follow me.").'] =
    'Parla con Mirisa di "travel together" (scegli: "Follow me.").'
  T['Talk to Mistress Brara Morvayn about "Morvayn Manor".'] =
    'Parla con Mistress Brara Morvayn di "Morvayn Manor".'
  T['Talk to Mistress Brara Morvayn about "Redoran Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Mistress Brara Morvayn di "Redoran Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Mistress Brara Morvayn about "Redoran Hortator".'] =
    'Parla con Mistress Brara Morvayn di "Redoran Hortator".'
  T['Talk to Miun-Gei about "Dark Brotherhood".'] = 'Parla con Miun-Gei di "Dark Brotherhood".'
  T['Talk to Miun-Gei about "annoying fool" (choose: "I can do nothing for you.").'] =
    'Parla con Miun-Gei di "annoying fool" (scegli: "I can do nothing for you.").'
  T['Talk to Miun-Gei about "annoying fool" (choose: "I will try and make him leave.").'] =
    'Parla con Miun-Gei di "annoying fool" (scegli: "I will try and make him leave.").'
  T['Talk to Miun-Gei about "annoying fool".'] = 'Parla con Miun-Gei di "annoying fool".'
  T['Talk to Mollimo of Cloudrest.'] = 'Parla con Mollimo of Cloudrest.'
  T['Talk to Moroni Uvelas about "gone missing" (choose: "I cannot help you.").'] =
    'Parla con Moroni Uvelas di "gone missing" (scegli: "I cannot help you.").'
  T['Talk to Moroni Uvelas about "gone missing" (choose: "I will find your husband.").'] =
    'Parla con Moroni Uvelas di "gone missing" (scegli: "I will find your husband.").'
  T['Talk to Moroni Uvelas about "gone missing".'] = 'Parla con Moroni Uvelas di "gone missing".'
  T['Talk to Moroni Uvelas about "latest rumors".'] = 'Parla con Moroni Uvelas di "latest rumors".'
  T['Talk to Mossanon about "embezzled funds" (choose: "Demand the gold, and make no promises.").'] =
    'Parla con Mossanon di "embezzled funds" (scegli: "Demand the gold, and make no promises.").'
  T['Talk to Mossanon about "embezzled funds" (choose: "Promise secrecy, and take the gold.").'] =
    'Parla con Mossanon di "embezzled funds" (scegli: "Promise secrecy, and take the gold.").'
  T['Talk to Mossanon about "embezzled funds" (choose: "Take no action, and consider the offer.").'] =
    'Parla con Mossanon di "embezzled funds" (scegli: "Take no action, and consider the offer.").'
  T['Talk to Movis Darys about "join the Morag Tong" (choose: "We know who you are. If you do not join, I will give you an honorable death.").'] =
    'Parla con Movis Darys di "join the Morag Tong" (scegli: "We know who you are. If you do not join, I will give you an honorable death.").'
  T['Talk to Murudius Flaeus about "debt money".'] = 'Parla con Murudius Flaeus di "debt money".'
  T['Talk to Nalvilie Saren.'] = 'Parla con Nalvilie Saren.'
  T['Talk to Nar gro-Shagramph about "Juicedaw Feather Ring".'] =
    'Parla con Nar gro-Shagramph di "Juicedaw Feather Ring".'
  T['Talk to Narisa Adus about "Black Dart Gang" (choose: "I\'m sorry. Can I help?").'] =
    'Parla con Narisa Adus di "Black Dart Gang" (scegli: "I\'m sorry. Can I help?").'
  T['Talk to Narisa Adus about "Black Dart Gang" (choose: "Variner is dead. There\'s nothing you can do.").'] =
    'Parla con Narisa Adus di "Black Dart Gang" (scegli: "Variner is dead. There\'s nothing you can do.").'
  T['Talk to Narisa Adus about "Black Dart Gang".'] = 'Parla con Narisa Adus di "Black Dart Gang".'
  T['Talk to Narisa Adus about "Variner\'s ghost".'] = 'Parla con Narisa Adus di "Variner\'s ghost".'
  T['Talk to Nartise Arobar about "travel together" (choose: "Follow me.").'] =
    'Parla con Nartise Arobar di "travel together" (scegli: "Follow me.").'
  T['Talk to Nedhelas.'] = 'Parla con Nedhelas.'
  T['Talk to Neldris Llervu about "Sixth House".'] = 'Parla con Neldris Llervu di "Sixth House".'
  T['Talk to Nelmil Hler about "Sixth House".'] = 'Parla con Nelmil Hler di "Sixth House".'
  T['Talk to Neloth about "Drake\'s Pride".'] = 'Parla con Neloth di "Drake\'s Pride".'
  T['Talk to Neloth about "Telvanni Hortator".'] = 'Parla con Neloth di "Telvanni Hortator".'
  T['Talk to Nels Llendo about "kiss" (choose: "I\'d sooner kiss a guar.").'] =
    'Parla con Nels Llendo di "kiss" (scegli: "I\'d sooner kiss a guar.").'
  T['Talk to Nels Llendo about "proposition" (choose: "Fine. Take my money, brigand.").'] =
    'Parla con Nels Llendo di "proposition" (scegli: "Fine. Take my money, brigand.").'
  T['Talk to Nels Llendo about "proposition" (choose: "Never!").'] =
    'Parla con Nels Llendo di "proposition" (scegli: "Never!").'
  T['Talk to Neminda about "Ald Velothi".'] = 'Parla con Neminda di "Ald Velothi".'
  T['Talk to Neminda about "Athyn Sarethi".'] = 'Parla con Neminda di "Athyn Sarethi".'
  T['Talk to Neminda about "Cure Disease potion".'] = 'Parla con Neminda di "Cure Disease potion".'
  T['Talk to Neminda about "Drulene Falen".'] = 'Parla con Neminda di "Drulene Falen".'
  T['Talk to Neminda about "Founder\'s Helm".'] = 'Parla con Neminda di "Founder\'s Helm".'
  T['Talk to Neminda about "Mathis Dalobar".'] = 'Parla con Neminda di "Mathis Dalobar".'
  T['Talk to Neminda about "Orphan of Arnesia".'] = 'Parla con Neminda di "Orphan of Arnesia".'
  T['Talk to Neminda about "Redoran councilors".'] = 'Parla con Neminda di "Redoran councilors".'
  T['Talk to Neminda about "hostile mudcrabs".'] = 'Parla con Neminda di "hostile mudcrabs".'
  T['Talk to Neminda about "trouble with bandits".'] = 'Parla con Neminda di "trouble with bandits".'
  T['Talk to Nerile Andaren about "Crimson Plague" (choose: "Continue").'] =
    'Parla con Nerile Andaren di "Crimson Plague" (scegli: "Continue").'
  T['Talk to Nerile Andaren about "Crimson Plague".'] = 'Parla con Nerile Andaren di "Crimson Plague".'
  T['Talk to Nerile Andaren about "Cure Disease potion".'] =
    'Parla con Nerile Andaren di "Cure Disease potion".'
  T['Talk to Nerile Andaren about "Gedna Relvel".'] = 'Parla con Nerile Andaren di "Gedna Relvel".'
  T['Talk to Nerile Andaren about "Geon Auline".'] = 'Parla con Nerile Andaren di "Geon Auline".'
  T['Talk to Nerile Andaren about "help Shunari".'] = 'Parla con Nerile Andaren di "help Shunari".'
  T['Talk to Nerile Andaren.'] = 'Parla con Nerile Andaren.'
  T['Talk to Nevena Ules about "Hlaalu Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Nevena Ules di "Hlaalu Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Nevena Ules about "Hlaalu Hortator".'] = 'Parla con Nevena Ules di "Hlaalu Hortator".'
  T['Talk to Nevena Ules about "Vassir Didanat Mine" (choose: "Tell the location of Vassir-Didanat.").'] =
    'Parla con Nevena Ules di "Vassir Didanat Mine" (scegli: "Tell the location of Vassir-Didanat.").'
  T['Talk to Nevrasa Dralor about "holy place" (choose: "I will try and lead you to this place.").'] =
    'Parla con Nevrasa Dralor di "holy place" (scegli: "I will try and lead you to this place.").'
  T['Talk to Nevrasa Dralor about "holy place" (choose: "I\'m sorry. I haven\'t the time.").'] =
    'Parla con Nevrasa Dralor di "holy place" (scegli: "I\'m sorry. I haven\'t the time.").'
  T['Talk to Nevrasa Dralor about "holy place".'] = 'Parla con Nevrasa Dralor di "holy place".'
  T['Talk to Nevrasa Dralor.'] = 'Parla con Nevrasa Dralor.'
  T['Talk to New-Shoes Bragor about "New-Shoes Bragor" (choose: "Sure, I\'ll take them").'] =
    'Parla con New-Shoes Bragor di "New-Shoes Bragor" (scegli: "Sure, I\'ll take them").'
  T['Talk to Nibani Maesa about "Ahemmusa Nerevarine".'] = 'Parla con Nibani Maesa di "Ahemmusa Nerevarine".'
  T['Talk to Nibani Maesa about "Erabenimsun Nerevarine".'] =
    'Parla con Nibani Maesa di "Erabenimsun Nerevarine".'
  T['Talk to Nibani Maesa about "Fourth trial".'] = 'Parla con Nibani Maesa di "Fourth trial".'
  T['Talk to Nibani Maesa about "My judgement" (choose: "Continue > Tell how I got corprus disease and was cured").'] =
    'Parla con Nibani Maesa di "My judgement" (scegli: "Continue > Tell how I got corprus disease and was cured").'
  T['Talk to Nibani Maesa about "Nerevarine".'] = 'Parla con Nibani Maesa di "Nerevarine".'
  T['Talk to Nibani Maesa about "Redoran Hortator".'] = 'Parla con Nibani Maesa di "Redoran Hortator".'
  T['Talk to Nibani Maesa about "Seven trials".'] = 'Parla con Nibani Maesa di "Seven trials".'
  T['Talk to Nibani Maesa about "Seventh trial".'] = 'Parla con Nibani Maesa di "Seventh trial".'
  T['Talk to Nibani Maesa about "Sixth trial".'] = 'Parla con Nibani Maesa di "Sixth trial".'
  T['Talk to Nibani Maesa about "Sleepers".'] = 'Parla con Nibani Maesa di "Sleepers".'
  T['Talk to Nibani Maesa about "Telvanni Hortator".'] = 'Parla con Nibani Maesa di "Telvanni Hortator".'
  T['Talk to Nibani Maesa about "Urshilaku Nerevarine".'] =
    'Parla con Nibani Maesa di "Urshilaku Nerevarine".'
  T['Talk to Nibani Maesa about "Zainab Nerevarine".'] = 'Parla con Nibani Maesa di "Zainab Nerevarine".'
  T['Talk to Nibani Maesa about "aspect and uncertain parents".'] =
    'Parla con Nibani Maesa di "aspect and uncertain parents".'
  T['Talk to Nibani Maesa about "lost prophecies".'] = 'Parla con Nibani Maesa di "lost prophecies".'
  T['Talk to Nibani Maesa about "mouth of the cave".'] = 'Parla con Nibani Maesa di "mouth of the cave".'
  T['Talk to Nibani Maesa about "pass the test".'] = 'Parla con Nibani Maesa di "pass the test".'
  T['Talk to Nibani Maesa about "the Seven Visions" (choose: "Continue > Continue > Continue > Continue > Continue").'] =
    'Parla con Nibani Maesa di "the Seven Visions" (scegli: "Continue > Continue > Continue > Continue > Continue").'
  T['Talk to Nibani Maesa about "the Stranger" (choose: "Continue > Continue").'] =
    'Parla con Nibani Maesa di "the Stranger" (scegli: "Continue > Continue").'
  T['Talk to Nibani Maesa about "the dream is the door".'] =
    'Parla con Nibani Maesa di "the dream is the door".'
  T['Talk to Nibani Maesa about "the moon-and-star".'] = 'Parla con Nibani Maesa di "the moon-and-star".'
  T['Talk to Nibani Maesa about "the star is the key".'] = 'Parla con Nibani Maesa di "the star is the key".'
  T['Talk to Nibani Maesa.'] = 'Parla con Nibani Maesa.'
  T['Talk to Nileno Dorvayn about "Bivale Teneran".'] = 'Parla con Nileno Dorvayn di "Bivale Teneran".'
  T['Talk to Nileno Dorvayn about "Hlaalu councilors".'] = 'Parla con Nileno Dorvayn di "Hlaalu councilors".'
  T['Talk to Nileno Dorvayn about "Inanius egg mine".'] = 'Parla con Nileno Dorvayn di "Inanius egg mine".'
  T['Talk to Nileno Dorvayn about "Orphan of Arnesia".'] = 'Parla con Nileno Dorvayn di "Orphan of Arnesia".'
  T['Talk to Nileno Dorvayn about "Ralen Hlaalo".'] = 'Parla con Nileno Dorvayn di "Ralen Hlaalo".'
  T['Talk to Nileno Dorvayn about "Sudanit mine".'] = 'Parla con Nileno Dorvayn di "Sudanit mine".'
  T['Talk to Nileno Dorvayn about "alchemical formulas" (choose: "Yes, here they are.").'] =
    'Parla con Nileno Dorvayn di "alchemical formulas" (scegli: "Yes, here they are.").'
  T['Talk to Nileno Dorvayn about "alchemical formulas".'] =
    'Parla con Nileno Dorvayn di "alchemical formulas".'
  T['Talk to Nileno Dorvayn about "ebony trade".'] = 'Parla con Nileno Dorvayn di "ebony trade".'
  T['Talk to Nileno Dorvayn about "guar hides".'] = 'Parla con Nileno Dorvayn di "guar hides".'
  T['Talk to Nileno Dorvayn about "say that again" (choose: "Yes.").'] =
    'Parla con Nileno Dorvayn di "say that again" (scegli: "Yes.").'
  T['Talk to Nileno Dorvayn in the Hlaalu Council Manor, Balmora, about "Ralen Hlaalo".'] =
    'Parla con Nileno Dorvayn nella Villa del Consiglio Hlaalu, Balmora, di "Ralen Hlaalo".'
  T['Talk to Novor Drethan about "Dissapla Mine" (choose: "Yes").'] =
    'Parla con Novor Drethan di "Dissapla Mine" (scegli: "Yes").'
  T['Talk to Novor Drethan about "Dissapla Mine".'] = 'Parla con Novor Drethan di "Dissapla Mine".'
  T['Talk to Odral Helvi about "Caldera mining contracts".'] =
    'Parla con Odral Helvi di "Caldera mining contracts".'
  T['Talk to Odral Helvi about "erroneous documents".'] = 'Parla con Odral Helvi di "erroneous documents".'
  T['Talk to Odral Helvi about "rent and taxes".'] = 'Parla con Odral Helvi di "rent and taxes".'
  T['Talk to Odral Helvi about "sealed orders".'] = 'Parla con Odral Helvi di "sealed orders".'
  T['Talk to Odral Helvi about "shipment of ebony".'] = 'Parla con Odral Helvi di "shipment of ebony".'
  T['Talk to Okan-Shei about "Mossanon".'] = 'Parla con Okan-Shei di "Mossanon".'
  T['Talk to Okur about "four smugglers".'] = 'Parla con Okur di "four smugglers".'
  T['Talk to Okur.'] = 'Parla con Okur.'
  T['Talk to Olumba gro-Boglar about "Cunius Pelelius".'] =
    'Parla con Olumba gro-Boglar di "Cunius Pelelius".'
  T['Talk to Olvyne Dobar about "scared".'] = 'Parla con Olvyne Dobar di "scared".'
  T['Talk to Olvyne Dobar.'] = 'Parla con Olvyne Dobar.'
  T['Talk to On-Wan about "Background".'] = 'Parla con On-Wan di "Background".'
  T['Talk to On-Wan about "alms for the poor".'] = 'Parla con On-Wan di "alms for the poor".'
  T['Talk to Ondres Nerano about "slander" (choose: "Challenge him to a duel.").'] =
    'Parla con Ondres Nerano di "slander" (scegli: "Challenge him to a duel.").'
  T['Talk to Ondres Nerano.'] = 'Parla con Ondres Nerano.'
  T['Talk to Only-He-Stands-There at the South Wall Cornerclub about stopping his training.'] =
    "Parla con Only-He-Stands-There al South Wall Cornerclub per fargli smettere l'addestramento."
  T['Talk to Ordinator about "Fire and Faith".'] = 'Parla con Ordinator di "Fire and Faith".'
  T['Talk to Oritius Maro about "Talos Cult" (choose: "Yes, please tell me more.").'] =
    'Parla con Oritius Maro di "Talos Cult" (scegli: "Yes, please tell me more.").'
  T['Talk to Oritius Maro in the Gnisis barracks about the Talos Cult to get the shrine key.'] =
    'Parla con Oritius Maro nella caserma di Gnisis di Talos Cult per avere la chiave del santuario.'
  T['Talk to Orvas Dren about "Hlaalu Hortator" (choose: "I have some papers I believe you should see.").'] =
    'Parla con Orvas Dren di "Hlaalu Hortator" (scegli: "I have some papers I believe you should see.").'
  T['Talk to Orvas Dren about "Hlaalu Hortator" (choose: "To defeat Dagoth Ur and protect Morrowind from the Empire.").'] =
    'Parla con Orvas Dren di "Hlaalu Hortator" (scegli: "To defeat Dagoth Ur and protect Morrowind from the Empire.").'
  T['Talk to Orvas Dren about "Hlaalu Hortator".'] = 'Parla con Orvas Dren di "Hlaalu Hortator".'
  T['Talk to Paur Maston about "business partner".'] = 'Parla con Paur Maston di "business partner".'
  T['Talk to Paur Maston about "dangerous trip" (choose: "I can accompany you to Molag Mar.").'] =
    'Parla con Paur Maston di "dangerous trip" (scegli: "I can accompany you to Molag Mar.").'
  T['Talk to Paur Maston about "dangerous trip" (choose: "Sorry, I don\'t have time for that now.").'] =
    'Parla con Paur Maston di "dangerous trip" (scegli: "Sorry, I don\'t have time for that now.").'
  T['Talk to Paur Maston about "dangerous trip".'] = 'Parla con Paur Maston di "dangerous trip".'
  T['Talk to Peakstar about "not the one".'] = 'Parla con Peakstar di "not the one".'
  T['Talk to Pemenie about "bounty".'] = 'Parla con Pemenie di "bounty".'
  T['Talk to Pemenie about "making a deal" (choose: "I can take you to Gnaar Mok.").'] =
    'Parla con Pemenie di "making a deal" (scegli: "I can take you to Gnaar Mok.").'
  T['Talk to Pemenie about "making a deal" (choose: "Sorry. You\'re on your own.").'] =
    'Parla con Pemenie di "making a deal" (scegli: "Sorry. You\'re on your own.").'
  T['Talk to Pemenie about "making a deal".'] = 'Parla con Pemenie di "making a deal".'
  T['Talk to Pemenie and agree to escort her to Gnaar Mok.'] =
    'Parla con Pemenie e accetta di scortarla fino a Gnaar Mok.'
  T['Talk to Pemenie.'] = 'Parla con Pemenie.'
  T['Talk to Percius Mercius about "Adraria Vandacia".'] = 'Parla con Percius Mercius di "Adraria Vandacia".'
  T['Talk to Percius Mercius about "Dro\'Sakhar".'] = 'Parla con Percius Mercius di "Dro\'Sakhar".'
  T['Talk to Percius Mercius about "Elith-Pal Mine" (choose: "No").'] =
    'Parla con Percius Mercius di "Elith-Pal Mine" (scegli: "No").'
  T['Talk to Percius Mercius about "Elith-Pal Mine" (choose: "Yes").'] =
    'Parla con Percius Mercius di "Elith-Pal Mine" (scegli: "Yes").'
  T['Talk to Percius Mercius about "Elith-Pal Mine".'] = 'Parla con Percius Mercius di "Elith-Pal Mine".'
  T['Talk to Percius Mercius about "Eydis Fire-Eye".'] = 'Parla con Percius Mercius di "Eydis Fire-Eye".'
  T['Talk to Percius Mercius about "Lorbumol gro-Aglakh".'] =
    'Parla con Percius Mercius di "Lorbumol gro-Aglakh".'
  T['Talk to Percius Mercius about "Nerer Beneran".'] = 'Parla con Percius Mercius di "Nerer Beneran".'
  T['Talk to Percius Mercius about "Sjoring Hard-Heart".'] =
    'Parla con Percius Mercius di "Sjoring Hard-Heart".'
  T['Talk to Percius Mercius about "Vas".'] = 'Parla con Percius Mercius di "Vas".'
  T['Talk to Percius Mercius about "alms for the poor".'] =
    'Parla con Percius Mercius di "alms for the poor".'
  T['Talk to Percius Mercius about "bandits in Suran".'] = 'Parla con Percius Mercius di "bandits in Suran".'
  T['Talk to Percius Mercius about "help us fight" (choose: "Continue > Continue").'] =
    'Parla con Percius Mercius di "help us fight" (scegli: "Continue > Continue").'
  T['Talk to Percius Mercius about "help us fight" (choose: "Continue").'] =
    'Parla con Percius Mercius di "help us fight" (scegli: "Continue").'
  T['Talk to Percius Mercius about "help us fight".'] = 'Parla con Percius Mercius di "help us fight".'
  T['Talk to Percius Mercius about "hire guards".'] = 'Parla con Percius Mercius di "hire guards".'
  T['Talk to Pierlette Rostorard about "Cure Blight".'] = 'Parla con Pierlette Rostorard di "Cure Blight".'
  T['Talk to Piernette Beluelle about "missing silver bowl" (choose: "I found your silver bowl. > I was expecting a reward. > I found it. I\'m keeping it.").'] =
    'Parla con Piernette Beluelle di "missing silver bowl" (scegli: "I found your silver bowl. > I was expecting a reward. > I found it. I\'m keeping it.").'
  T['Talk to Piernette Beluelle about "missing silver bowl" (choose: "I found your silver bowl. > No. I found it. I\'m keeping it.").'] =
    'Parla con Piernette Beluelle di "missing silver bowl" (scegli: "I found your silver bowl. > No. I found it. I\'m keeping it.").'
  T['Talk to Plitinius Mero about "Barilzar\'s Mazed Band".'] =
    'Parla con Plitinius Mero di "Barilzar\'s Mazed Band".'
  T['Talk to Plitinius Mero about "plot".'] = 'Parla con Plitinius Mero di "plot".'
  T['Talk to Ra\'Gruzgob about "Khajiit" (choose: "Looks fine").'] =
    'Parla con Ra\'Gruzgob di "Khajiit" (scegli: "Looks fine").'
  T['Talk to Ra\'Tesh about "losing a new customer" (choose: "I can promise nothing.").'] =
    'Parla con Ra\'Tesh di "losing a new customer" (scegli: "I can promise nothing.").'
  T['Talk to Ra\'Tesh about "losing a new customer" (choose: "I will do my best not to harm him.").'] =
    'Parla con Ra\'Tesh di "losing a new customer" (scegli: "I will do my best not to harm him.").'
  T['Talk to Ra\'Tesh about "losing a new customer".'] = 'Parla con Ra\'Tesh di "losing a new customer".'
  T['Talk to Rabinna about "deliver the payment".'] = 'Parla con Rabinna di "deliver the payment".'
  T['Talk to Rabinna about "hope of escape" (choose: "I can do no more for you.").'] =
    'Parla con Rabinna di "hope of escape" (scegli: "I can do no more for you.").'
  T['Talk to Rabinna about "hope of escape" (choose: "I will help you get to Im-Kilaya.").'] =
    'Parla con Rabinna di "hope of escape" (scegli: "I will help you get to Im-Kilaya.").'
  T['Talk to Rabinna about "hope of escape" (choose: "I will help you.").'] =
    'Parla con Rabinna di "hope of escape" (scegli: "I will help you.").'
  T['Talk to Rabinna about "hope of escape" (choose: "Im-Kilaya is dead. I\'m sorry. I can do no more for you.").'] =
    'Parla con Rabinna di "hope of escape" (scegli: "Im-Kilaya is dead. I\'m sorry. I can do no more for you.").'
  T['Talk to Rabinna about "hope of escape".'] = 'Parla con Rabinna di "hope of escape".'
  T['Talk to Rabinna.'] = 'Parla con Rabinna.'
  T['Talk to Radac Stungnthumz about "Myn Dhrur".'] = 'Parla con Radac Stungnthumz di "Myn Dhrur".'
  T['Talk to Radac Stungnthumz about "add fire".'] = 'Parla con Radac Stungnthumz di "add fire".'
  T['Talk to Radd Hard-Heart about "Dandsa".'] = 'Parla con Radd Hard-Heart di "Dandsa".'
  T['Talk to Radd Hard-Heart about "Jocien Ancois".'] = 'Parla con Radd Hard-Heart di "Jocien Ancois".'
  T['Talk to Radd Hard-Heart about "Sorkvild the Raven".'] =
    'Parla con Radd Hard-Heart di "Sorkvild the Raven".'
  T['Talk to Radd Hard-Heart about "breeding netch".'] = 'Parla con Radd Hard-Heart di "breeding netch".'
  T['Talk to Radd Hard-Heart about "scrap metal".'] = 'Parla con Radd Hard-Heart di "scrap metal".'
  T['Talk to Raesa Pullia about "Sixth House base" (choose: "Continue").'] =
    'Parla con Raesa Pullia di "Sixth House base" (scegli: "Continue").'
  T['Talk to Ragash gra-Shuzgub about "get me out" (choose: "Yes, follow me.").'] =
    'Parla con Ragash gra-Shuzgub di "get me out" (scegli: "Yes, follow me.").'
  T['Talk to Ralen Tilvur.'] = 'Parla con Ralen Tilvur.'
  T['Talk to Ranis Athrys about "Guild Dues".'] = 'Parla con Ranis Athrys di "Guild Dues".'
  T['Talk to Ranis Athrys about "Itermerel\'s notes".'] = 'Parla con Ranis Athrys di "Itermerel\'s notes".'
  T['Talk to Ranis Athrys about "Telvanni spy".'] = 'Parla con Ranis Athrys di "Telvanni spy".'
  T['Talk to Ranis Athrys about "join us".'] = 'Parla con Ranis Athrys di "join us".'
  T['Talk to Ranis Athrys about "necromancy" (choose: "Lie: Yes.").'] =
    'Parla con Ranis Athrys di "necromancy" (scegli: "Lie: Yes.").'
  T['Talk to Ranis Athrys about "necromancy".'] = 'Parla con Ranis Athrys di "necromancy".'
  T['Talk to Ranis Athrys about "unsanctioned training" (choose: "Yes.").'] =
    'Parla con Ranis Athrys di "unsanctioned training" (scegli: "Yes.").'
  T['Talk to Ranis Athrys about "unsanctioned training".'] =
    'Parla con Ranis Athrys di "unsanctioned training".'
  T['Talk to Rararyn Radarys about "Sixth House".'] = 'Parla con Rararyn Radarys di "Sixth House".'
  T['Talk to Rararyn Radarys.'] = 'Parla con Rararyn Radarys.'
  T['Talk to Rasha about "pressing business" (choose: "I swear to Zenithar I will deliver your shipment.").'] =
    'Parla con Rasha di "pressing business" (scegli: "I swear to Zenithar I will deliver your shipment.").'
  T['Talk to Rasha about "pressing business" (choose: "I\'m sorry. I cannot do that now.").'] =
    'Parla con Rasha di "pressing business" (scegli: "I\'m sorry. I cannot do that now.").'
  T['Talk to Rasha about "pressing business".'] = 'Parla con Rasha di "pressing business".'
  T['Talk to Rasha.'] = 'Parla con Rasha.'
  T['Talk to Ravani Llethan about "King Llethan\'s death" (choose: "Ask how she knows Llethan was murdered.").'] =
    'Parla con Ravani Llethan di "King Llethan\'s death" (scegli: "Ask how she knows Llethan was murdered.").'
  T['Talk to Raven Omayn about "Black Jinx".'] = 'Parla con Raven Omayn di "Black Jinx".'
  T['Talk to Raven Omayn about "Mouth".'] = 'Parla con Raven Omayn di "Mouth".'
  T['Talk to Raven Omayn about "Quarra Blood Potion".'] = 'Parla con Raven Omayn di "Quarra Blood Potion".'
  T['Talk to Raven Omayn about "Rimintil".'] = 'Parla con Raven Omayn di "Rimintil".'
  T['Talk to Raven Omayn about "Telvanni Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Raven Omayn di "Telvanni Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Raven Omayn about "muck".'] = 'Parla con Raven Omayn di "muck".'
  T['Talk to Raxle Berne about "Merta".'] = 'Parla con Raxle Berne di "Merta".'
  T['Talk to Raxle Berne about "an errand for you" (choose: "I will kill her for you.").'] =
    'Parla con Raxle Berne di "an errand for you" (scegli: "I will kill her for you.").'
  T['Talk to Raxle Berne about "an errand for you" (choose: "I will not do this.").'] =
    'Parla con Raxle Berne di "an errand for you" (scegli: "I will not do this.").'
  T['Talk to Raxle Berne about "an errand for you".'] = 'Parla con Raxle Berne di "an errand for you".'
  T['Talk to Raxle Berne about "serve me".'] = 'Parla con Raxle Berne di "serve me".'
  T['Talk to Raxle Berne.'] = 'Parla con Raxle Berne.'
  T['Talk to Rayna Drolan.'] = 'Parla con Rayna Drolan.'
  T['Talk to Reeh-Jah about "must get home" (choose: "A runaway slave, huh? You\'ll be worth some money back in Tel Aruhn. Come with me, or I\'ll kill you where you stand.").'] =
    'Parla con Reeh-Jah di "must get home" (scegli: "A runaway slave, huh? You\'ll be worth some money back in Tel Aruhn. Come with me, or I\'ll kill you where you stand.").'
  T['Talk to Reeh-Jah about "must get home" (choose: "A runaway slave? I\'ll help you to the Mission.").'] =
    'Parla con Reeh-Jah di "must get home" (scegli: "A runaway slave? I\'ll help you to the Mission.").'
  T['Talk to Reeh-Jah about "must get home" (choose: "Go on your way. I have no wish to get involved in this.").'] =
    'Parla con Reeh-Jah di "must get home" (scegli: "Go on your way. I have no wish to get involved in this.").'
  T['Talk to Reeh-Jah about "must get home".'] = 'Parla con Reeh-Jah di "must get home".'
  T['Talk to Reeh-Jah.'] = 'Parla con Reeh-Jah.'
  T['Talk to Relam Arinith about "doing some business".'] =
    'Parla con Relam Arinith di "doing some business".'
  T['Talk to Relms Gilvilo about "latest rumors".'] = 'Parla con Relms Gilvilo di "latest rumors".'
  T['Talk to Relur Faryon about "Sixth House".'] = 'Parla con Relur Faryon di "Sixth House".'
  T['Talk to Remasa Othril about "Odirniran".'] = 'Parla con Remasa Othril di "Odirniran".'
  T['Talk to Rerlas Mon about "selling off" (choose: "Yes, I\'d like to buy a rat.").'] =
    'Parla con Rerlas Mon di "selling off" (scegli: "Yes, I\'d like to buy a rat.").'
  T['Talk to Rerlas Mon about "selling off" (choose: "Yes, I\'d like to buy a scrib.").'] =
    'Parla con Rerlas Mon di "selling off" (scegli: "Yes, I\'d like to buy a scrib.").'
  T['Talk to Rerlas Mon about "selling off" (choose: "Yes, I\'d like to buy your exclusive pack rat.").'] =
    'Parla con Rerlas Mon di "selling off" (scegli: "Yes, I\'d like to buy your exclusive pack rat.").'
  T['Talk to Rigmor Halfhand about "investigate a crime".'] =
    'Parla con Rigmor Halfhand di "investigate a crime".'
  T['Talk to Risi Ice-Mane about "Rigmor Halfhand".'] = 'Parla con Risi Ice-Mane di "Rigmor Halfhand".'
  T['Talk to Risi Ice-Mane about "investigate a crime".'] =
    'Parla con Risi Ice-Mane di "investigate a crime".'
  T['Talk to Rolasa Oren about "guar hides".'] = 'Parla con Rolasa Oren di "guar hides".'
  T['Talk to Rolf Long-Tooth about "Ristaag".'] = 'Parla con Rolf Long-Tooth di "Ristaag".'
  T['Talk to Rolf Long-Tooth about "ensure our success".'] =
    'Parla con Rolf Long-Tooth di "ensure our success".'
  T['Talk to Rolf Long-Tooth.'] = 'Parla con Rolf Long-Tooth.'
  T['Talk to Rovone Arvel about "rent and taxes".'] = 'Parla con Rovone Arvel di "rent and taxes".'
  T['Talk to Royal Guard.'] = 'Parla con Royal Guard.'
  T['Talk to Saenus Lusius about "Nord village".'] = 'Parla con Saenus Lusius di "Nord village".'
  T['Talk to Saenus Lusius about "assist you" (choose: "I would like you to work with me.").'] =
    'Parla con Saenus Lusius di "assist you" (scegli: "I would like you to work with me.").'
  T['Talk to Saenus Lusius about "find the Captain".'] = 'Parla con Saenus Lusius di "find the Captain".'
  T['Talk to Saenus Lusius about "weapons being smuggled".'] =
    'Parla con Saenus Lusius di "weapons being smuggled".'
  T['Talk to Sakulerib about "trade goods wanted".'] = 'Parla con Sakulerib di "trade goods wanted".'
  T['Talk to Salas Valor about "Her Hands".'] = 'Parla con Salas Valor di "Her Hands".'
  T['Talk to Salas Valor about "splendid armor" (choose: "Are you an Ordinator?").'] =
    'Parla con Salas Valor di "splendid armor" (scegli: "Are you an Ordinator?").'
  T['Talk to Salas Valor about "splendid armor" (choose: "I\'m sorry. Shall I leave?").'] =
    'Parla con Salas Valor di "splendid armor" (scegli: "I\'m sorry. Shall I leave?").'
  T['Talk to Salas Valor.'] = 'Parla con Salas Valor.'
  T['Talk to Salyn Sarethi about "riddle" (choose: "I am ready > It must be a drake. > Then it\'s not a book of poetry. > It must have been a great hit.").'] =
    'Parla con Salyn Sarethi di "riddle" (scegli: "I am ready > It must be a drake. > Then it\'s not a book of poetry. > It must have been a great hit.").'
  T['Talk to Salyn Sarethi about "riddle" (choose: "I am ready > It must be a drake. > Then it\'s not a book of poetry. > Uh... A sock? I don\'t get it.").'] =
    'Parla con Salyn Sarethi di "riddle" (scegli: "I am ready > It must be a drake. > Then it\'s not a book of poetry. > Uh... A sock? I don\'t get it.").'
  T['Talk to Sanvyn Llethri.'] = 'Parla con Sanvyn Llethri.'
  T['Talk to Saprius Entius about "travel together" (choose: "Follow me").'] =
    'Parla con Saprius Entius di "travel together" (scegli: "Follow me").'
  T['Talk to Saprius Entius.'] = 'Parla con Saprius Entius.'
  T['Talk to Saruse Hloran about "latest rumors".'] = 'Parla con Saruse Hloran di "latest rumors".'
  T['Talk to Sason about "taken by cultists".'] = 'Parla con Sason di "taken by cultists".'
  T['Talk to Sason about "unholy ritual" (choose: "I can help. I\'ll try and find Malexa and return her to you.").'] =
    'Parla con Sason di "unholy ritual" (scegli: "I can help. I\'ll try and find Malexa and return her to you.").'
  T['Talk to Sason about "unholy ritual" (choose: "I\'m sorry. I can\'t help you.").'] =
    'Parla con Sason di "unholy ritual" (scegli: "I\'m sorry. I can\'t help you.").'
  T['Talk to Sason about "unholy ritual".'] = 'Parla con Sason di "unholy ritual".'
  T['Talk to Sason.'] = 'Parla con Sason.'
  T['Talk to Satyana (choose: "Keep the amulet.").'] = 'Parla con Satyana (scegli: "Keep the amulet.").'
  T['Talk to Satyana about "father\'s amulet" (choose: "Find it yourself.").'] =
    'Parla con Satyana di "father\'s amulet" (scegli: "Find it yourself.").'
  T['Talk to Satyana about "father\'s amulet" (choose: "Yes, I\'ll help you find your father\'s amulet.").'] =
    'Parla con Satyana di "father\'s amulet" (scegli: "Yes, I\'ll help you find your father\'s amulet.").'
  T['Talk to Satyana.'] = 'Parla con Satyana.'
  T['Talk to Savile Imayn about "Reeh-Jah".'] = 'Parla con Savile Imayn di "Reeh-Jah".'
  T['Talk to Savile Imayn about "recruit some miners" (choose: "Agreed. 200 drakes.").'] =
    'Parla con Savile Imayn di "recruit some miners" (scegli: "Agreed. 200 drakes.").'
  T['Talk to Savile Imayn about "something special".'] = 'Parla con Savile Imayn di "something special".'
  T['Talk to Segunivus Mantedius about "shipment of ebony" (choose: "Truth: Odral Helvi ordered me to deliver it. > Truth: Drinar Varyon in Ald\'ruhn. > Give Ebony.").'] =
    'Parla con Segunivus Mantedius di "shipment of ebony" (scegli: "Truth: Odral Helvi ordered me to deliver it. > Truth: Drinar Varyon in Ald\'ruhn. > Give Ebony.").'
  T['Talk to Seler Favelnim about "fight me".'] = 'Parla con Seler Favelnim di "fight me".'
  T['Talk to Seler Favelnim.'] = 'Parla con Seler Favelnim.'
  T['Talk to Sellus Gravius about "duties".'] = 'Parla con Sellus Gravius di "duties".'
  T['Talk to Senilias Cadiusus about "Anes Vendu".'] = 'Parla con Senilias Cadiusus di "Anes Vendu".'
  T['Talk to Senilias Cadiusus about "excavation report".'] =
    'Parla con Senilias Cadiusus di "excavation report".'
  T['Talk to Senyndie about "Ahnassi".'] = 'Parla con Senyndie di "Ahnassi".'
  T['Talk to Serer Andrano about "kindly Redguard".'] = 'Parla con Serer Andrano di "kindly Redguard".'
  T['Talk to Serjo Avon Oran about "Inanius egg mine" (choose: "Nileno Dorvayn asked me to kill the kwama queen. > I accept your offer.").'] =
    'Parla con Serjo Avon Oran di "Inanius egg mine" (scegli: "Nileno Dorvayn asked me to kill the kwama queen. > I accept your offer.").'
  T['Talk to Serjo Avon Oran about "bandits in Suran".'] = 'Parla con Serjo Avon Oran di "bandits in Suran".'
  T['Talk to Severia Gratius about "Imperial matter" (choose: "I can\'t help you right now, Severia. I have other pressing matters to attend to.").'] =
    'Parla con Severia Gratius di "Imperial matter" (scegli: "I can\'t help you right now, Severia. I have other pressing matters to attend to.").'
  T['Talk to Severia Gratius about "Imperial matter" (choose: "I would be honored to serve the Empire.  What must I do, Severia?").'] =
    'Parla con Severia Gratius di "Imperial matter" (scegli: "I would be honored to serve the Empire.  What must I do, Severia?").'
  T['Talk to Severia Gratius about "Imperial matter" (choose: "I\'ll help you Severia.  Just tell me what you need done.").'] =
    'Parla con Severia Gratius di "Imperial matter" (scegli: "I\'ll help you Severia.  Just tell me what you need done.").'
  T['Talk to Severia Gratius about "Imperial matter" (choose: "No thanks, Severia.  This is an Imperial matter, and I\'ve got other business to attend to.").'] =
    'Parla con Severia Gratius di "Imperial matter" (scegli: "No thanks, Severia.  This is an Imperial matter, and I\'ve got other business to attend to.").'
  T['Talk to Severia Gratius about "moon sugar investigation".'] =
    'Parla con Severia Gratius di "moon sugar investigation".'
  T['Talk to Sevisa Teran about "Addhiranirr".'] = 'Parla con Sevisa Teran di "Addhiranirr".'
  T['Talk to Shadbak gra-Burbug about "New-Shoes Bragor" (choose: "How did you know Mebestien had one? > Let New-Shoes go, and I\'ll forget about it.").'] =
    'Parla con Shadbak gra-Burbug di "New-Shoes Bragor" (scegli: "How did you know Mebestien had one? > Let New-Shoes go, and I\'ll forget about it.").'
  T['Talk to Sharn gra-Muzgob about "Andrano Ancestral Tomb".'] =
    'Parla con Sharn gra-Muzgob di "Andrano Ancestral Tomb".'
  T['Talk to Sharn gra-Muzgob about "Errand".'] = 'Parla con Sharn gra-Muzgob di "Errand".'
  T['Talk to Sharn gra-Muzgob about "Nerevarine cult".'] = 'Parla con Sharn gra-Muzgob di "Nerevarine cult".'
  T['Talk to Sharn gra-Muzgob about "necromancers" (choose: "Teach me a ghost summoning.").'] =
    'Parla con Sharn gra-Muzgob di "necromancers" (scegli: "Teach me a ghost summoning.").'
  T['Talk to Sharn gra-Muzgob about "necromancers" (choose: "Teach me a skeleton summoning").'] =
    'Parla con Sharn gra-Muzgob di "necromancers" (scegli: "Teach me a skeleton summoning").'
  T['Talk to Sharn gra-Muzgob about "necromancers".'] = 'Parla con Sharn gra-Muzgob di "necromancers".'
  T['Talk to Shazgob gra-Luzgan about "Mossanon".'] = 'Parla con Shazgob gra-Luzgan di "Mossanon".'
  T['Talk to Shunari Eye-Fly about "Crimson Plague".'] = 'Parla con Shunari Eye-Fly di "Crimson Plague".'
  T['Talk to Shunari Eye-Fly about "Gedna Relvel".'] = 'Parla con Shunari Eye-Fly di "Gedna Relvel".'
  T['Talk to Shunari Eye-Fly about "help Shunari".'] = 'Parla con Shunari Eye-Fly di "help Shunari".'
  T['Talk to Shunari Eye-Fly about "secret passage".'] = 'Parla con Shunari Eye-Fly di "secret passage".'
  T['Talk to Sigvatr the Strong about "wergild".'] = 'Parla con Sigvatr the Strong di "wergild".'
  T['Talk to Sinnammu Mirpal about "accompany you" (choose: "Yes, please accompany me to Ald Daedroth.").'] =
    'Parla con Sinnammu Mirpal di "accompany you" (scegli: "Yes, please accompany me to Ald Daedroth.").'
  T['Talk to Sinnammu Mirpal about "accompany you".'] = 'Parla con Sinnammu Mirpal di "accompany you".'
  T['Talk to Sinnammu Mirpal about "arrange a meeting" (choose: "I did.").'] =
    'Parla con Sinnammu Mirpal di "arrange a meeting" (scegli: "I did.").'
  T['Talk to Sinnammu Mirpal about "arrange a meeting" (choose: "Minabibi did.").'] =
    'Parla con Sinnammu Mirpal di "arrange a meeting" (scegli: "Minabibi did.").'
  T['Talk to Sinnammu Mirpal about "make it safe".'] = 'Parla con Sinnammu Mirpal di "make it safe".'
  T['Talk to Sinnammu Mirpal about "name you Nerevarine".'] =
    'Parla con Sinnammu Mirpal di "name you Nerevarine".'
  T['Talk to Sinnammu Mirpal about "safe place".'] = 'Parla con Sinnammu Mirpal di "safe place".'
  T['Talk to Sinyaramen about "Mossanon".'] = 'Parla con Sinyaramen di "Mossanon".'
  T['Talk to Sinyaramen about "Vilandon".'] = 'Parla con Sinyaramen di "Vilandon".'
  T['Talk to Sinyaramen about "killed by your kind".'] = 'Parla con Sinyaramen di "killed by your kind".'
  T['Talk to Sirilonwe about "Vampire dust".'] = 'Parla con Sirilonwe di "Vampire dust".'
  T['Talk to Sirilonwe about "someone killed".'] = 'Parla con Sirilonwe di "someone killed".'
  T['Talk to Sjoring Hard-Heart about "Thieves Guild bosses".'] =
    'Parla con Sjoring Hard-Heart di "Thieves Guild bosses".'
  T['Talk to Sjoring Hard-Heart about "master thief" (choose: "Refuse").'] =
    'Parla con Sjoring Hard-Heart di "master thief" (scegli: "Refuse").'
  T['Talk to Sjoring Hard-Heart about "master thief" (choose: "Tell All").'] =
    'Parla con Sjoring Hard-Heart di "master thief" (scegli: "Tell All").'
  T['Talk to Sjoring Hard-Heart about "master thief".'] = 'Parla con Sjoring Hard-Heart di "master thief".'
  T['Talk to Skaal Honor Guard.'] = 'Parla con Skaal Honor Guard.'
  T['Talk to Skink-in-Tree\'s-Shade about "Ancestral Tomb".'] =
    'Parla con Skink-in-Tree\'s-Shade di "Ancestral Tomb".'
  T['Talk to Skink-in-Tree\'s-Shade about "Detect Creatures Potion".'] =
    'Parla con Skink-in-Tree\'s-Shade di "Detect Creatures Potion".'
  T['Talk to Skink-in-Tree\'s-Shade about "Galur Rithari\'s papers".'] =
    'Parla con Skink-in-Tree\'s-Shade di "Galur Rithari\'s papers".'
  T['Talk to Skink-in-Tree\'s-Shade about "Tenyeminwe".'] =
    'Parla con Skink-in-Tree\'s-Shade di "Tenyeminwe".'
  T['Talk to Skink-in-Tree\'s-Shade about "Vampires of Vvardenfell".'] =
    'Parla con Skink-in-Tree\'s-Shade di "Vampires of Vvardenfell".'
  T['Talk to Skink-in-Tree\'s-Shade about "arrange a meeting".'] =
    'Parla con Skink-in-Tree\'s-Shade di "arrange a meeting".'
  T['Talk to Skink-in-Tree\'s-Shade about "ash ghoul".'] = 'Parla con Skink-in-Tree\'s-Shade di "ash ghoul".'
  T['Talk to Skink-in-Tree\'s-Shade about "duties".'] = 'Parla con Skink-in-Tree\'s-Shade di "duties".'
  T['Talk to Skink-in-Tree\'s-Shade about "necromancy".'] =
    'Parla con Skink-in-Tree\'s-Shade di "necromancy".'
  T['Talk to Skjoldr Wolf-Runner about "Mirisa never returned".'] =
    'Parla con Skjoldr Wolf-Runner di "Mirisa never returned".'
  T['Talk to Socucius Ergalla about "murder of Processus Vitellius" (choose: "Yes, but I no longer have the money.").'] =
    'Parla con Socucius Ergalla di "murder of Processus Vitellius" (scegli: "Yes, but I no longer have the money.").'
  T['Talk to Socucius Ergalla about "murder of Processus Vitellius".'] =
    'Parla con Socucius Ergalla di "murder of Processus Vitellius".'
  T['Talk to Somutis Vunnis about "essential supplies".'] =
    'Parla con Somutis Vunnis di "essential supplies".'
  T['Talk to Sondaale of Shimmerene about "travel together" (choose: "Follow me").'] =
    'Parla con Sondaale of Shimmerene di "travel together" (scegli: "Follow me").'
  T['Talk to Sondaale of Shimmerene.'] = 'Parla con Sondaale of Shimmerene.'
  T['Talk to Sonummu Zabamat about "Counsel".'] = 'Parla con Sonummu Zabamat di "Counsel".'
  T['Talk to Sonummu Zabamat about "trade goods wanted" (choose: "Continue").'] =
    'Parla con Sonummu Zabamat di "trade goods wanted" (scegli: "Continue").'
  T['Talk to Sosia Caristiana about "Cloudcleaver".'] = 'Parla con Sosia Caristiana di "Cloudcleaver".'
  T['Talk to Sosia Caristiana about "Hlormar".'] = 'Parla con Sosia Caristiana di "Hlormar".'
  T['Talk to Sottilde about "code book".'] = 'Parla con Sottilde di "code book".'
  T['Talk to Sovali Uvayn about "Nads Tharen".'] = 'Parla con Sovali Uvayn di "Nads Tharen".'
  T['Talk to Sovor Trandel about "Nerano Manor".'] = 'Parla con Sovor Trandel di "Nerano Manor".'
  T['Talk to Stentus Tullius about "Marsus Tullius".'] = 'Parla con Stentus Tullius di "Marsus Tullius".'
  T['Talk to Stentus Tullius about "Marsus Tullius\' hides".'] =
    'Parla con Stentus Tullius di "Marsus Tullius\' hides".'
  T['Talk to Storm Atronach about "riddle" (choose: "The Orc.").'] =
    'Parla con Storm Atronach di "riddle" (scegli: "The Orc.").'
  T['Talk to Sugar-Lips Habasi about "Dwemer artifacts".'] =
    'Parla con Sugar-Lips Habasi di "Dwemer artifacts".'
  T['Talk to Sugar-Lips Habasi about "Nerano Manor".'] = 'Parla con Sugar-Lips Habasi di "Nerano Manor".'
  T['Talk to Sugar-Lips Habasi about "New-Shoes Bragor".'] =
    'Parla con Sugar-Lips Habasi di "New-Shoes Bragor".'
  T['Talk to Sugar-Lips Habasi about "South Wall".'] = 'Parla con Sugar-Lips Habasi di "South Wall".'
  T['Talk to Sugar-Lips Habasi about "Vintage Brandy".'] = 'Parla con Sugar-Lips Habasi di "Vintage Brandy".'
  T['Talk to Sugar-Lips Habasi about "diamond".'] = 'Parla con Sugar-Lips Habasi di "diamond".'
  T['Talk to Sugar-Lips Habasi about "jobs".'] = 'Parla con Sugar-Lips Habasi di "jobs".'
  T['Talk to Sul-Matuul about "False Gods".'] = 'Parla con Sul-Matuul di "False Gods".'
  T['Talk to Sul-Matuul about "Moon-and-Star".'] = 'Parla con Sul-Matuul di "Moon-and-Star".'
  T['Talk to Sul-Matuul about "Third trial" (choose: "Continue > Continue").'] =
    'Parla con Sul-Matuul di "Third trial" (scegli: "Continue > Continue").'
  T['Talk to Sul-Matuul about "Urshilaku Nerevarine".'] = 'Parla con Sul-Matuul di "Urshilaku Nerevarine".'
  T['Talk to Sul-Matuul about "Urshilaku burial caverns".'] =
    'Parla con Sul-Matuul di "Urshilaku burial caverns".'
  T['Talk to Sul-Matuul about "counsel of Sul-Matuul" (choose: "Continue").'] =
    'Parla con Sul-Matuul di "counsel of Sul-Matuul" (scegli: "Continue").'
  T['Talk to Sul-Matuul about "curse of Dagoth Ur".'] = 'Parla con Sul-Matuul di "curse of Dagoth Ur".'
  T['Talk to Sul-Matuul about "duty".'] = 'Parla con Sul-Matuul di "duty".'
  T['Talk to Sul-Matuul about "initiation rite".'] = 'Parla con Sul-Matuul di "initiation rite".'
  T['Talk to Sul-Matuul about "need".'] = 'Parla con Sul-Matuul di "need".'
  T['Talk to Svenja Snow-Song about "beast must be stopped" (choose: "No, I can\'t help you, Svenja.  Your problems are none of my concern.").'] =
    'Parla con Svenja Snow-Song di "beast must be stopped" (scegli: "No, I can\'t help you, Svenja.  Your problems are none of my concern.").'
  T['Talk to Svenja Snow-Song about "beast must be stopped" (choose: "Yes, I will kill the Udyrfrykte and claim the chieftain\'s throne of Thirsk.").'] =
    'Parla con Svenja Snow-Song di "beast must be stopped" (scegli: "Yes, I will kill the Udyrfrykte and claim the chieftain\'s throne of Thirsk.").'
  T['Talk to Svenja Snow-Song about "mead hall business" (choose: "Order mead from Skyrim").'] =
    'Parla con Svenja Snow-Song di "mead hall business" (scegli: "Order mead from Skyrim").'
  T['Talk to Svenja Snow-Song about "mead hall business" (choose: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").'] =
    'Parla con Svenja Snow-Song di "mead hall business" (scegli: "Send out hunters to kill snow bears and snow wolves, and return with their pelts").'
  T['Talk to Svenja Snow-Song about "one more task".'] = 'Parla con Svenja Snow-Song di "one more task".'
  T['Talk to Svenja Snow-Song.'] = 'Parla con Svenja Snow-Song.'
  T['Talk to Synette Jeline about "lady in distress" (choose: "I can\'t help you.").'] =
    'Parla con Synette Jeline di "lady in distress" (scegli: "I can\'t help you.").'
  T['Talk to Synette Jeline about "lady in distress" (choose: "It would be my pleasure.").'] =
    'Parla con Synette Jeline di "lady in distress" (scegli: "It would be my pleasure.").'
  T['Talk to Synette Jeline about "lady in distress" (choose: "Sorry, tough luck.").'] =
    'Parla con Synette Jeline di "lady in distress" (scegli: "Sorry, tough luck.").'
  T['Talk to Synette Jeline about "lady in distress" (choose: "Sure.").'] =
    'Parla con Synette Jeline di "lady in distress" (scegli: "Sure.").'
  T['Talk to Synette Jeline about "lady in distress".'] = 'Parla con Synette Jeline di "lady in distress".'
  T['Talk to Synnolian Tunifus (choose: "I admit my failure, and beg for forgiveness.").'] =
    'Parla con Synnolian Tunifus (scegli: "I admit my failure, and beg for forgiveness.").'
  T['Talk to Synnolian Tunifus (choose: "I have something else to ask about.").'] =
    'Parla con Synnolian Tunifus (scegli: "I have something else to ask about.").'
  T['Talk to Synnolian Tunifus (choose: "I\'m ready for a lay healer task.").'] =
    'Parla con Synnolian Tunifus (scegli: "I\'m ready for a lay healer task.").'
  T['Talk to Synnolian Tunifus for the next lay healer task.'] =
    'Parla con Synnolian Tunifus per il prossimo incarico da guaritore laico.'
  T['Talk to Tanusea Veloth about "leave Vivec City" (choose: "Do this as a favor for me.").'] =
    'Parla con Tanusea Veloth di "leave Vivec City" (scegli: "Do this as a favor for me.").'
  T['Talk to Tanusea Veloth about "leave Vivec City" (choose: "Quote from Saryoni\'s Sermons.").'] =
    'Parla con Tanusea Veloth di "leave Vivec City" (scegli: "Quote from Saryoni\'s Sermons.").'
  T['Talk to Tanusea Veloth about "leave Vivec City" (choose: "You have the Divine Disease.").'] =
    'Parla con Tanusea Veloth di "leave Vivec City" (scegli: "You have the Divine Disease.").'
  T['Talk to Taren Andoren.'] = 'Parla con Taren Andoren.'
  T['Talk to Tarer Braryn about "Apologies" (choose: "I\'ve got troubles enough of my own, thanks").'] =
    'Parla con Tarer Braryn di "Apologies" (scegli: "I\'ve got troubles enough of my own, thanks").'
  T['Talk to Tarer Braryn about "Apologies" (choose: "Sure, why not?").'] =
    'Parla con Tarer Braryn di "Apologies" (scegli: "Sure, why not?").'
  T['Talk to Tarer Braryn about "Apologies".'] = 'Parla con Tarer Braryn di "Apologies".'
  T['Talk to Taros Dral about "sensitive matters" (choose: "I do not wish to become involved.").'] =
    'Parla con Taros Dral di "sensitive matters" (scegli: "I do not wish to become involved.").'
  T['Talk to Taros Dral about "sensitive matters" (choose: "I would like to help.").'] =
    'Parla con Taros Dral di "sensitive matters" (scegli: "I would like to help.").'
  T['Talk to Taros Dral about "sensitive matters".'] = 'Parla con Taros Dral di "sensitive matters".'
  T['Talk to Tarvyn Faren about "travel together" (choose: "Follow me.").'] =
    'Parla con Tarvyn Faren di "travel together" (scegli: "Follow me.").'
  T['Talk to Tashpi Ashibael about "necromancy" (choose: "Ranis Athrys. > Tell me more.").'] =
    'Parla con Tashpi Ashibael di "necromancy" (scegli: "Ranis Athrys. > Tell me more.").'
  T['Talk to Tashpi Ashibael about "necromancy".'] = 'Parla con Tashpi Ashibael di "necromancy".'
  T['Talk to Tashpi Ashibael about "plan".'] = 'Parla con Tashpi Ashibael di "plan".'
  T['Talk to Tauryon about "alms for the poor".'] = 'Parla con Tauryon di "alms for the poor".'
  T['Talk to Tenyeminwe about "travel together" (choose: "Follow me.").'] =
    'Parla con Tenyeminwe di "travel together" (scegli: "Follow me.").'
  T["Talk to Tenyeminwe at Dirty Muriel's in Sadrith Mora about travelling together."] =
    "Parla con Tenyeminwe al Dirty Muriel's di Sadrith Mora per viaggiare insieme."
  T['Talk to Teres Arothan about "travel together" (choose: "Follow me").'] =
    'Parla con Teres Arothan di "travel together" (scegli: "Follow me").'
  T['Talk to Teris Raledran about "be of some use" (choose: "Certainly. I can help you...the both of you...get to Vivec.").'] =
    'Parla con Teris Raledran di "be of some use" (scegli: "Certainly. I can help you...the both of you...get to Vivec.").'
  T['Talk to Teris Raledran about "be of some use" (choose: "Sorry. I don\'t have time for this right now.").'] =
    'Parla con Teris Raledran di "be of some use" (scegli: "Sorry. I don\'t have time for this right now.").'
  T['Talk to Teris Raledran about "be of some use".'] = 'Parla con Teris Raledran di "be of some use".'
  T['Talk to Teris Raledran about "compensation".'] = 'Parla con Teris Raledran di "compensation".'
  T['Talk to Tharer Rotheloth about "Delvam Andarys".'] = 'Parla con Tharer Rotheloth di "Delvam Andarys".'
  T['Talk to Tharer Rotheloth about "Galom Daeus".'] = 'Parla con Tharer Rotheloth di "Galom Daeus".'
  T['Talk to Tharer Rotheloth about "Lette".'] = 'Parla con Tharer Rotheloth di "Lette".'
  T['Talk to Tharer Rotheloth about "Mount Kand".'] = 'Parla con Tharer Rotheloth di "Mount Kand".'
  T['Talk to Tharsten Heart-Fang about "attack on the Imperial fort".'] =
    'Parla con Tharsten Heart-Fang di "attack on the Imperial fort".'
  T['Talk to Tharsten Heart-Fang about "fight through" (choose: "Let us go together.").'] =
    'Parla con Tharsten Heart-Fang di "fight through" (scegli: "Let us go together.").'
  T['Talk to Tharsten Heart-Fang about "fight through" (choose: "Only one may survive the Hunt. Me.").'] =
    'Parla con Tharsten Heart-Fang di "fight through" (scegli: "Only one may survive the Hunt. Me.").'
  T['Talk to Tharsten Heart-Fang about "investigate a crime".'] =
    'Parla con Tharsten Heart-Fang di "investigate a crime".'
  T['Talk to Tharsten Heart-Fang about "much to atone for".'] =
    'Parla con Tharsten Heart-Fang di "much to atone for".'
  T['Talk to Tharsten Heart-Fang about "prove your strength".'] =
    'Parla con Tharsten Heart-Fang di "prove your strength".'
  T['Talk to Tharsten Heart-Fang about "prove your wisdom".'] =
    'Parla con Tharsten Heart-Fang di "prove your wisdom".'
  T['Talk to Tharsten Heart-Fang about "restore the power of the Skaal".'] =
    'Parla con Tharsten Heart-Fang di "restore the power of the Skaal".'
  T['Talk to Tharsten Heart-Fang about "the power of the Skaal".'] =
    'Parla con Tharsten Heart-Fang di "the power of the Skaal".'
  T['Talk to Tharsten Heart-Fang about "verdict is yours" (choose: "Feed him to the wolves.").'] =
    'Parla con Tharsten Heart-Fang di "verdict is yours" (scegli: "Feed him to the wolves.").'
  T['Talk to Tharsten Heart-Fang about "verdict is yours" (choose: "I choose exile.").'] =
    'Parla con Tharsten Heart-Fang di "verdict is yours" (scegli: "I choose exile.").'
  T['Talk to Tharsten Heart-Fang about "verdict is yours".'] =
    'Parla con Tharsten Heart-Fang di "verdict is yours".'
  T['Talk to Tharsten Heart-Fang.'] = 'Parla con Tharsten Heart-Fang.'
  T['Talk to Thavere Vedrano about "seen him get angry".'] =
    'Parla con Thavere Vedrano di "seen him get angry".'
  T['Talk to Theldyn Virith about "Ashalmawia".'] = 'Parla con Theldyn Virith di "Ashalmawia".'
  T['Talk to Theldyn Virith about "Ashimanu Mine".'] = 'Parla con Theldyn Virith di "Ashimanu Mine".'
  T['Talk to Theldyn Virith about "Kagouti den".'] = 'Parla con Theldyn Virith di "Kagouti den".'
  T['Talk to Theldyn Virith about "Old Blue Fin".'] = 'Parla con Theldyn Virith di "Old Blue Fin".'
  T['Talk to Theldyn Virith about "Shishi report".'] = 'Parla con Theldyn Virith di "Shishi report".'
  T['Talk to Therana about "Ash Yams".'] = 'Parla con Therana di "Ash Yams".'
  T['Talk to Therana about "Telvanni Hortator" (choose: "Amuse her, then quickly ask to be named Hortator.").'] =
    'Parla con Therana di "Telvanni Hortator" (scegli: "Amuse her, then quickly ask to be named Hortator.").'
  T['Talk to Therana about "Telvanni Hortator" (choose: "Listen politely. > Continue to listen politely. > Stubbornly continue to listen politely. > Stubbornly continue to listen politely. > Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Therana di "Telvanni Hortator" (scegli: "Listen politely. > Continue to listen politely. > Stubbornly continue to listen politely. > Stubbornly continue to listen politely. > Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Therana about "Telvanni Hortator" (choose: "Listen politely. > Continue to listen politely. > Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Therana di "Telvanni Hortator" (scegli: "Listen politely. > Continue to listen politely. > Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Therana about "Telvanni Hortator" (choose: "Listen politely. > Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Therana di "Telvanni Hortator" (scegli: "Listen politely. > Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Therana.'] = 'Parla con Therana.'
  T['Talk to Therdon about "drink away" (choose: "Continue > Continue").'] =
    'Parla con Therdon di "drink away" (scegli: "Continue > Continue").'
  T['Talk to Therdon.'] = 'Parla con Therdon.'
  T['Talk to Tholer Saryoni about "Ebony Mail".'] = 'Parla con Tholer Saryoni di "Ebony Mail".'
  T['Talk to Tholer Saryoni about "Four Corners".'] = 'Parla con Tholer Saryoni di "Four Corners".'
  T['Talk to Tholer Saryoni about "Gambolpuddy".'] = 'Parla con Tholer Saryoni di "Gambolpuddy".'
  T['Talk to Tholer Saryoni about "Ordinators have failed".'] =
    'Parla con Tholer Saryoni di "Ordinators have failed".'
  T['Talk to Tholer Saryoni about "Temple\'s doctrine" (choose: "Apologize, and promise to avoid bloodshed in the future").'] =
    'Parla con Tholer Saryoni di "Temple\'s doctrine" (scegli: "Apologize, and promise to avoid bloodshed in the future").'
  T['Talk to Thormoor Gray-Wave about "eternal wakefulness".'] =
    'Parla con Thormoor Gray-Wave di "eternal wakefulness".'
  T['Talk to Thormoor Gray-Wave about "that night at sea".'] =
    'Parla con Thormoor Gray-Wave di "that night at sea".'
  T['Talk to Thormoor Gray-Wave.'] = 'Parla con Thormoor Gray-Wave.'
  T['Talk to Thoronor about "my friend" (choose: "I\'ll try and find your friend.").'] =
    'Parla con Thoronor di "my friend" (scegli: "I\'ll try and find your friend.").'
  T['Talk to Thoronor about "my friend" (choose: "I\'ve not got time for that now.").'] =
    'Parla con Thoronor di "my friend" (scegli: "I\'ve not got time for that now.").'
  T['Talk to Thoronor about "my friend".'] = 'Parla con Thoronor di "my friend".'
  T['Talk to Thrud about "Dilborn" (choose: "No, thanks. I don\'t have the time.").'] =
    'Parla con Thrud di "Dilborn" (scegli: "No, thanks. I don\'t have the time.").'
  T['Talk to Thrud about "Dilborn" (choose: "Okay, I will help you.").'] =
    'Parla con Thrud di "Dilborn" (scegli: "Okay, I will help you.").'
  T['Talk to Thrud.'] = 'Parla con Thrud.'
  T['Talk to Tidros Indaram about "armor repair debts" (choose: "Giras refuses to pay his debts.").'] =
    'Parla con Tidros Indaram di "armor repair debts" (scegli: "Giras refuses to pay his debts.").'
  T['Talk to Tienius Delitian about "King Llethan\'s death".'] =
    'Parla con Tienius Delitian di "King Llethan\'s death".'
  T['Talk to Tienius Delitian about "Temple informant" (choose: "Ask whether King Helseth is a loyal supporter of the Temple. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "Temple informant" (scegli: "Ask whether King Helseth is a loyal supporter of the Temple. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "Temple informant" (choose: "I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "Temple informant" (scegli: "I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "Temple informant".'] =
    'Parla con Tienius Delitian di "Temple informant".'
  T['Talk to Tienius Delitian about "anonymous writer" (choose: "\'Lies\'? Helseth IS a poisoner, isn\'t he? > Fine. Then tell me more about this mission. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "anonymous writer" (scegli: "\'Lies\'? Helseth IS a poisoner, isn\'t he? > Fine. Then tell me more about this mission. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "anonymous writer" (choose: "Continue").'] =
    'Parla con Tienius Delitian di "anonymous writer" (scegli: "Continue").'
  T['Talk to Tienius Delitian about "anonymous writer" (choose: "Tell me more about this mission. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "anonymous writer" (scegli: "Tell me more about this mission. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "anonymous writer" (choose: "Yes, and I expect 3000 gold to cover my expenses.").'] =
    'Parla con Tienius Delitian di "anonymous writer" (scegli: "Yes, and I expect 3000 gold to cover my expenses.").'
  T['Talk to Tienius Delitian about "anonymous writer" (choose: "Yes. A small sacrifice in the service of my king.").'] =
    'Parla con Tienius Delitian di "anonymous writer" (scegli: "Yes. A small sacrifice in the service of my king.").'
  T['Talk to Tienius Delitian about "anonymous writer".'] =
    'Parla con Tienius Delitian di "anonymous writer".'
  T['Talk to Tienius Delitian about "disloyalty among the Guards" (choose: "Ask about specific guards. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "disloyalty among the Guards" (scegli: "Ask about specific guards. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "disloyalty among the Guards" (choose: "I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "disloyalty among the Guards" (scegli: "I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "disloyalty among the Guards".'] =
    'Parla con Tienius Delitian di "disloyalty among the Guards".'
  T['Talk to Tienius Delitian about "evidence of conspiracy" (choose: "Ask about Llethan Manor defenses. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "evidence of conspiracy" (scegli: "Ask about Llethan Manor defenses. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "evidence of conspiracy" (choose: "Ask about Llethan Manor defenses.").'] =
    'Parla con Tienius Delitian di "evidence of conspiracy" (scegli: "Ask about Llethan Manor defenses.").'
  T['Talk to Tienius Delitian about "evidence of conspiracy" (choose: "I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "evidence of conspiracy" (scegli: "I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "evidence of conspiracy" (choose: "I\'m not interested.").'] =
    'Parla con Tienius Delitian di "evidence of conspiracy" (scegli: "I\'m not interested.").'
  T['Talk to Tienius Delitian about "evidence of conspiracy".'] =
    'Parla con Tienius Delitian di "evidence of conspiracy".'
  T['Talk to Tienius Delitian about "investigate the disturbance".'] =
    'Parla con Tienius Delitian di "investigate the disturbance".'
  T['Talk to Tienius Delitian about "official matter" (choose: "Show him evidence Helseth tried to have you killed. > Tell me more. > Ask whether Athyn Llethan died a natural death. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "official matter" (scegli: "Show him evidence Helseth tried to have you killed. > Tell me more. > Ask whether Athyn Llethan died a natural death. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian about "official matter" (choose: "Tell me more. > Ask whether Athyn Llethan died a natural death. > I\'ll take care of it.").'] =
    'Parla con Tienius Delitian di "official matter" (scegli: "Tell me more. > Ask whether Athyn Llethan died a natural death. > I\'ll take care of it.").'
  T['Talk to Tienius Delitian.'] = 'Parla con Tienius Delitian.'
  T['Talk to Tinos Drothan about "stole all my goods" (choose: "I can help you recover your goods.").'] =
    'Parla con Tinos Drothan di "stole all my goods" (scegli: "I can help you recover your goods.").'
  T['Talk to Tinos Drothan about "stole all my goods" (choose: "Sorry, I don\'t have time for you right now.").'] =
    'Parla con Tinos Drothan di "stole all my goods" (scegli: "Sorry, I don\'t have time for you right now.").'
  T['Talk to Tinos Drothan about "stole all my goods".'] = 'Parla con Tinos Drothan di "stole all my goods".'
  T['Talk to Tinos Drothan.'] = 'Parla con Tinos Drothan.'
  T['Talk to Tinti about "guar hide shipment" (choose: "Thank you, friends. I will return the hides to the trader.").'] =
    'Parla con Tinti di "guar hide shipment" (scegli: "Thank you, friends. I will return the hides to the trader.").'
  T['Talk to Tinti about "guar hide shipment".'] = 'Parla con Tinti di "guar hide shipment".'
  T['Talk to Tiras Sadus about "work".'] = 'Parla con Tiras Sadus di "work".'
  T['Talk to Tirvel Balen about "report".'] = 'Parla con Tirvel Balen di "report".'
  T['Talk to Tongue-Toad about "alms for the poor".'] = 'Parla con Tongue-Toad di "alms for the poor".'
  T['Talk to Tongue-Toad about "kill me" (choose: "Let him leave town").'] =
    'Parla con Tongue-Toad di "kill me" (scegli: "Let him leave town").'
  T['Talk to Tongue-Toad about "kill me" (choose: "Talk > Let him leave town").'] =
    'Parla con Tongue-Toad di "kill me" (scegli: "Talk > Let him leave town").'
  T['Talk to Toralf about "equipment".'] = 'Parla con Toralf di "equipment".'
  T['Talk to Torasa Aram about "Barilzar\'s Mazed Band".'] =
    'Parla con Torasa Aram di "Barilzar\'s Mazed Band".'
  T['Talk to Torasa Aram about "Museum of Artifacts".'] = 'Parla con Torasa Aram di "Museum of Artifacts".'
  T['Talk to Torasa Aram about "compensation".'] = 'Parla con Torasa Aram di "compensation".'
  T['Talk to Toris Saren about "Nalvilie Saren" (choose: "Yes.").'] =
    'Parla con Toris Saren di "Nalvilie Saren" (scegli: "Yes.").'
  T['Talk to Tralas Rendas about "Beden Giladren".'] = 'Parla con Tralas Rendas di "Beden Giladren".'
  T['Talk to Traven Marvos about "little secret".'] = 'Parla con Traven Marvos di "little secret".'
  T['Talk to Trebonius Artorius about "Arch-Mage" (choose: "I will meet you in the Arena.").'] =
    'Parla con Trebonius Artorius di "Arch-Mage" (scegli: "I will meet you in the Arena.").'
  T['Talk to Trebonius Artorius about "Disappearance of the Dwarves".'] =
    'Parla con Trebonius Artorius di "Disappearance of the Dwarves".'
  T['Talk to Trebonius Artorius about "House Telvanni".'] =
    'Parla con Trebonius Artorius di "House Telvanni".'
  T['Talk to Trebonius Artorius about "Telvanni spy" (choose: "Lie: Ranis Athrys is a Telvanni spy.").'] =
    'Parla con Trebonius Artorius di "Telvanni spy" (scegli: "Lie: Ranis Athrys is a Telvanni spy.").'
  T['Talk to Trebonius Artorius about "credentials".'] = 'Parla con Trebonius Artorius di "credentials".'
  T['Talk to Trebonius Artorius about "duties".'] = 'Parla con Trebonius Artorius di "duties".'
  T['Talk to Trels Varis (choose: "Excuse me. I\'m just an honest working burglar, and I want no trouble.").'] =
    'Parla con Trels Varis (scegli: "Excuse me. I\'m just an honest working burglar, and I want no trouble.").'
  T['Talk to Trels Varis (choose: "I\'m looking for the Eye of Argonia.").'] =
    'Parla con Trels Varis (scegli: "I\'m looking for the Eye of Argonia.").'
  T['Talk to Trels Varis (choose: "My mistake. I\'ll leave, and keep your secret. Honest.").'] =
    'Parla con Trels Varis (scegli: "My mistake. I\'ll leave, and keep your secret. Honest.").'
  T['Talk to Trels Varis (choose: "You will stop printing lies about King Helseth. > I think a donation of 3000 gold to the Widows and Orphans Fund will stop you.").'] =
    'Parla con Trels Varis (scegli: "You will stop printing lies about King Helseth. > I think a donation of 3000 gold to the Widows and Orphans Fund will stop you.").'
  T['Talk to Trels Varis (choose: "You will stop printing lies about King Helseth. > I think a gift of 1000 gold will stop you.").'] =
    'Parla con Trels Varis (scegli: "You will stop printing lies about King Helseth. > I think a gift of 1000 gold will stop you.").'
  T['Talk to Trels Varis (choose: "You will stop printing lies about King Helseth. > I think killing you will stop you.").'] =
    'Parla con Trels Varis (scegli: "You will stop printing lies about King Helseth. > I think killing you will stop you.").'
  T['Talk to Trels Varis (choose: "You will stop printing lies about King Helseth. > I think threatening your aged parents will stop you.").'] =
    'Parla con Trels Varis (scegli: "You will stop printing lies about King Helseth. > I think threatening your aged parents will stop you.").'
  T['Talk to Tsiya about "Note From Ernil" (choose: "No, I didn\'t find anything.").'] =
    'Parla con Tsiya di "Note From Ernil" (scegli: "No, I didn\'t find anything.").'
  T['Talk to Tsiya about "Note From Ernil" (choose: "Yes, there was something on the body that might have belonged to you.").'] =
    'Parla con Tsiya di "Note From Ernil" (scegli: "Yes, there was something on the body that might have belonged to you.").'
  T['Talk to Tsiya about "Note From Ernil".'] = 'Parla con Tsiya di "Note From Ernil".'
  T['Talk to Tsrazami about "Dark Brotherhood" (choose: "You will tell me of the Dark Brotherhood.").'] =
    'Parla con Tsrazami di "Dark Brotherhood" (scegli: "You will tell me of the Dark Brotherhood.").'
  T['Talk to Tul about "aid a poor Argonian" (choose: "I will help you to this place. It is Sterdecan\'s Farm, not too far from here.").'] =
    'Parla con Tul di "aid a poor Argonian" (scegli: "I will help you to this place. It is Sterdecan\'s Farm, not too far from here.").'
  T['Talk to Tul about "aid a poor Argonian".'] = 'Parla con Tul di "aid a poor Argonian".'
  T['Talk to Tul about "the choice I give you" (choose: "I do not wish to interfere.").'] =
    'Parla con Tul di "the choice I give you" (scegli: "I do not wish to interfere.").'
  T['Talk to Tul.'] = 'Parla con Tul.'
  T['Talk to Tuls Valen about "False Incarnate".'] = 'Parla con Tuls Valen di "False Incarnate".'
  T['Talk to Tuls Valen about "Hassour".'] = 'Parla con Tuls Valen di "Hassour".'
  T['Talk to Tuls Valen about "Maar Gan".'] = 'Parla con Tuls Valen di "Maar Gan".'
  T['Talk to Tuls Valen about "compassion" (choose: "No. I had to use it.").'] =
    'Parla con Tuls Valen di "compassion" (scegli: "No. I had to use it.").'
  T['Talk to Tuls Valen about "compassion" (choose: "Yes, I have it right here.").'] =
    'Parla con Tuls Valen di "compassion" (scegli: "Yes, I have it right here.").'
  T['Talk to Tuls Valen about "compassion".'] = 'Parla con Tuls Valen di "compassion".'
  T['Talk to Tuls Valen about "duties".'] = 'Parla con Tuls Valen di "duties".'
  T['Talk to Turedus Talanian about "work" (choose: "I\'ll take the job.").'] =
    'Parla con Turedus Talanian di "work" (scegli: "I\'ll take the job.").'
  T['Talk to Turedus Talanian about "work".'] = 'Parla con Turedus Talanian di "work".'
  T['Talk to Tusamircil about "family crest" (choose: "I\'ll get him to speak to me.").'] =
    'Parla con Tusamircil di "family crest" (scegli: "I\'ll get him to speak to me.").'
  T['Talk to Tusamircil about "family crest" (choose: "I\'ll take it to him.").'] =
    'Parla con Tusamircil di "family crest" (scegli: "I\'ll take it to him.").'
  T['Talk to Tusamircil about "family crest" (choose: "Yes, I suppose I do.").'] =
    'Parla con Tusamircil di "family crest" (scegli: "Yes, I suppose I do.").'
  T['Talk to Tusamircil about "family crest".'] = 'Parla con Tusamircil di "family crest".'
  T['Talk to Tuveso Beleth about "Koal Cave".'] = 'Parla con Tuveso Beleth di "Koal Cave".'
  T['Talk to Tuveso Beleth about "armor repair debts".'] = 'Parla con Tuveso Beleth di "armor repair debts".'
  T['Talk to Uleni Heleran about "Gateway haunting".'] = 'Parla con Uleni Heleran di "Gateway haunting".'
  T["Talk to Ulfgar the Unending (choose: \"Actually, Ulfgar, I came upon this book.  It's called 'Sovngarde, a Reexamination,' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > I'll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.\")."] =
    "Parla con Ulfgar the Unending (scegli: \"Actually, Ulfgar, I came upon this book.  It's called 'Sovngarde, a Reexamination,' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > I'll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.\")."
  T['Talk to Ulfgar the Unending (choose: "I\'ll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.").'] =
    'Parla con Ulfgar the Unending (scegli: "I\'ll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.").'
  T['Talk to Ulfgar the Unending about "barbarian\'s sad tale".'] =
    'Parla con Ulfgar the Unending di "barbarian\'s sad tale".'
  T['Talk to Ulfgar the Unending about "failed in our quest" (choose: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > I\'ll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.").'] =
    'Parla con Ulfgar the Unending di "failed in our quest" (scegli: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > I\'ll help you, Ulfgar.  I will do everything in my power to defeat you in armed combat.").'
  T['Talk to Ulfgar the Unending about "failed in our quest" (choose: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > Sorry, Ulfgar, I can\'t help you.").'] =
    'Parla con Ulfgar the Unending di "failed in our quest" (scegli: "Actually, Ulfgar, I came upon this book.  It\'s called \'Sovngarde -- A Reexamination,\' and seems to offer new theories on how one may enter Sovngarde.  I think it may have the answers you seek. > Sorry, Ulfgar, I can\'t help you.").'
  T['Talk to Ulfgar the Unending about "failed in our quest".'] =
    'Parla con Ulfgar the Unending di "failed in our quest".'
  T['Talk to Ulyne Henim about "fight together".'] = 'Parla con Ulyne Henim di "fight together".'
  T['Talk to Ulyne Henim.'] = 'Parla con Ulyne Henim.'
  T['Talk to Umbra about "die like a warrior" (choose: "I will give you the death you deserve.").'] =
    'Parla con Umbra di "die like a warrior" (scegli: "I will give you the death you deserve.").'
  T['Talk to Umbra about "die like a warrior" (choose: "No, I\'m sorry.").'] =
    'Parla con Umbra di "die like a warrior" (scegli: "No, I\'m sorry.").'
  T['Talk to Umbra about "die like a warrior".'] = 'Parla con Umbra di "die like a warrior".'
  T['Talk to Umbra about "name is unimportant".'] = 'Parla con Umbra di "name is unimportant".'
  T["Talk to Uncle Sweetshare about \"Uncle Sweetshare\" (choose: \"Promise you'll stop poisoning people, and I'll spare your life.  Just give me your white helm and I'll bring it back to Severia Gratius as 'proof' of your death.\")."] =
    "Parla con Uncle Sweetshare di \"Uncle Sweetshare\" (scegli: \"Promise you'll stop poisoning people, and I'll spare your life.  Just give me your white helm and I'll bring it back to Severia Gratius as 'proof' of your death.\")."
  T['Talk to Uncle Sweetshare about "Uncle Sweetshare".'] =
    'Parla con Uncle Sweetshare di "Uncle Sweetshare".'
  T['Talk to Unel Lloran about "grove".'] = 'Parla con Unel Lloran di "grove".'
  T['Talk to Unel Lloran about "roots".'] = 'Parla con Unel Lloran di "roots".'
  T['Talk to Urshamusa Rapli about "dreams and visions" (choose: "I will try and find the white guar.").'] =
    'Parla con Urshamusa Rapli di "dreams and visions" (scegli: "I will try and find the white guar.").'
  T['Talk to Urshamusa Rapli about "dreams and visions" (choose: "I\'m sorry. I cannot help you.").'] =
    'Parla con Urshamusa Rapli di "dreams and visions" (scegli: "I\'m sorry. I cannot help you.").'
  T['Talk to Urshamusa Rapli about "dreams and visions".'] =
    'Parla con Urshamusa Rapli di "dreams and visions".'
  T['Talk to Urshamusa Rapli about "white guar".'] = 'Parla con Urshamusa Rapli di "white guar".'
  T['Talk to Urshamusa Rapli.'] = 'Parla con Urshamusa Rapli.'
  T['Talk to Urven Davor about "filthy lizard".'] = 'Parla con Urven Davor di "filthy lizard".'
  T['Talk to Uryn Maren about "distract the guard".'] = 'Parla con Uryn Maren di "distract the guard".'
  T['Talk to Uryn Maren about "explanation".'] = 'Parla con Uryn Maren di "explanation".'
  T['Talk to Uryn Maren.'] = 'Parla con Uryn Maren.'
  T['Talk to Uryne Nirith about "murderer\'s description".'] =
    'Parla con Uryne Nirith di "murderer\'s description".'
  T['Talk to Uupse Fyr about "corprus victims".'] = 'Parla con Uupse Fyr di "corprus victims".'
  T['Talk to Uvoo Llaren about "Assantus Hansar".'] = 'Parla con Uvoo Llaren di "Assantus Hansar".'
  T['Talk to Uvoo Llaren about "Cleaver of St. Felms".'] = 'Parla con Uvoo Llaren di "Cleaver of St. Felms".'
  T['Talk to Uvoo Llaren about "Crosier of St. Llothis".'] =
    'Parla con Uvoo Llaren di "Crosier of St. Llothis".'
  T['Talk to Uvoo Llaren about "Lost Kogoruhn".'] = 'Parla con Uvoo Llaren di "Lost Kogoruhn".'
  T['Talk to Uvoo Llaren about "food and drink".'] = 'Parla con Uvoo Llaren di "food and drink".'
  T['Talk to Vanjirra about "business partner".'] = 'Parla con Vanjirra di "business partner".'
  T['Talk to Vanjirra about "reward".'] = 'Parla con Vanjirra di "reward".'
  T['Talk to Varona Nelas about "maiden\'s token".'] = 'Parla con Varona Nelas di "maiden\'s token".'
  T['Talk to Varus Vantinius about "Chrysamere" (choose: "Give him Chrysamere.").'] =
    'Parla con Varus Vantinius di "Chrysamere" (scegli: "Give him Chrysamere.").'
  T['Talk to Varus Vantinius about "Chrysamere".'] = 'Parla con Varus Vantinius di "Chrysamere".'
  T['Talk to Varus Vantinius about "Lord\'s Mail".'] = 'Parla con Varus Vantinius di "Lord\'s Mail".'
  T['Talk to Varvur Sarethi about "ash statue".'] = 'Parla con Varvur Sarethi di "ash statue".'
  T['Talk to Varvur Sarethi about "travel together" (choose: "Follow me").'] =
    'Parla con Varvur Sarethi di "travel together" (scegli: "Follow me").'
  T['Talk to Velanda Omani about "Hlaalu Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Velanda Omani di "Hlaalu Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Velanda Omani about "Hlaalu Hortator".'] = 'Parla con Velanda Omani di "Hlaalu Hortator".'
  T['Talk to Velanda Omani about "Vassir Didanat Mine" (choose: "Tell the location of Vassir-Didanat.").'] =
    'Parla con Velanda Omani di "Vassir Didanat Mine" (scegli: "Tell the location of Vassir-Didanat.").'
  T['Talk to Velanda Omani about "forged land deed".'] = 'Parla con Velanda Omani di "forged land deed".'
  T['Talk to Velfred the Outlaw about "respect House Hlaalu".'] =
    'Parla con Velfred the Outlaw di "respect House Hlaalu".'
  T['Talk to Venasa Sarano about "Robot Arena".'] = 'Parla con Venasa Sarano di "Robot Arena".'
  T['Talk to Viatrix Petilia about "escort" (choose: "I don\'t have the time to take you there.").'] =
    'Parla con Viatrix Petilia di "escort" (scegli: "I don\'t have the time to take you there.").'
  T['Talk to Viatrix Petilia about "escort" (choose: "I will escort you there if I must.").'] =
    'Parla con Viatrix Petilia di "escort" (scegli: "I will escort you there if I must.").'
  T['Talk to Viatrix Petilia about "escort".'] = 'Parla con Viatrix Petilia di "escort".'
  T['Talk to Viatrix Petilia.'] = 'Parla con Viatrix Petilia.'
  T['Talk to Vireveri Darethran about "Sixth House".'] = 'Parla con Vireveri Darethran di "Sixth House".'
  T['Talk to Vistha-Kai.'] = 'Parla con Vistha-Kai.'
  T['Talk to Vivec about "business" (choose: "Continue > Maybe... it depends...").'] =
    'Parla con Vivec di "business" (scegli: "Continue > Maybe... it depends...").'
  T['Talk to Vivec about "business" (choose: "Continue > No, I refuse Wraithguard").'] =
    'Parla con Vivec di "business" (scegli: "Continue > No, I refuse Wraithguard").'
  T['Talk to Vivec about "business" (choose: "Continue > Yes, I accept Wraithguard > Maybe... it depends...").'] =
    'Parla con Vivec di "business" (scegli: "Continue > Yes, I accept Wraithguard > Maybe... it depends...").'
  T['Talk to Vivec about "business" (choose: "Continue > Yes, I accept Wraithguard > No, I shall not swear").'] =
    'Parla con Vivec di "business" (scegli: "Continue > Yes, I accept Wraithguard > No, I shall not swear").'
  T['Talk to Vivec about "business" (choose: "Continue > Yes, I accept Wraithguard > Yes, I so swear > Continue").'] =
    'Parla con Vivec di "business" (scegli: "Continue > Yes, I accept Wraithguard > Yes, I so swear > Continue").'
  T['Talk to Vivec about "business" (choose: "Maybe... it depends...").'] =
    'Parla con Vivec di "business" (scegli: "Maybe... it depends...").'
  T['Talk to Vivec about "business" (choose: "Yes, I accept Wraithguard > Maybe... it depends...").'] =
    'Parla con Vivec di "business" (scegli: "Yes, I accept Wraithguard > Maybe... it depends...").'
  T['Talk to Vivec about "business" (choose: "Yes, I accept Wraithguard > No, I shall not swear").'] =
    'Parla con Vivec di "business" (scegli: "Yes, I accept Wraithguard > No, I shall not swear").'
  T['Talk to Vivec about "business" (choose: "Yes, I accept Wraithguard > Yes, I so swear > Continue").'] =
    'Parla con Vivec di "business" (scegli: "Yes, I accept Wraithguard > Yes, I so swear > Continue").'
  T['Talk to Vivec about "business" (choose: "Yes, I so swear > Continue").'] =
    'Parla con Vivec di "business" (scegli: "Yes, I so swear > Continue").'
  T['Talk to Vivec about "defeat Dagoth Ur" (choose: "Continue").'] =
    'Parla con Vivec di "defeat Dagoth Ur" (scegli: "Continue").'
  T['Talk to Vivyne Andrano about "Sixth House".'] = 'Parla con Vivyne Andrano di "Sixth House".'
  T['Talk to Volrina Quarra about "Brood of Lord Irarak".'] =
    'Parla con Volrina Quarra di "Brood of Lord Irarak".'
  T['Talk to Volrina Quarra about "Lord Irarak".'] = 'Parla con Volrina Quarra di "Lord Irarak".'
  T['Talk to Volrina Quarra about "raw materials" (choose: "I will do as you ask.").'] =
    'Parla con Volrina Quarra di "raw materials" (scegli: "I will do as you ask.").'
  T['Talk to Volrina Quarra about "raw materials" (choose: "No, I have no interest in this.").'] =
    'Parla con Volrina Quarra di "raw materials" (scegli: "No, I have no interest in this.").'
  T['Talk to Volrina Quarra about "raw materials".'] = 'Parla con Volrina Quarra di "raw materials".'
  T['Talk to Volrina Quarra about "use to me" (choose: "I have no interest in this.").'] =
    'Parla con Volrina Quarra di "use to me" (scegli: "I have no interest in this.").'
  T['Talk to Volrina Quarra about "use to me" (choose: "I will kill him.").'] =
    'Parla con Volrina Quarra di "use to me" (scegli: "I will kill him.").'
  T['Talk to Volrina Quarra about "use to me".'] = 'Parla con Volrina Quarra di "use to me".'
  T['Talk to Vorar Helas about "Relam Arinith".'] = 'Parla con Vorar Helas di "Relam Arinith".'
  T['Talk to Vorar Helas about "Vorar\'s moon sugar".'] = 'Parla con Vorar Helas di "Vorar\'s moon sugar".'
  T['Talk to Widow Vabdas about "husband was murdered".'] =
    'Parla con Widow Vabdas di "husband was murdered".'
  T['Talk to Widow Vabdas about "land deed".'] = 'Parla con Widow Vabdas di "land deed".'
  T['Talk to Yagak gro-Gluk about "forge the blade".'] = 'Parla con Yagak gro-Gluk di "forge the blade".'
  T['Talk to Yagak gro-Gluk about "talk to a Dwemer".'] = 'Parla con Yagak gro-Gluk di "talk to a Dwemer".'
  T['Talk to Yagrum Bagarn about "Dwemer boots".'] = 'Parla con Yagrum Bagarn di "Dwemer boots".'
  T['Talk to Yagrum Bagarn about "Egg of Time".'] = 'Parla con Yagrum Bagarn di "Egg of Time".'
  T['Talk to Yagrum Bagarn about "Kagrenac\'s Journals".'] =
    'Parla con Yagrum Bagarn di "Kagrenac\'s Journals".'
  T['Talk to Yagrum Bagarn about "Kagrenac\'s Planbook".'] =
    'Parla con Yagrum Bagarn di "Kagrenac\'s Planbook".'
  T['Talk to Yagrum Bagarn about "mythopoeic enchantments".'] =
    'Parla con Yagrum Bagarn di "mythopoeic enchantments".'
  T['Talk to Yak gro-Skandar about "alms for the poor".'] =
    'Parla con Yak gro-Skandar di "alms for the poor".'
  T['Talk to Yenammu about "Nerevarine".'] = 'Parla con Yenammu di "Nerevarine".'
  T['Talk to Ygfa about "Beluelle\'s silver bowl".'] = 'Parla con Ygfa di "Beluelle\'s silver bowl".'
  T['Talk to Ygfa about "join the Imperial Cult" (choose: "Join the Imperial Cult.").'] =
    'Parla con Ygfa di "join the Imperial Cult" (scegli: "Join the Imperial Cult.").'
  T['Talk to Yngling Half-Troll about "Hlaalu Hortator" (choose: "Tell your story and ask to be confirmed as Hortator.").'] =
    'Parla con Yngling Half-Troll di "Hlaalu Hortator" (scegli: "Tell your story and ask to be confirmed as Hortator.").'
  T['Talk to Yngling Half-Troll about "Hlaalu Hortator".'] =
    'Parla con Yngling Half-Troll di "Hlaalu Hortator".'
  T['Talk to Zaba about "trade goods wanted".'] = 'Parla con Zaba di "trade goods wanted".'
  T['Talk to Zabamund about "Nerevarine prophecies" (choose: "Boast of my worthy deeds, and demand the right to speak to Sul-Matuul").'] =
    'Parla con Zabamund di "Nerevarine prophecies" (scegli: "Boast of my worthy deeds, and demand the right to speak to Sul-Matuul").'
  T['Talk to Zabamund about "Nerevarine prophecies" (choose: "Offer to fight a duel to the death for the right to speak to Sul-Matuul").'] =
    'Parla con Zabamund di "Nerevarine prophecies" (scegli: "Offer to fight a duel to the death for the right to speak to Sul-Matuul").'
  T['Talk to Zabamund about "Nerevarine prophecies" (choose: "Tell all I have learned of the Sixth House and the Nerevarine, and ask humbly to speak to Sul-Matuul").'] =
    'Parla con Zabamund di "Nerevarine prophecies" (scegli: "Tell all I have learned of the Sixth House and the Nerevarine, and ask humbly to speak to Sul-Matuul").'
  T['Talk to Zennammu about "Jocien Ancois".'] = 'Parla con Zennammu di "Jocien Ancois".'
  T['Talk to Zeno Faustus about "weapons being smuggled".'] =
    'Parla con Zeno Faustus di "weapons being smuggled".'
  T['Talk to a Bookseller (nearest) about "Fire and Faith".'] =
    'Parla con un libraio (il più vicino) di "Fire and Faith".'
  T['Talk to a Buoyant Armiger about "armor repair debts".'] =
    'Parla con un Armigero Galleggiante di "armor repair debts".'
  T['Talk to a Enchanter Service about "Conjuration expert".'] =
    'Parla con un incantatore di "Conjuration expert".'
  T['Talk to a Guard (nearest) about "Antonius Nuncius".'] =
    'Parla con un Guard (il più vicino) di "Antonius Nuncius".'
  T['Talk to a Guard (nearest) about "booze".'] = 'Parla con un Guard (il più vicino) di "booze".'
  T['Talk to a Guard (nearest) about "dry fort".'] = 'Parla con un Guard (il più vicino) di "dry fort".'
  T['Talk to a Guard (nearest).'] = 'Parla con un Guard (il più vicino).'
  T['Talk to a Guard about "Dark Brotherhood".'] = 'Parla con una guardia di "Dark Brotherhood".'
  T['Talk to a Guard.'] = 'Parla con una guardia.'
  T['Talk to a High Elf (nearest) about "Caryarel".'] =
    'Parla con un Alto Elfo (il più vicino) di "Caryarel".'
  T['Talk to a Imperial (nearest) about "latest rumors".'] =
    'Parla con un Imperiale (il più vicino) di "latest rumors".'
  T['Talk to a Savant (nearest) about "Boots of the Apostle".'] =
    'Parla con un Sapiente (il più vicino) di "Boots of the Apostle".'
  T['Talk to a Savant (nearest) about "Morrowind history".'] =
    'Parla con un Sapiente (il più vicino) di "Morrowind history".'
  T['Talk to a Savant (nearest) about "Nalvilie Saren".'] =
    'Parla con un Sapiente (il più vicino) di "Nalvilie Saren".'
  T['Talk to a Savant Service (nearest) about "Boots of the Apostle".'] =
    'Parla con un Sapiente di servizio (il più vicino) di "Boots of the Apostle".'
  T['Talk to a Savant Service (nearest) about "Ring of the Wind".'] =
    'Parla con un Sapiente di servizio (il più vicino) di "Ring of the Wind".'
  T['Talk to a Scout (nearest) about "Boots of the Apostle".'] =
    'Parla con un esploratore (il più vicino) di "Boots of the Apostle".'
  T['Talk to a Scout (nearest) about "Ring of the Wind".'] =
    'Parla con un esploratore (il più vicino) di "Ring of the Wind".'
  T['Talk to a Scout about "Sargon".'] = 'Parla con un esploratore di "Sargon".'
  T['Talk to a Scout about "Urshilaku camp".'] = 'Parla con un esploratore di "Urshilaku camp".'
  T['Talk to a Slave (nearest) about "smuggling raw ebony".'] =
    'Parla con uno schiavo (il più vicino) di "smuggling raw ebony".'
  T['Talk to a member of Ashlanders (nearest) about "Attack on guar hide trader".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "Attack on guar hide trader".'
  T['Talk to a member of Ashlanders (nearest) about "Nerevarine prophecies" (choose: "Say I fulfill the Nerevarine prophecies, and wish to speak to Sul-Matuul and Nibani Maesa.").'] =
    'Parla con un membro degli Ashlander (il più vicino) di "Nerevarine prophecies" (scegli: "Say I fulfill the Nerevarine prophecies, and wish to speak to Sul-Matuul and Nibani Maesa.").'
  T['Talk to a member of Ashlanders (nearest) about "attack on a guar hide trader".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "attack on a guar hide trader".'
  T['Talk to a member of Ashlanders (nearest) about "ebony trade".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "ebony trade".'
  T['Talk to a member of Ashlanders (nearest) about "eye of the needle".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "eye of the needle".'
  T['Talk to a member of Ashlanders (nearest) about "mouth of the cave".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "mouth of the cave".'
  T['Talk to a member of Ashlanders (nearest) about "skin of the pearl".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "skin of the pearl".'
  T['Talk to a member of Ashlanders (nearest) about "teeth of the wind".'] =
    'Parla con un membro degli Ashlander (il più vicino) di "teeth of the wind".'
  T['Talk to a member of Blades (nearest) about "rules".'] =
    'Parla con un membro delle Lame (il più vicino) di "rules".'
  T['Talk to a member of East Empire Company (nearest) about "roots".'] =
    'Parla con un membro della Compagnia dell\'Impero Orientale (il più vicino) di "roots".'
  T['Talk to a member of Fighters Guild (nearest) about "rules".'] =
    'Parla con un membro della Gilda dei Guerrieri (il più vicino) di "rules".'
  T['Talk to a member of Great House Hlaalu (nearest) about "Hlaalu councilors".'] =
    'Parla con un membro della Grande Casata Hlaalu (il più vicino) di "Hlaalu councilors".'
  T['Talk to a member of Great House Hlaalu (nearest) about "rules".'] =
    'Parla con un membro della Grande Casata Hlaalu (il più vicino) di "rules".'
  T['Talk to a member of Great House Redoran (nearest) about "Redoran councilors".'] =
    'Parla con un membro della Grande Casata Redoran (il più vicino) di "Redoran councilors".'
  T['Talk to a member of Great House Redoran (nearest) about "rules".'] =
    'Parla con un membro della Grande Casata Redoran (il più vicino) di "rules".'
  T['Talk to a member of Great House Telvanni (nearest) about "Telvanni councilors".'] =
    'Parla con un membro della Grande Casata Telvanni (il più vicino) di "Telvanni councilors".'
  T['Talk to a member of Great House Telvanni (nearest) about "rules".'] =
    'Parla con un membro della Grande Casata Telvanni (il più vicino) di "rules".'
  T['Talk to a member of Imperial Cult (nearest) about "join the Imperial Cult".'] =
    'Parla con un membro del Culto Imperiale (il più vicino) di "join the Imperial Cult".'
  T['Talk to a member of Imperial Legion (nearest) about "rules".'] =
    'Parla con un membro della Legione Imperiale (il più vicino) di "rules".'
  T['Talk to a member of Imperial Legion (nearest) about "weapons being smuggled".'] =
    'Parla con un membro della Legione Imperiale (il più vicino) di "weapons being smuggled".'
  T['Talk to a member of Mages Guild (nearest) about "Advancement".'] =
    'Parla con un membro della Gilda dei Maghi (il più vicino) di "Advancement".'
  T['Talk to a member of Mages Guild (nearest) about "Wizard\'s Staff".'] =
    'Parla con un membro della Gilda dei Maghi (il più vicino) di "Wizard\'s Staff".'
  T['Talk to a member of Mages Guild (nearest) about "rules".'] =
    'Parla con un membro della Gilda dei Maghi (il più vicino) di "rules".'
  T['Talk to a member of Morag Tong (nearest) about "Baladas".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Baladas".'
  T['Talk to a member of Morag Tong (nearest) about "Brilnosu Llarys".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Brilnosu Llarys".'
  T['Talk to a member of Morag Tong (nearest) about "Dram Bero".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Dram Bero".'
  T['Talk to a member of Morag Tong (nearest) about "Ethal Seloth".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Ethal Seloth".'
  T['Talk to a member of Morag Tong (nearest) about "Galasa Uvayn".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Galasa Uvayn".'
  T['Talk to a member of Morag Tong (nearest) about "Guril Retheran".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Guril Retheran".'
  T['Talk to a member of Morag Tong (nearest) about "Idroso Vendu".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Idroso Vendu".'
  T['Talk to a member of Morag Tong (nearest) about "Ienith".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Ienith".'
  T['Talk to a member of Morag Tong (nearest) about "Larrius Varro".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Larrius Varro".'
  T['Talk to a member of Morag Tong (nearest) about "Mathyn Bemis".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Mathyn Bemis".'
  T['Talk to a member of Morag Tong (nearest) about "Mavon Drenim".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Mavon Drenim".'
  T['Talk to a member of Morag Tong (nearest) about "Mistress Therana".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Mistress Therana".'
  T['Talk to a member of Morag Tong (nearest) about "Odaishah Yasalmibaal".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Odaishah Yasalmibaal".'
  T['Talk to a member of Morag Tong (nearest) about "Sarayn Sadus".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Sarayn Sadus".'
  T['Talk to a member of Morag Tong (nearest) about "Tirer Belvayn".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Tirer Belvayn".'
  T['Talk to a member of Morag Tong (nearest) about "Toris Saren".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "Toris Saren".'
  T['Talk to a member of Morag Tong (nearest) about "rules".'] =
    'Parla con un membro della Morag Tong (il più vicino) di "rules".'
  T['Talk to a member of Royal Guard (nearest) about "Dark Brotherhood".'] =
    'Parla con un membro di Royal Guard (il più vicino) di "Dark Brotherhood".'
  T['Talk to a member of Skaal (nearest) about "Engar Ice-Mane".'] =
    'Parla con un membro degli Skaal (il più vicino) di "Engar Ice-Mane".'
  T['Talk to a member of Skaal (nearest) about "latest rumors".'] =
    'Parla con un membro degli Skaal (il più vicino) di "latest rumors".'
  T['Talk to a member of Skaal (nearest).'] = 'Parla con un membro degli Skaal (il più vicino).'
  T['Talk to a member of Temple (nearest) about "rules".'] =
    'Parla con un membro del Tempio (il più vicino) di "rules".'
  T['Talk to a member of Temple (nearest) about "who are you" (choose: "No, I\'m here to loot this shrine.").'] =
    'Parla con un membro del Tempio (il più vicino) di "who are you" (scegli: "No, I\'m here to loot this shrine.").'
  T['Talk to a member of Temple.'] = 'Parla con un membro del Tempio.'
  T['Talk to a member of Thieves Guild (nearest) about "Camonna Tong".'] =
    'Parla con un membro della Gilda dei Ladri (il più vicino) di "Camonna Tong".'
  T['Talk to a member of Thieves Guild (nearest) about "bad people".'] =
    'Parla con un membro della Gilda dei Ladri (il più vicino) di "bad people".'
  T['Talk to a member of Thieves Guild (nearest) about "rules".'] =
    'Parla con un membro della Gilda dei Ladri (il più vicino) di "rules".'
  T['Talk to an NPC about "Solstheim".'] = 'Parla con un PNG di "Solstheim".'
  T['Talk to an NPC about "latest rumors".'] = 'Parla con un PNG di "latest rumors".'
  T['Talk to an NPC.'] = 'Parla con un PNG.'
  T["Talk to each of Toralf's five men and hand over their armor and weapons (everyone but Toralf)."] =
    'Parla con ciascuno dei cinque uomini di Toralf e consegna loro armature e armi (a tutti tranne Toralf).'
  T['Talk to someone in Ahemmusa Camp (nearest) about "Rels Tenim".'] =
    'Parla con qualcuno all\'Ahemmusa Camp (il più vicino) di "Rels Tenim".'
  T['Talk to someone in Ahemmusa Camp (nearest) about "guar hide shipment".'] =
    'Parla con qualcuno all\'Ahemmusa Camp (il più vicino) di "guar hide shipment".'
  T['Talk to someone in Ald-Ruhn (nearest) about "little secret".'] =
    'Parla con qualcuno a Ald-Ruhn (il più vicino) di "little secret".'
  T['Talk to someone in Ald-Ruhn, Guild Of Mages (nearest) about "latest rumors".'] =
    'Parla con qualcuno ad Ald-Ruhn, Guild Of Mages (il più vicino) di "latest rumors".'
  T['Talk to someone in Ald-Ruhn, Guild Of Mages (nearest) about "vampire hunter".'] =
    'Parla con qualcuno ad Ald-Ruhn, Guild Of Mages (il più vicino) di "vampire hunter".'
  T['Talk to someone in Balmora (nearest) about "Altmer".'] =
    'Parla con qualcuno a Balmora (il più vicino) di "Altmer".'
  T['Talk to someone in Balmora (nearest) about "Ralen Hlaalo".'] =
    'Parla con qualcuno a Balmora (il più vicino) di "Ralen Hlaalo".'
  T['Talk to someone in Balmora (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Balmora (il più vicino) di "latest rumors".'
  T['Talk to someone in Balmora (nearest) about "little secret".'] =
    'Parla con qualcuno a Balmora (il più vicino) di "little secret".'
  T['Talk to someone in Balmora (nearest) about "murderer\'s description".'] =
    'Parla con qualcuno a Balmora (il più vicino) di "murderer\'s description".'
  T['Talk to someone in Balmora about "murderer\'s description".'] =
    'Parla con qualcuno a Balmora di "murderer\'s description".'
  T['Talk to someone in Balmora, South Wall Cornerclub (nearest) about "Caius Cosades".'] =
    'Parla con qualcuno a Balmora, South Wall Cornerclub (il più vicino) di "Caius Cosades".'
  T['Talk to someone in Caldera (nearest) about "bounty".'] =
    'Parla con qualcuno a Caldera (il più vicino) di "bounty".'
  T['Talk to someone in Dagon Fel (nearest) about "mad hermit".'] =
    'Parla con qualcuno a Dagon Fel (il più vicino) di "mad hermit".'
  T['Talk to someone in Ebonheart about "Caryarel".'] = 'Parla con qualcuno a Ebonheart di "Caryarel".'
  T['Talk to someone in Erabenimsun Camp (nearest) about "guar hide shipment".'] =
    'Parla con qualcuno all\'Erabenimsun Camp (il più vicino) di "guar hide shipment".'
  T['Talk to someone in Gnaar Mok (nearest) about "Farvyn Oreyn".'] =
    'Parla con qualcuno a Gnaar Mok (il più vicino) di "Farvyn Oreyn".'
  T['Talk to someone in Gnaar Mok (nearest) about "bounty".'] =
    'Parla con qualcuno a Gnaar Mok (il più vicino) di "bounty".'
  T['Talk to someone in Gnisis (nearest) about "Lord Irarak".'] =
    'Parla con qualcuno a Gnisis (il più vicino) di "Lord Irarak".'
  T['Talk to someone in Gnisis (nearest) about "ancestral burial tombs".'] =
    'Parla con qualcuno a Gnisis (il più vicino) di "ancestral burial tombs".'
  T['Talk to someone in Gnisis (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Gnisis (il più vicino) di "latest rumors".'
  T['Talk to someone in Mournhold about "King Llethan\'s death".'] =
    'Parla con qualcuno a Mournhold di "King Llethan\'s death".'
  T['Talk to someone in Mournhold, Great Bazaar (nearest) about "King Llethan\'s death".'] =
    'Parla con qualcuno a Mournhold, Great Bazaar (il più vicino) di "King Llethan\'s death".'
  T['Talk to someone in Sadrith Mora (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Sadrith Mora (il più vicino) di "latest rumors".'
  T['Talk to someone in Sadrith Mora (nearest) about "little advice".'] =
    'Parla con qualcuno a Sadrith Mora (il più vicino) di "little advice".'
  T['Talk to someone in Sadrith Mora, Wolverine Hall about "Uleni Heleran".'] =
    'Parla con qualcuno a Sadrith Mora, Wolverine Hall di "Uleni Heleran".'
  T['Talk to someone in Seyda Neen (nearest) about "murder of Processus Vitellius".'] =
    'Parla con qualcuno a Seyda Neen (il più vicino) di "murder of Processus Vitellius".'
  T['Talk to someone in Solstheim, Thirsk (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Solstheim, Thirsk (il più vicino) di "latest rumors".'
  T['Talk to someone in Suran (nearest) about "Haj-Ei".'] =
    'Parla con qualcuno a Suran (il più vicino) di "Haj-Ei".'
  T['Talk to someone in Urshilaku Camp (nearest) about "guar hide shipment".'] =
    'Parla con qualcuno all\'Urshilaku Camp (il più vicino) di "guar hide shipment".'
  T['Talk to someone in Vivec (nearest) about "Farvyn Oreyn".'] =
    'Parla con qualcuno a Vivec (il più vicino) di "Farvyn Oreyn".'
  T['Talk to someone in Vivec (nearest) about "Oreyn Bearclaw".'] =
    'Parla con qualcuno a Vivec (il più vicino) di "Oreyn Bearclaw".'
  T['Talk to someone in Vivec (nearest) about "theater troupe".'] =
    'Parla con qualcuno a Vivec (il più vicino) di "theater troupe".'
  T['Talk to someone in Vivec, Black Shalk Cornerclub (nearest) about "woman with a dagger".'] =
    'Parla con qualcuno a Vivec, Black Shalk Cornerclub (il più vicino) di "woman with a dagger".'
  T['Talk to someone in Vivec, Guild Of Fighters (nearest) about "woman with a dagger".'] =
    'Parla con qualcuno a Vivec, Guild Of Fighters (il più vicino) di "woman with a dagger".'
  T['Talk to someone in Vivec, Guild Of Mages (nearest) about "Mossanon".'] =
    'Parla con qualcuno a Vivec, Guild Of Mages (il più vicino) di "Mossanon".'
  T['Talk to someone in Vivec, Guild Of Mages (nearest) about "woman with a dagger".'] =
    'Parla con qualcuno a Vivec, Guild Of Mages (il più vicino) di "woman with a dagger".'
  T['Talk to someone in Vivec, St. Olms (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Vivec, St. Olms (il più vicino) di "latest rumors".'
  T['Talk to someone in Vivec, Telvanni (nearest) about "latest rumors".'] =
    'Parla con qualcuno a Vivec, Telvanni (il più vicino) di "latest rumors".'
  T['Talk to someone in Zainab Camp (nearest) about "guar hide shipment".'] =
    'Parla con qualcuno allo Zainab Camp (il più vicino) di "guar hide shipment".'
  T['Talk to the wounded bear and pull the riekling arrow from its neck.'] =
    "Parla con l'orso ferito ed estrai la freccia dei riekling dal suo collo."
  T['Tell Aeta Wave-Breaker you will recover her jewels.'] =
    "Di' a Aeta Wave-Breaker che recupererai i suoi gioielli."
  T['Tell Ajira the gem is in the desk.'] = "Di' a Ajira che la gemma è nella scrivania."
  T['Tell Audenian Valius you will clear out his rats.'] =
    "Di' a Audenian Valius che ripulirai la casa dai suoi ratti."
  T["Tell Balen Andrano you will place the bone in Jeanne's shop."] =
    "Di' a Balen Andrano che metterai l'osso nel negozio di Jeanne."
  T['Tell Dondos Driler the bandits are dead.'] = "Di' a Dondos Driler che i banditi sono morti."
  T['Tell Drulene Falen the bandits are dead.'] = "Di' a Drulene Falen che i banditi sono morti."
  T['Tell Drulene Falen the mudcrabs are dead.'] = "Di' a Drulene Falen che i granchi del fango sono morti."
  T['Tell Falanu Indaren you will look for her husband.'] = "Di' a Falanu Indaren che cercherai suo marito."
  T['Tell Faves Andas that Brerama Selas is dead.'] = "Di' a Faves Andas che Brerama Selas è morta."
  T['Tell Fons Beren about Marena and arrange the meeting.'] =
    "Parla a Fons Beren di Marena e organizza l'incontro."
  T['Tell Geilir you will rescue Oddfrid from Kolbjorn Barrow.'] =
    "Di' a Geilir che salverai Oddfrid dal Kolbjorn Barrow."
  T['Tell Gentleman Jim Stacey it is done.'] = "Di' a Gentleman Jim Stacey che è fatta."
  T['Tell Geon Auline you will get the Droth Dagger for him.'] =
    "Di' a Geon Auline che gli procurerai Droth Dagger."
  T['Tell Gindrala Hleran the strange man is gone.'] = "Di' a Gindrala Hleran che strange man non c'è più."
  T['Tell Goval Ralen about Marena and arrange the meeting.'] =
    "Parla a Goval Ralen di Marena e organizza l'incontro."
  T['Tell Ingmar you will help him against the Valbrandr draugr.'] =
    "Di' a Ingmar che lo aiuterai contro Valbrandr draugr."
  T['Tell Jeanne the haunting is over.'] = "Di' a Jeanne che l'infestazione è finita."
  T['Tell Kolfinna you will get her wergild from Sigvatr the Strong.'] =
    "Di' a Kolfinna che le recupererai wergild da Sigvatr il Forte."
  T['Tell Mastrius you will help him escape.'] = "Di' a Mastrius che lo aiuterai a fuggire."
  T['Tell Milyn Faram that Remasa is dead.'] = "Di' a Milyn Faram che Remasa è morta."
  T['Tell Sunel Hlas about Marena and arrange the meeting.'] =
    "Parla a Sunel Hlas di Marena e organizza l'incontro."
  T['Tell Taros Dral in the Vivec arena hideout that Balyn is dead.'] =
    "Di' a Taros Dral nel nascondiglio dell'arena di Vivec che Balyn è morto."
  T['Tell Tharsten Heart-Fang your verdict for Rigmor Halfhand: exile or feed him to the wolves.'] =
    'Comunica a Tharsten Heart-Fang il tuo verdetto su Rigmor Halfhand: esilio o darlo in pasto ai lupi.'
  T['Tell Tienius Delitian you will deal with the conspirators.'] =
    "Di' a Tienius Delitian che ti occuperai dei cospiratori."
  T['Tell Varvur Sarethi (Sarethi Guard Quarters) to speak with Lloros Sarano.'] =
    "Di' a Varvur Sarethi (alloggi delle guardie Sarethi) di parlare con Lloros Sarano."
  T['Tell Viras Guls (hetman at your stronghold) that women are coming: ask about "need wives".'] =
    'Di\' a Viras Guls (il capomastro della tua roccaforte) che stanno arrivando delle donne: chiedi di "need wives".'
  T['Try to leave the dome; Almalexia will confront you.'] =
    'Prova a lasciare la cupola; Almalexia ti affronterà.'
  T['Try to talk Sanvyn Llethri out of it (Llethri Manor bedrooms).'] =
    'Prova a dissuadere Sanvyn Llethri (camere da letto di Villa Llethri).'
  T['Tyermaillin (Balmora) gives an alembic to low-level Blades members.'] =
    'Tyermaillin (Balmora) dà un alambicco ai membri delle Lame di basso livello.'
  T['UESP Rescue Madura Seran: persuade Abassel (disposition 60+) and pay the 500 gold ransom in his yurt, Aidanat camp south of Ald Velothi.'] =
    "UESP Salva Madura Seran: persuadi Abassel (disposizione 60+) e paga il riscatto di 500 d'oro nella sua yurta, accampamento Aidanat a sud di Ald Velothi."
  T["Use Lassnr's well key, follow the tunnel into Rimhull and find Tymvaul."] =
    'Usa la chiave del pozzo di Lassnr, segui il tunnel fino a Rimhull e trova Tymvaul.'
  T['Visit Arnsa Thendas at Thendas Manor and talk your way into the dagger (or buy or steal it).'] =
    'Visita Arnsa Thendas a Villa Thendas e convincilo a cederti il pugnale (o compralo o rubalo).'
  T["Visit Geilir the Mumbling in his hut south of Thormoor's Watch and ask about his only friend."] =
    "Visita Geilir the Mumbling nella sua capanna a sud di Thormoor's Watch e chiedigli del suo unico amico."
  T['Visit the Skaal standing stones.'] = 'Visita le pietre erette degli Skaal.'
  T['Wait a day (rest) after giving Almalexia the Mazed Band, then talk to anyone in Mournhold; creatures attack the Plaza Brindisi Dorom.'] =
    "Attendi un giorno (riposa) dopo aver dato l'Anello Labirintico ad Almalexia, poi parla con chiunque a Mournhold; delle creature attaccano la Plaza Brindisi Dorom."
  T['Wait a day, then return to the throne room and talk to Helseth.'] =
    'Attendi un giorno, poi torna nella sala del trono e parla con Helseth.'
  T['Wait a day.'] = 'Attendi un giorno.'
  T["Wait a few days (rest or travel) for the Factor's Estate to be built."] =
    'Attendi qualche giorno (riposa o viaggia) che venga costruita la Tenuta del Fattore.'
  T['Wait about 2 days (rest or travel).'] = 'Attendi circa 2 giorni (riposa o viaggia).'
  T['Wait about 3 days (rest or travel).'] = 'Attendi circa 3 giorni (riposa o viaggia).'
  T['Wait about 4 days (rest or travel).'] = 'Attendi circa 4 giorni (riposa o viaggia).'
  T["Wait about 6 days (rest or travel) while the second phase is built; Galsa Gindu's builders finish it."] =
    'Attendi circa 6 giorni (riposa o viaggia) mentre viene costruita la seconda fase; la finiscono i costruttori di Galsa Gindu.'
  T['Wait about 6 days (rest or travel).'] = 'Attendi circa 6 giorni (riposa o viaggia).'
  T['Wait about 6 days (rest or travel, not in the building site) while the first phase is built.'] =
    'Attendi circa 6 giorni (riposa o viaggia, non nel cantiere) mentre viene costruita la prima fase.'
  T['Wait about 6 days (rest or travel, not in the building site) while the second phase is built.'] =
    'Attendi circa 6 giorni (riposa o viaggia, non nel cantiere) mentre viene costruita la seconda fase.'
  T['Wait about three weeks (rest or travel; stay out of Caldera and Khartag Point), then talk to Duma gro-Lag at the building site.'] =
    'Attendi circa tre settimane (riposa o viaggia; stai lontano da Caldera e Khartag Point), poi parla con Duma gro-Lag al cantiere.'
  T["Wait hidden in Barenziah's chambers until about 9 pm the next evening; three assassins will appear."] =
    'Attendi nascosto nelle stanze di Barenziah fino alle 21 circa della sera dopo; compariranno tre assassini.'
  T['Wait two days, then return to the Temple Courtyard and kill the hostile Gaenor.'] =
    'Attendi due giorni, poi torna nel cortile del Tempio e uccidi Gaenor, ora ostile.'
  T['Wear the Gah-Julan helm, then ask Neminda in Ald\'ruhn about "Orphan of Arnesia" to get the coded orders.'] =
    'Indossa l\'elmo di Gah-Julan, poi chiedi a Neminda ad Ald\'ruhn di "Orphan of Arnesia" per avere gli ordini cifrati.'
  T['Win over at least three Redoran councillors (Athyn Sarethi, Brara Morvayn, Miner Arobar, Garisa Llethri, Hlaren Ramoran) for revoking the Mages Guild monopoly.'] =
    'Convinci almeno tre consiglieri Redoran (Athyn Sarethi, Brara Morvayn, Miner Arobar, Garisa Llethri, Hlaren Ramoran) a revocare il monopolio della Gilda dei Maghi.'
  T['Win over two more Redoran councillors (not Bolvyn Venim).'] =
    'Convinci altri due consiglieri Redoran (non Bolvyn Venim).'
  T['With 100 gold collected, give it to Iulus Truptor at the Ebonheart chapels.'] =
    "Raccolti 100 d'oro, dalli a Iulus Truptor nelle cappelle di Ebonheart."
  T['With 200 gold collected, give it to Iulus Truptor for the doubled reward.'] =
    "Raccolti 200 d'oro, dalli a Iulus Truptor per la ricompensa raddoppiata."
  T['With Level 20 and Reputation 50 you can skip the trials and speak to Archcanon Saryoni directly.'] =
    "Con livello 20 e reputazione 50 puoi saltare le prove e parlare direttamente con l'Arcicanonico Saryoni."
  T['With the ghost gone, report to Kaye in Ebonheart.'] =
    'Eliminato il fantasma, fai rapporto a Kaye a Ebonheart.'
  T['With three votes, report to Aryon.'] = 'Con tre voti, fai rapporto a Aryon.'
  T['You wake in the Mortrag Glacier; Hircine speaks to you. Explore the entry cave and wait for his voice.'] =
    "Ti svegli nel Mortrag Glacier; Hircine ti parla. Esplora la grotta d'ingresso e attendi la sua voce."
end
M.quests = {}
do
  local T = M.quests
  T['A Bounty for Trerayna Dalen'] = 'Una taglia per Trerayna Dalen'
  T['A Cure for Vampirism'] = 'Una cura per il vampirismo'
  T['A Friend in Deed'] = 'Un amico nel bisogno'
  T['A Man and His Guar'] = 'Un uomo e il suo guar'
  T['A Rash of Insults'] = 'Una raffica di insulti'
  T['A Shipment of Mead'] = 'Un carico di idromele'
  T['A Show of Power'] = 'Una dimostrazione di potere'
  T['A Star is Born'] = 'È nata una stella'
  T['A Temple Informant'] = 'Un informatore del Tempio'
  T["A Wife's Retribution"] = 'La vendetta di una moglie'
  T['A Woman Scorned'] = 'Una donna respinta'
  T['Addhiranirr Informant'] = "L'informatrice Addhiranirr"
  T["Aeta Wave-Breaker's Jewels"] = 'I gioielli di Aeta Wave-Breaker'
  T['Ahemmusa Nerevarine'] = 'Il Nerevarine degli Ahemmusa'
  T['Ahnassi, a Special Friend'] = "Ahnassi, un'amica speciale"
  T['An Apothecary Slandered'] = 'Uno speziale calunniato'
  T['An Assassination Attempt'] = 'Un tentato assassinio'
  T['An Attack on Mournhold'] = 'Un attacco a Mournhold'
  T['An Escort to Molag Mar'] = 'Una scorta per Molag Mar'
  T['An Invisible Son'] = 'Un figlio invisibile'
  T['An Island to the North'] = "Un'isola a nord"
  T['Antabolis Informant'] = "L'informatore Antabolis"
  T["Azura's Quest"] = 'La missione di Azura'
  T["Barilzar's Mazed Band"] = "L'anello labirintico di Barilzar"
  T["Bereditte Jastal's Gift"] = 'Il dono di Bereditte Jastal'
  T['Betrayal at Brodir Grove'] = 'Tradimento a Brodir Grove'
  T['Bevene Releth and Ienas Sarandus'] = 'Bevene Releth e Ienas Sarandus'
  T['Bivale Teneran and Ienas Sarandus'] = 'Bivale Teneran e Ienas Sarandus'
  T['Blood for Mistress Dratha'] = 'Sangue per la Signora Dratha'
  T["Boethiah's Quest"] = 'La missione di Boethiah'
  T['Bouncer'] = 'Il buttafuori'
  T['Corprus Cure'] = 'La cura del corprus'
  T['Crimson Plague'] = 'La peste cremisi'
  T['Dark Brotherhood Attacks'] = 'Gli attacchi della Confraternita Oscura'
  T['Daynes Redothril and Ienas Sarandus'] = 'Daynes Redothril e Ienas Sarandus'
  T['Death of a Taxman'] = 'Morte di un esattore'
  T['Disloyalty Among the Guards'] = 'Slealtà tra le guardie'
  T['Disrupt the Skaal Hunt'] = 'Sabotare la caccia degli Skaal'
  T['Divided by Nix Hounds'] = 'Divisi dai segugi nix'
  T['Dream of Hircine'] = 'Il sogno di Hircine'
  T['Dreams of a White Guar'] = 'Sogni di un guar bianco'
  T["Dredil's Delivery"] = 'La consegna di Dredil'
  T['Dust of the Vampire'] = 'Polvere di vampiro'
  T['Dwemer Warbots'] = 'I robot da guerra dwemer'
  T['East Empire Company: A Blocked Door'] = "Compagnia dell'Impero Orientale: Una porta bloccata"
  T['East Empire Company: Aiding and Abetting'] = "Compagnia dell'Impero Orientale: Favoreggiamento"
  T['East Empire Company: Bar Brawl'] = "Compagnia dell'Impero Orientale: Rissa al bar"
  T['East Empire Company: Discovery in the Mine'] = "Compagnia dell'Impero Orientale: Scoperta nella miniera"
  T['East Empire Company: Drastic Measures'] = "Compagnia dell'Impero Orientale: Misure drastiche"
  T['East Empire Company: Establish the Mine'] = "Compagnia dell'Impero Orientale: Avviare la miniera"
  T['East Empire Company: Hiring Guards'] = "Compagnia dell'Impero Orientale: Assumere guardie"
  T['East Empire Company: Making a Choice'] = "Compagnia dell'Impero Orientale: Fare una scelta"
  T['East Empire Company: Missing Supply Ship'] =
    "Compagnia dell'Impero Orientale: La nave di rifornimento scomparsa"
  T['East Empire Company: Protect Falco'] = "Compagnia dell'Impero Orientale: Proteggere Falco"
  T['East Empire Company: Race Against the Clock'] = "Compagnia dell'Impero Orientale: Corsa contro il tempo"
  T['East Empire Company: Razing the Forest'] = "Compagnia dell'Impero Orientale: Radere al suolo la foresta"
  T['East Empire Company: Setting up Shop'] = "Compagnia dell'Impero Orientale: Aprire bottega"
  T['East Empire Company: Stop the Messenger'] = "Compagnia dell'Impero Orientale: Fermare il messaggero"
  T['East Empire Company: Supply Route Problems'] =
    "Compagnia dell'Impero Orientale: Problemi sulla rotta dei rifornimenti"
  T['East Empire Company: The Assassin'] = "Compagnia dell'Impero Orientale: L'assassino"
  T['East Empire Company: To Catch a Thief'] = "Compagnia dell'Impero Orientale: Acchiappa il ladro"
  T['East Empire Company: Under Siege'] = "Compagnia dell'Impero Orientale: Sotto assedio"
  T['Erabenimsun Nerevarine'] = 'Il Nerevarine degli Erabenimsun'
  T['Estate Sale'] = "Vendita all'asta dell'eredità"
  T['Evidence of Conspiracy'] = 'Prove di una cospirazione'
  T["Fargoth's Hiding Place"] = 'Il nascondiglio di Fargoth'
  T["Fargoth's Ring"] = "L'anello di Fargoth"
  T['Favors for Orcs'] = 'Favori per gli orchi'
  T["Fighter's Guild: Lirielle's Debt"] = 'Gilda dei Guerrieri: Il debito di Lirielle'
  T["Fighters Guild: Alleius' Bounty"] = 'Gilda dei Guerrieri: La taglia di Alleius'
  T['Fighters Guild: Alof and the Orcs'] = 'Gilda dei Guerrieri: Alof e gli orchi'
  T['Fighters Guild: Bandits in Suran'] = 'Gilda dei Guerrieri: Banditi a Suran'
  T['Fighters Guild: Battle at Nchurdamz'] = 'Gilda dei Guerrieri: Battaglia a Nchurdamz'
  T["Fighters Guild: Beneran's Bounty"] = 'Gilda dei Guerrieri: La taglia di Beneran'
  T["Fighters Guild: Berwen's Stalker"] = 'Gilda dei Guerrieri: Lo stalker di Berwen'
  T['Fighters Guild: Dagoth Velos'] = 'Gilda dei Guerrieri: Dagoth Velos'
  T["Fighters Guild: Desele's Debt"] = 'Gilda dei Guerrieri: Il debito di Desele'
  T["Fighters Guild: Dro'Sakhar's Bounty"] = "Gilda dei Guerrieri: La taglia di Dro'Sakhar"
  T["Fighters Guild: Engaer's Bounty"] = 'Gilda dei Guerrieri: La taglia di Engaer'
  T['Fighters Guild: Exterminator'] = 'Gilda dei Guerrieri: Disinfestatore'
  T['Fighters Guild: Flin for Elith-Pal'] = 'Gilda dei Guerrieri: Flin per Elith-Pal'
  T["Fighters Guild: Gra-Bol's Bounty"] = 'Gilda dei Guerrieri: La taglia di Gra-Bol'
  T['Fighters Guild: Hunger in the Sarano Tomb'] = "Gilda dei Guerrieri: L'Affamato nella Tomba Sarano"
  T['Fighters Guild: Juicedaw Ring'] = "Gilda dei Guerrieri: L'anello Juicedaw"
  T['Fighters Guild: Kill Hard-Heart'] = 'Gilda dei Guerrieri: Uccidere Hard-Heart'
  T['Fighters Guild: Kill the Master Thief'] = 'Gilda dei Guerrieri: Uccidere il Maestro Ladro'
  T["Fighters Guild: Remove Sjoring's Supporters"] = 'Gilda dei Guerrieri: Eliminare i sostenitori di Sjoring'
  T['Fighters Guild: Remove the Heads of the Thieves Guild'] =
    'Gilda dei Guerrieri: Eliminare i capi della Gilda dei Ladri'
  T['Fighters Guild: Silence Tongue-Toad'] = 'Gilda dei Guerrieri: Zittire Tongue-Toad'
  T['Fighters Guild: Sondaale'] = 'Gilda dei Guerrieri: Sondaale'
  T['Fighters Guild: Sujamma to Dunirai'] = 'Gilda dei Guerrieri: Sujamma per Dunirai'
  T["Fighters Guild: Tenim's Bounty"] = 'Gilda dei Guerrieri: La taglia di Tenim'
  T['Fighters Guild: The Code Book'] = 'Gilda dei Guerrieri: Il cifrario'
  T['Fighters Guild: The Dissapla Mine'] = 'Gilda dei Guerrieri: La miniera di Dissapla'
  T['Fighters Guild: The Egg Poachers'] = 'Gilda dei Guerrieri: I bracconieri di uova'
  T['Fighters Guild: The Necromancer of Vas'] = 'Gilda dei Guerrieri: Il negromante di Vas'
  T['Fighters Guild: The Pudai Eggmine'] = 'Gilda dei Guerrieri: La miniera di uova di Pudai'
  T['Fighters Guild: The Telvanni Agents'] = 'Gilda dei Guerrieri: Gli agenti Telvanni'
  T['Fighters Guild: The Verethi Gang'] = 'Gilda dei Guerrieri: La banda Verethi'
  T["Fighters Guild: Vandacia's Bounty"] = 'Gilda dei Guerrieri: La taglia di Vandacia'
  T['Fjol the Outlaw'] = 'Fjol il fuorilegge'
  T['For the Love of a Bosmer'] = 'Per amore di un Bosmer'
  T['Free the Slaves'] = 'Liberare gli schiavi'
  T['Gateway Ghost'] = 'Il fantasma di Gateway'
  T["Girith's Stolen Hides"] = 'Le pelli rubate di Girith'
  T['Gra-Muzgob Informant'] = "L'informatrice Gra-Muzgob"
  T["Helseth's Champion"] = 'Il campione di Helseth'
  T['Hentus Needs Pants'] = 'Hentus ha bisogno dei pantaloni'
  T["Hircine's Hunt"] = 'La caccia di Hircine'
  T['Hlaalu Hortator'] = 'Hortator degli Hlaalu'
  T['Hortator and Nerevarine'] = 'Hortator e Nerevarine'
  T['House Hlaalu :Rent and Taxes'] = 'Casata Hlaalu: Affitto e tasse'
  T['House Hlaalu: Alchemical Formulas'] = 'Casata Hlaalu: Formule alchemiche'
  T['House Hlaalu: An Admiring Sponsor'] = 'Casata Hlaalu: Un sostenitore ammirato'
  T['House Hlaalu: Ashlander Ebony'] = "Casata Hlaalu: L'ebano degli Ashlander"
  T['House Hlaalu: Bank Courier'] = 'Casata Hlaalu: Corriere della banca'
  T["House Hlaalu: Bero's Support"] = 'Casata Hlaalu: Il sostegno di Bero'
  T['House Hlaalu: Control the Ordinators'] = 'Casata Hlaalu: Controllare gli Ordinatori'
  T['House Hlaalu: Dealing with Orvas Dren'] = 'Casata Hlaalu: Affari con Orvas Dren'
  T['House Hlaalu: Delivery for Bivale Teneran'] = 'Casata Hlaalu: Consegna per Bivale Teneran'
  T['House Hlaalu: Disguise'] = 'Casata Hlaalu: Travestimento'
  T['House Hlaalu: Epony Trade'] = "Casata Hlaalu: Il commercio dell'ebano"
  T['House Hlaalu: Erroneous Documents'] = 'Casata Hlaalu: Documenti errati'
  T['House Hlaalu: Escort Tarvyn Faren'] = 'Casata Hlaalu: Scortare Tarvyn Faren'
  T['House Hlaalu: Exterminator'] = 'Casata Hlaalu: Disinfestatore'
  T['House Hlaalu: Free Hides-His-Foot'] = 'Casata Hlaalu: Liberare Hides-His-Foot'
  T['House Hlaalu: Guar Hide Squeeze'] = 'Casata Hlaalu: La stretta sulle pelli di guar'
  T['House Hlaalu: Guard Ralen Tilvur'] = 'Casata Hlaalu: Proteggere Ralen Tilvur'
  T['House Hlaalu: Inanius Egg Mine'] = 'Casata Hlaalu: La miniera di uova di Inanius'
  T['House Hlaalu: Kill Banden Indarys'] = 'Casata Hlaalu: Uccidere Banden Indarys'
  T['House Hlaalu: Kill Reynel Uvirith'] = 'Casata Hlaalu: Uccidere Reynel Uvirith'
  T['House Hlaalu: Literacy Campaign'] = 'Casata Hlaalu: Campagna di alfabetizzazione'
  T["House Hlaalu: Murudius Flaeus's Debt"] = 'Casata Hlaalu: Il debito di Murudius Flaeus'
  T['House Hlaalu: Sealed Orders'] = 'Casata Hlaalu: Ordini sigillati'
  T['House Hlaalu: Shipment of Ebony'] = 'Casata Hlaalu: Un carico di ebano'
  T['House Hlaalu: Stronghold'] = 'Casata Hlaalu: La roccaforte'
  T['House Hlaalu: Telvanni at Odirniran'] = 'Casata Hlaalu: I Telvanni a Odirniran'
  T['House Hlaalu: The Caldera Spy'] = 'Casata Hlaalu: La spia di Caldera'
  T['House Hlaalu: The Death of Ralen Hlaalo'] = 'Casata Hlaalu: La morte di Ralen Hlaalo'
  T["House Hlaalu: The Shipwreck 'Prelude'"] = "Casata Hlaalu: Il relitto 'Prelude'"
  T['House Hlaalu: The Twin Lamps'] = 'Casata Hlaalu: Le Lampade Gemelle'
  T['House Hlaalu: Velfred the Outlaw'] = 'Casata Hlaalu: Velfred il fuorilegge'
  T['House Redoran: Armor Repair Debts'] = 'Casata Redoran: Debiti per riparazioni di armature'
  T['House Redoran: Ash Statue'] = 'Casata Redoran: La statua di cenere'
  T['House Redoran: Ashimanu Mine'] = 'Casata Redoran: La miniera di Ashimanu'
  T["House Redoran: Clear Varvur Sarethi's Name"] = 'Casata Redoran: Scagionare Varvur Sarethi'
  T['House Redoran: Deliver Cure Disease Potion'] = 'Casata Redoran: Consegnare la pozione Cura malattie'
  T['House Redoran: Delyna Mandas in Tel Fyr'] = 'Casata Redoran: Delyna Mandas a Tel Fyr'
  T["House Redoran: Drake's Pride"] = "Casata Redoran: L'orgoglio del drago"
  T['House Redoran: Duel of Honor'] = "Casata Redoran: Duello d'onore"
  T['House Redoran: Duel with Bolvyn Venim'] = 'Casata Redoran: Duello con Bolvyn Venim'
  T['House Redoran: Escort to Koal Cave'] = 'Casata Redoran: Scorta fino a Koal Cave'
  T['House Redoran: Evidence of Corruption'] = 'Casata Redoran: Prove di corruzione'
  T['House Redoran: Find Beden Giladren'] = 'Casata Redoran: Trovare Beden Giladren'
  T['House Redoran: Find Fedris Tharen'] = 'Casata Redoran: Trovare Fedris Tharen'
  T['House Redoran: Find Mathis Dalobar'] = 'Casata Redoran: Trovare Mathis Dalobar'
  T["House Redoran: Founder's Helm"] = "Casata Redoran: L'elmo del fondatore"
  T['House Redoran: Guard Sarethi Manor'] = 'Casata Redoran: Sorvegliare Villa Sarethi'
  T['House Redoran: Kagouti Den'] = 'Casata Redoran: La tana dei kagouti'
  T['House Redoran: Kill Gordol'] = 'Casata Redoran: Uccidere Gordol'
  T["House Redoran: Meril Hlaano's Slanders"] = 'Casata Redoran: Le calunnie di Meril Hlaano'
  T["House Redoran: Miner Arobar's Support"] = 'Casata Redoran: Il sostegno di Miner Arobar'
  T['House Redoran: Mission to Morvayn Manor'] = 'Casata Redoran: Missione a Villa Morvayn'
  T['House Redoran: Mudcrab Pests'] = "Casata Redoran: L'infestazione di granchi del fango"
  T['House Redoran: Nalvilie Saren'] = 'Casata Redoran: Nalvilie Saren'
  T['House Redoran: Old Blue Fin'] = 'Casata Redoran: Vecchia Pinna Blu'
  T["House Redoran: Ondres Nerano's Slanders"] = 'Casata Redoran: Le calunnie di Ondres Nerano'
  T['House Redoran: Recover Shields from Andasreth'] = 'Casata Redoran: Recuperare gli scudi da Andasreth'
  T['House Redoran: Redas Tomb'] = 'Casata Redoran: La tomba Redas'
  T['House Redoran: Rescue Varvur Sarethi'] = 'Casata Redoran: Salvare Varvur Sarethi'
  T['House Redoran: Shishi Report'] = 'Casata Redoran: Il rapporto su Shishi'
  T['House Redoran: Shurinbaal'] = 'Casata Redoran: Shurinbaal'
  T['House Redoran: Shut the Mines Down'] = 'Casata Redoran: Chiudere le miniere'
  T['House Redoran: Slay Dagoth Tanis'] = 'Casata Redoran: Uccidere Dagoth Tanis'
  T['House Redoran: Slay Raynasa Rethan'] = 'Casata Redoran: Uccidere Raynasa Rethan'
  T['House Redoran: Slay Reynel Uvirith'] = 'Casata Redoran: Uccidere Reynel Uvirith'
  T['House Redoran: Stronghold'] = 'Casata Redoran: La roccaforte'
  T['House Redoran: Taxes from Gnisis'] = 'Casata Redoran: Le tasse di Gnisis'
  T['House Redoran: The Mad Lord of Milk'] = 'Casata Redoran: Il signore pazzo di Milk'
  T['House Redoran: Trouble with Bandits'] = 'Casata Redoran: Guai con i banditi'
  T['House Redoran: Velsa Orethi'] = 'Casata Redoran: Velsa Orethi'
  T['House Telvanni: Amulet of Unity'] = "Casata Telvanni: L'amuleto dell'unità"
  T['House Telvanni: Archmagister Gothren'] = "Casata Telvanni: L'Arcimagistro Gothren"
  T["House Telvanni: Auriel's Bow"] = "Casata Telvanni: L'arco di Auriel"
  T['House Telvanni: Baladas Demnevanni'] = 'Casata Telvanni: Baladas Demnevanni'
  T['House Telvanni: Black Jinx'] = 'Casata Telvanni: Black Jinx'
  T['House Telvanni: Coded Message'] = 'Casata Telvanni: Il messaggio cifrato'
  T['House Telvanni: Cure Blight'] = 'Casata Telvanni: Curare la piaga'
  T['House Telvanni: Daedra Skin'] = 'Casata Telvanni: Pelle di daedra'
  T['House Telvanni: Dahrk Mezalf'] = 'Casata Telvanni: Dahrk Mezalf'
  T['House Telvanni: Dwemer Books'] = 'Casata Telvanni: Libri dwemer'
  T['House Telvanni: Early Retirement'] = 'Casata Telvanni: Pensionamento anticipato'
  T['House Telvanni: Flesh Made Whole'] = 'Casata Telvanni: La carne risanata'
  T['House Telvanni: Kill Banden Indarys'] = 'Casata Telvanni: Uccidere Banden Indarys'
  T['House Telvanni: Kill Raynasa Rethan'] = 'Casata Telvanni: Uccidere Raynasa Rethan'
  T['House Telvanni: Mages Guild Monopoly'] = 'Casata Telvanni: Il monopolio della Gilda dei Maghi'
  T['House Telvanni: Mission to Nchuleft'] = 'Casata Telvanni: Missione a Nchuleft'
  T['House Telvanni: Muck'] = 'Casata Telvanni: Melma'
  T['House Telvanni: Mudan-Mul Egg Mine'] = 'Casata Telvanni: La miniera di uova di Mudan-Mul'
  T['House Telvanni: New Clothes'] = 'Casata Telvanni: Vestiti nuovi'
  T['House Telvanni: Odirniran'] = 'Casata Telvanni: Odirniran'
  T['House Telvanni: Recruit a Mouth'] = 'Casata Telvanni: Reclutare una Bocca'
  T['House Telvanni: Ring of Equity'] = "Casata Telvanni: L'anello dell'equità"
  T['House Telvanni: Shishi'] = 'Casata Telvanni: Shishi'
  T['House Telvanni: Slave Rebellion'] = 'Casata Telvanni: La rivolta degli schiavi'
  T['House Telvanni: Sload Soap'] = 'Casata Telvanni: Sapone di sload'
  T['House Telvanni: Staff of the Silver Dawn'] = "Casata Telvanni: Il bastone dell'Alba d'Argento"
  T['House Telvanni: Stronghold'] = 'Casata Telvanni: La roccaforte'
  T['House Telvanni: Three Questions for Baladas Demnevanni'] =
    'Casata Telvanni: Tre domande per Baladas Demnevanni'
  T['House Telvanni: Wizard Spells'] = 'Casata Telvanni: Incantesimi da Stregone'
  T["Hrothmund's Barrow is Sealed"] = 'Il tumulo di Hrothmund è sigillato'
  T['Huleeya Informant'] = "L'informatore Huleeya"
  T['Hunt the Dark Brotherhood'] = 'Dare la caccia alla Confraternita Oscura'
  T['Imperial Cult: A Lucky Coin'] = 'Culto Imperiale: Una moneta fortunata'
  T['Imperial Cult: Alms from the Argonian Mission'] = 'Culto Imperiale: Elemosine dalla Missione Argoniana'
  T['Imperial Cult: Alms from the Skyrim Mission'] = 'Culto Imperiale: Elemosine dalla Missione di Skyrim'
  T['Imperial Cult: Boots of the Apostle'] = "Culto Imperiale: Gli stivali dell'apostolo"
  T['Imperial Cult: Brandy for the Fundraising Dinner'] = 'Culto Imperiale: Brandy per la cena di beneficenza'
  T['Imperial Cult: Buckmoth Alms'] = 'Culto Imperiale: Elemosine da Buckmoth'
  T['Imperial Cult: Donation from Cunius Pelelius'] = 'Culto Imperiale: La donazione di Cunius Pelelius'
  T['Imperial Cult: Gathering Corkbulb Root'] = 'Culto Imperiale: Raccolta di radici di corkbulb'
  T['Imperial Cult: Gathering Marshmerrow'] = 'Culto Imperiale: Raccolta di marshmerrow'
  T['Imperial Cult: Gathering Muck'] = 'Culto Imperiale: Raccolta di melma'
  T['Imperial Cult: Gathering Netch Leather'] = 'Culto Imperiale: Raccolta di cuoio di netch'
  T['Imperial Cult: Gathering Rat Meat'] = 'Culto Imperiale: Raccolta di carne di ratto'
  T['Imperial Cult: Gathering Scrib Jelly'] = 'Culto Imperiale: Raccolta di gelatina di scrib'
  T['Imperial Cult: Gathering Willow Anther'] = 'Culto Imperiale: Raccolta di antere di salice'
  T['Imperial Cult: Ice Blade of the Monarch'] = 'Culto Imperiale: La lama di ghiaccio del Monarca'
  T['Imperial Cult: Missing Limeware'] = 'Culto Imperiale: Le ceramiche scomparse'
  T['Imperial Cult: Pledge from Canctunian Ponius'] = 'Culto Imperiale: La promessa di Canctunian Ponius'
  T['Imperial Cult: Restless Spirit'] = 'Culto Imperiale: Lo spirito inquieto'
  T['Imperial Cult: Ring in Darkness'] = "Culto Imperiale: L'anello nell'oscurità"
  T["Imperial Cult: Shirt and Vest for Harvest's End"] =
    'Culto Imperiale: Camicia e gilet per la Fine del Raccolto'
  T['Imperial Cult: Skull-Crusher'] = 'Culto Imperiale: Skull-Crusher'
  T['Imperial Cult: The Haunting'] = "Culto Imperiale: L'infestazione"
  T['Imperial Cult: The Scroll of Fiercely Roasting'] = "Culto Imperiale: La pergamena dell'Arrosto Feroce"
  T['Imperial Cult: The Silver Staff of Shaming'] = "Culto Imperiale: Il bastone d'argento della vergogna"
  T['Imperial Cult: Thelsa Dral the Witch'] = 'Culto Imperiale: Thelsa Dral la strega'
  T["Imperial Legion: Baladas Demnevanni's Taxes"] = 'Legione Imperiale: Le tasse di Baladas Demnevanni'
  T['Imperial Legion: Blueprints'] = 'Legione Imperiale: I progetti'
  T['Imperial Legion: Breeding Netch'] = 'Legione Imperiale: Netch da riproduzione'
  T['Imperial Legion: Courtesy'] = 'Legione Imperiale: Cortesia'
  T["Imperial Legion: Dwemer Artifacts at Drinar Varyon's Place"] =
    'Legione Imperiale: Manufatti dwemer da Drinar Varyon'
  T['Imperial Legion: Gnisis Eggmine'] = 'Legione Imperiale: La miniera di uova di Gnisis'
  T['Imperial Legion: Grandmaster Duel'] = 'Legione Imperiale: Il duello del Gran Maestro'
  T['Imperial Legion: Honthjolf is a Traitor'] = 'Legione Imperiale: Honthjolf è un traditore'
  T['Imperial Legion: Kill Tonasi Belas'] = 'Legione Imperiale: Uccidere Tonasi Belas'
  T["Imperial Legion: Lord's Mail"] = 'Legione Imperiale: La Cotta del Signore'
  T["Imperial Legion: Maiden's Token"] = 'Legione Imperiale: Il pegno della fanciulla'
  T['Imperial Legion: Rescue Dandsa'] = 'Legione Imperiale: Salvare Dandsa'
  T['Imperial Legion: Rescue Jocien Ancois'] = 'Legione Imperiale: Salvare Jocien Ancois'
  T['Imperial Legion: Rescue Joncis Dalomax'] = 'Legione Imperiale: Salvare Joncis Dalomax'
  T['Imperial Legion: Rescue Madura Seran'] = 'Legione Imperiale: Salvare Madura Seran'
  T['Imperial Legion: Rescue Ragash gra-Shuzgub'] = 'Legione Imperiale: Salvare Ragash gra-Shuzgub'
  T['Imperial Legion: Saprius Entius'] = 'Legione Imperiale: Saprius Entius'
  T['Imperial Legion: Scrap Metal'] = 'Legione Imperiale: Rottami di metallo'
  T['Imperial Legion: Sorkvild the Raven'] = 'Legione Imperiale: Sorkvild il Corvo'
  T["Imperial Legion: Suryn Athones' Slanders"] = 'Legione Imperiale: Le calunnie di Suryn Athones'
  T['Imperial Legion: Talos Cult Conspiracy'] = 'Legione Imperiale: La cospirazione del culto di Talos'
  T["Imperial Legion: Widow Vabdas' Deed"] = "Legione Imperiale: L'atto della vedova Vabdas"
  T['In Search of the Falmer'] = 'Alla ricerca dei Falmer'
  T['Infidelities'] = 'Infedeltà'
  T['Ingmar in a Bind'] = 'Ingmar nei guai'
  T['Investigate Bamz-Amschend'] = 'Indagare su Bamz-Amschend'
  T['Kidnapped by Cultists'] = 'Rapito dai cultisti'
  T['Kurapli Seeks Justice'] = 'Kurapli cerca giustizia'
  T['Larrius Varro Tells a Little Story'] = 'Larrius Varro racconta una storiella'
  T['Lead the Pilgrim to Koal Cave'] = 'Guidare il pellegrino a Koal Cave'
  T['Liberate the Limeware'] = 'Liberare le ceramiche'
  T['Llether Vari and Ienas Sarandus'] = 'Llether Vari e Ienas Sarandus'
  T['Mages Guild: A Contact in the Dark Brotherhood'] =
    'Gilda dei Maghi: Un contatto nella Confraternita Oscura'
  T["Mages Guild: A Potion from Skink-in-Tree's-Shade"] =
    "Gilda dei Maghi: Una pozione da Skink-in-Tree's-Shade"
  T['Mages Guild: Arch-Mage'] = 'Gilda dei Maghi: Arcimago'
  T['Mages Guild: Bethamez'] = 'Gilda dei Maghi: Bethamez'
  T['Mages Guild: Catch a Spy'] = 'Gilda dei Maghi: Catturare una spia'
  T['Mages Guild: Ceramic Bowl'] = 'Gilda dei Maghi: La ciotola di ceramica'
  T['Mages Guild: Chronicles of Nchuleft'] = 'Gilda dei Maghi: Le cronache di Nchuleft'
  T['Mages Guild: Dwemer Tube from Arkngthunch-Sturdumz'] =
    'Gilda dei Maghi: Il tubo dwemer di Arkngthunch-Sturdumz'
  T['Mages Guild: Escort Itermerel'] = 'Gilda dei Maghi: Scortare Itermerel'
  T['Mages Guild: Escort Tenyeminwe'] = 'Gilda dei Maghi: Scortare Tenyeminwe'
  T['Mages Guild: Fake Soul Gem'] = "Gilda dei Maghi: La falsa gemma dell'anima"
  T['Mages Guild: Four Types of Flowers'] = 'Gilda dei Maghi: Quattro tipi di fiori'
  T['Mages Guild: Four Types of Mushrooms'] = 'Gilda dei Maghi: Quattro tipi di funghi'
  T["Mages Guild: Galur Rithari's Papers"] = 'Gilda dei Maghi: Le carte di Galur Rithari'
  T["Mages Guild: Huleen's Hut"] = 'Gilda dei Maghi: La capanna di Huleen'
  T["Mages Guild: I'm NOT a Necromancer!"] = 'Gilda dei Maghi: NON sono un negromante!'
  T['Mages Guild: Kill All Telvanni Councilors'] = 'Gilda dei Maghi: Uccidere tutti i consiglieri Telvanni'
  T['Mages Guild: Kill Necromancer Tashpi Ashibael'] =
    'Gilda dei Maghi: Uccidere la negromante Tashpi Ashibael'
  T['Mages Guild: Kill Necromancer Telura Ulver'] = 'Gilda dei Maghi: Uccidere la negromante Telura Ulver'
  T['Mages Guild: Kill the Telvanni Councilors'] = 'Gilda dei Maghi: Uccidere i consiglieri Telvanni'
  T["Mages Guild: Manwe's Dues"] = 'Gilda dei Maghi: Le quote di Manwe'
  T['Mages Guild: Meeting with a Wise Woman'] = 'Gilda dei Maghi: Incontro con una saggia'
  T['Mages Guild: Mystery of the Dwarves'] = 'Gilda dei Maghi: Il mistero dei Nani'
  T['Mages Guild: Nchuleftingth Expedition'] = 'Gilda dei Maghi: Spedizione a Nchuleftingth'
  T['Mages Guild: Recruit or Kill Llarar Bereloth'] = 'Gilda dei Maghi: Reclutare o uccidere Llarar Bereloth'
  T['Mages Guild: Return Chimarvamidium'] = 'Gilda dei Maghi: Restituire il Chimarvamidium'
  T['Mages Guild: Scarab Plans in Mzuleft'] = 'Gilda dei Maghi: I progetti dello scarabeo a Mzuleft'
  T['Mages Guild: Soul of an Ash Ghoul'] = "Gilda dei Maghi: L'anima di un ghoul di cenere"
  T['Mages Guild: Steal Chimarvamidium'] = 'Gilda dei Maghi: Rubare il Chimarvamidium'
  T['Mages Guild: Stolen Reports'] = 'Gilda dei Maghi: Rapporti rubati'
  T['Mages Guild: The Staff of Magnus'] = 'Gilda dei Maghi: Il bastone di Magnus'
  T['Mages Guild: Unsanctioned Training'] = 'Gilda dei Maghi: Addestramento non autorizzato'
  T['Mages Guild: Vampires of Vvardenfell, Vol II'] = 'Gilda dei Maghi: Vampiri di Vvardenfell, vol. II'
  T["Mages Guild: Warlock's Ring"] = "Gilda dei Maghi: L'anello dello stregone"
  T['Mages Guild: Writ for Mathyn Bemis'] = 'Gilda dei Maghi: Mandato per Mathyn Bemis'
  T["Malacath's Quest"] = 'La missione di Malacath'
  T["Marsus Tullius' Missing Hides"] = 'Le pelli scomparse di Marsus Tullius'
  T['Meet Mehra Milo'] = 'Incontrare Mehra Milo'
  T['Meet Sul-Matuul'] = 'Incontrare Sul-Matuul'
  T['Mehra Milo and the Lost Prophecies'] = 'Mehra Milo e le Profezie Perdute'
  T["Mehrunes Dagon's Quest"] = 'La missione di Mehrunes Dagon'
  T["Mephala's Quest"] = 'La missione di Mephala'
  T["Molag Bal's Quest"] = 'La missione di Molag Bal'
  T['Morag Tong: Execute Durus Marius'] = 'Morag Tong: Giustiziare Durus Marius'
  T['Morag Tong: Execute Severa Magia'] = 'Morag Tong: Giustiziare Severa Magia'
  T['Morag Tong: Grandmaster'] = 'Morag Tong: Gran Maestro'
  T['Morag Tong: Ultimatum for Carecalmo'] = 'Morag Tong: Ultimatum per Carecalmo'
  T['Morag Tong: Ultimatum for Movis Darys'] = 'Morag Tong: Ultimatum per Movis Darys'
  T['Morag Tong: Writ for Baladas Demnevanni'] = 'Morag Tong: Mandato per Baladas Demnevanni'
  T['Morag Tong: Writ for Brilnosu Llarys'] = 'Morag Tong: Mandato per Brilnosu Llarys'
  T['Morag Tong: Writ for Dram Bero'] = 'Morag Tong: Mandato per Dram Bero'
  T['Morag Tong: Writ for Ethal Seloth and Idroso Vendu'] =
    'Morag Tong: Mandato per Ethal Seloth e Idroso Vendu'
  T['Morag Tong: Writ for Feruren Oran'] = 'Morag Tong: Mandato per Feruren Oran'
  T['Morag Tong: Writ for Galasa Uvayn'] = 'Morag Tong: Mandato per Galasa Uvayn'
  T['Morag Tong: Writ for Guril Retheran'] = 'Morag Tong: Mandato per Guril Retheran'
  T['Morag Tong: Writ for Larrius Varro'] = 'Morag Tong: Mandato per Larrius Varro'
  T['Morag Tong: Writ for Master Neloth'] = 'Morag Tong: Mandato per il Maestro Neloth'
  T['Morag Tong: Writ for Mavon Drenim'] = 'Morag Tong: Mandato per Mavon Drenim'
  T['Morag Tong: Writ for Mistress Therana'] = 'Morag Tong: Mandato per la Signora Therana'
  T['Morag Tong: Writ for Navil and Ranes Ienith'] = 'Morag Tong: Mandato per Navil e Ranes Ienith'
  T['Morag Tong: Writ for Odaishah Yasalmibaal'] = 'Morag Tong: Mandato per Odaishah Yasalmibaal'
  T['Morag Tong: Writ for Sarayn Sadus'] = 'Morag Tong: Mandato per Sarayn Sadus'
  T['Morag Tong: Writ for Tirer Belvayn'] = 'Morag Tong: Mandato per Tirer Belvayn'
  T['Morag Tong: Writ for Toris Saren'] = 'Morag Tong: Mandato per Toris Saren'
  T['Muckraking Journalist'] = 'Il giornalista scandalistico'
  T['Murder Rimintil'] = 'Uccidere Rimintil'
  T['Mysterious Killings in Vivec'] = 'Omicidi misteriosi a Vivec'
  T['Pemenie and the Boots of Blinding Speed'] = 'Pemenie e gli Stivali della Velocità Accecante'
  T["Rabinna's Inner Beauty"] = 'La bellezza interiore di Rabinna'
  T['Rebellion at Frostmoth'] = 'Ribellione a Frostmoth'
  T['Recovering Cloudcleaver'] = 'Recuperare Cloudcleaver'
  T['Redoran Hortator'] = 'Hortator dei Redoran'
  T['Report to Caius Cosades'] = 'Fare rapporto a Caius Cosades'
  T['Rite of the Wolf Giver'] = 'Il rito del Donatore di Lupi'
  T['Robot Arena'] = "L'arena dei robot"
  T["Roland's Tear"] = 'La lacrima di Roland'
  T['Scroll Sales'] = 'Vendita di pergamene'
  T["Search for Her Father's Amulet"] = "Alla ricerca dell'amuleto di suo padre"
  T["Shashev's Key"] = 'La chiave di Shashev'
  T["Sheogorath's Quest"] = 'La missione di Sheogorath'
  T['Siege of Castle Karstaag'] = "L'assedio del Castello Karstaag"
  T['Sixth House Base'] = 'La base della Sesta Casata'
  T['Sleepers Awake'] = 'I Dormienti si svegliano'
  T['Speak to the People'] = 'Parlare alla gente'
  T["Strange Man at Gindrala Hleran's House"] = 'Uno strano uomo a casa di Gindrala Hleran'
  T['Telvanni Hortator'] = 'Hortator dei Telvanni'
  T['Temple: Cleaver of St. Felms'] = 'Tempio: La mannaia di San Felms'
  T['Temple: Compassion'] = 'Tempio: Compassione'
  T['Temple: Crosier of St. Llothis the Pious'] = 'Tempio: Il pastorale di San Llothis il Pio'
  T['Temple: Cure Lette'] = 'Tempio: Curare Lette'
  T['Temple: Cure the Outcast Outlander'] = 'Tempio: Curare lo straniero emarginato'
  T['Temple: Dark Cult in Hassour'] = 'Tempio: Il culto oscuro di Hassour'
  T['Temple: Disease Carrier'] = 'Tempio: Il portatore di malattie'
  T['Temple: Ebony Mail'] = "Tempio: La Cotta d'Ebano"
  T['Temple: False Incarnate'] = 'Tempio: Il falso Incarnato'
  T['Temple: Food and Drink for the Hermit'] = "Tempio: Cibo e bevande per l'eremita"
  T['Temple: Foul Cult Beneath St. Delyn Canton'] = 'Tempio: Il culto immondo sotto il cantone di San Delyn'
  T['Temple: Grace of Courtesy'] = 'Tempio: La Grazia della Cortesia'
  T['Temple: Grace of Daring'] = "Tempio: La Grazia dell'Audacia"
  T['Temple: Grace of Generosity'] = 'Tempio: La Grazia della Generosità'
  T['Temple: Grace of Humility'] = "Tempio: La Grazia dell'Umiltà"
  T['Temple: Grace of Justice'] = 'Tempio: La Grazia della Giustizia'
  T['Temple: Grace of Pride'] = "Tempio: La Grazia dell'Orgoglio"
  T['Temple: Grace of Valor'] = 'Tempio: La Grazia del Valore'
  T['Temple: Hair Shirt of St. Aralor'] = 'Tempio: Il cilicio di San Aralor'
  T['Temple: Malacath of the House of Troubles'] = 'Tempio: Malacath della Casa dei Tormenti'
  T['Temple: Mehrunes Dagon of the House of Troubles'] = 'Tempio: Mehrunes Dagon della Casa dei Tormenti'
  T['Temple: Molag Bal of the House of Troubles'] = 'Tempio: Molag Bal della Casa dei Tormenti'
  T['Temple: Necromancer in Mawia'] = 'Tempio: Il negromante di Mawia'
  T['Temple: Pilgrimage to Maar Gan'] = 'Tempio: Pellegrinaggio a Maar Gan'
  T['Temple: Pilgrimage to Mount Kand'] = 'Tempio: Pellegrinaggio al Monte Kand'
  T['Temple: Pilgrimages of the Seven Graces'] = 'Tempio: I pellegrinaggi delle Sette Grazie'
  T['Temple: Sheogorath of the House of Troubles'] = 'Tempio: Sheogorath della Casa dei Tormenti'
  T['Temple: Shoes of St. Rilms'] = 'Tempio: Le scarpe di San Rilms'
  T['Temple: Silent Pilgrimage'] = 'Tempio: Il pellegrinaggio silenzioso'
  T['Temple: Slay Raxle Berne'] = 'Tempio: Uccidere Raxle Berne'
  T['The Angry Trader'] = 'Il mercante arrabbiato'
  T['The Bad Actor'] = 'Il pessimo attore'
  T['The Barbarian and the Book'] = 'Il barbaro e il libro'
  T['The Beauty and the Bandit'] = 'La bella e il bandito'
  T['The Black Dart Gang'] = 'La banda del Dardo Nero'
  T['The Blade of Nerevar'] = 'La lama di Nerevar'
  T['The Blood of the Quarra'] = 'Il sangue dei Quarra'
  T['The Boy Who Would Be Undead'] = 'Il ragazzo che voleva essere non morto'
  T['The Castle Karstaag'] = 'Il Castello Karstaag'
  T['The Champion of Clutter'] = 'Il campione del disordine'
  T['The Citadels of the Sixth House'] = 'Le cittadelle della Sesta Casata'
  T['The Client List'] = 'La lista dei clienti'
  T['The Corpse and the Skooma Pipe'] = 'Il cadavere e la pipa da skooma'
  T['The Cult of Lord Irarak'] = 'Il culto di Lord Irarak'
  T['The Cursed Captain'] = 'Il capitano maledetto'
  T['The Disappearance of Captain Carius'] = 'La scomparsa del capitano Carius'
  T['The Drunken Bounty Hunter'] = 'Il cacciatore di taglie ubriaco'
  T["The Dwemer's Bone"] = "L'osso del dwemer"
  T["The Enchanter's Rats"] = "I ratti dell'incantatore"
  T['The Frostmoth Smugglers'] = 'I contrabbandieri di Frostmoth'
  T['The Goblin Army'] = "L'esercito dei goblin"
  T['The Imprisonment of Mastrius'] = 'La prigionia di Mastrius'
  T["The Lady's Ring"] = "L'anello della dama"
  T['The Mad God'] = 'Il Dio Folle'
  T['The Man Who Spoke to Slaughterfish'] = "L'uomo che parlava ai pesci assassini"
  T['The MatchMaker'] = 'Il sensale'
  T['The Mead Hall Massacre'] = "Il massacro della sala dell'idromele"
  T['The Missing Hand'] = 'La Mano Mancante'
  T['The Missing Missionary'] = 'Il missionario scomparso'
  T['The Moon Sugar Mystery'] = 'Il mistero dello zucchero lunare'
  T['The Museum'] = 'Il museo'
  T['The Natural'] = 'Il talento naturale'
  T['The Paralyzed Barbarian'] = 'Il barbaro paralizzato'
  T['The Patchwork Airship'] = "L'aeronave rattoppata"
  T['The Path of the Incarnate'] = "Il cammino dell'Incarnato"
  T['The Price List'] = 'Il listino prezzi'
  T['The Quarra Amulet'] = "L'amuleto dei Quarra"
  T['The Ristaag'] = 'Il Ristaag'
  T['The Ritual of Beasts'] = 'Il rituale delle bestie'
  T['The Ritual of Earth'] = 'Il rituale della terra'
  T['The Ritual of Trees'] = 'Il rituale degli alberi'
  T['The Ritual of Water'] = "Il rituale dell'acqua"
  T['The Ritual of the Sun'] = 'Il rituale del sole'
  T['The Ritual of the Winds'] = 'Il rituale dei venti'
  T['The Runaway Slave'] = 'Lo schiavo fuggitivo'
  T['The Sad Seer'] = 'Il veggente triste'
  T['The Sad Sorcerer'] = 'Lo stregone triste'
  T['The Scholars and the Mating Kagouti'] = "Gli studiosi e l'accoppiamento dei kagouti"
  T['The Scroll of Cure Lycanthropy'] = 'La pergamena di Cura licantropia'
  T['The Shirt of His Back'] = 'La camicia che aveva addosso'
  T['The Short Unhappy Life of Danar Uvelas'] = 'La breve e infelice vita di Danar Uvelas'
  T['The Shrine of the Dead'] = 'Il santuario dei morti'
  T['The Siege of the Skaal Village'] = "L'assedio del villaggio Skaal"
  T['The Silver Bowl'] = "La ciotola d'argento"
  T['The Skaal Test of Loyalty'] = 'La prova di lealtà degli Skaal'
  T['The Skaal Test of Strength'] = 'La prova di forza degli Skaal'
  T['The Skaal Test of Wisdom'] = 'La prova di saggezza degli Skaal'
  T["The Smith's Apprentice"] = "L'apprendista del fabbro"
  T['The Summoner'] = "L'evocatore"
  T['The Thief'] = 'Il ladro'
  T['The Totem of Claw and Fang'] = 'Il totem di artiglio e zanna'
  T['The Vampire Hunter'] = 'Il cacciatore di vampiri'
  T['The Vampire Merta'] = 'La vampira Merta'
  T['The Warlords'] = 'I signori della guerra'
  T['The Weapon Delivery'] = 'La consegna di armi'
  T['The Weary Vampire'] = 'Il vampiro stanco'
  T['Thieves Guild: Bal Molagmer, Books for Vala'] = 'Gilda dei Ladri: Bal Molagmer, libri per Vala'
  T["Thieves Guild: Bal Molagmer, Brallion's Ring"] = "Gilda dei Ladri: Bal Molagmer, l'anello di Brallion"
  T['Thieves Guild: Bal Molagmer, Enamor'] = 'Gilda dei Ladri: Bal Molagmer, Enamor'
  T['Thieves Guild: Bal Molagmer, Land Deed'] = "Gilda dei Ladri: Bal Molagmer, l'atto di proprietà"
  T['Thieves Guild: Bal Molagmer, The Dwemer Goblet'] = 'Gilda dei Ladri: Bal Molagmer, il calice dwemer'
  T['Thieves Guild: Bal Molagmer, The Hlervu Locket'] = 'Gilda dei Ladri: Bal Molagmer, il medaglione Hlervu'
  T["Thieves Guild: Bal Molagmer, Yngling's Ledger"] = 'Gilda dei Ladri: Bal Molagmer, il registro di Yngling'
  T['Thieves Guild: Diamonds for Habasi'] = 'Gilda dei Ladri: Diamanti per Habasi'
  T["Thieves Guild: Felen's Ebony Staff"] = "Gilda dei Ladri: Il bastone d'ebano di Felen"
  T['Thieves Guild: Find Brother Nads'] = 'Gilda dei Ladri: Trovare Fratello Nads'
  T['Thieves Guild: Free New-Shoes Bragor'] = 'Gilda dei Ladri: Liberare New-Shoes Bragor'
  T["Thieves Guild: Hrundi's Lover"] = "Gilda dei Ladri: L'amante di Hrundi"
  T['Thieves Guild: Kill Hard-Heart'] = 'Gilda dei Ladri: Uccidere Hard-Heart'
  T['Thieves Guild: Loot the Mages Guild'] = 'Gilda dei Ladri: Saccheggiare la Gilda dei Maghi'
  T['Thieves Guild: Master of Security'] = 'Gilda dei Ladri: Maestro di Sicurezza'
  T['Thieves Guild: Naughty Gandosa'] = 'Gilda dei Ladri: La birichina Gandosa'
  T['Thieves Guild: Nerano Manor Key'] = 'Gilda dei Ladri: La chiave di Villa Nerano'
  T['Thieves Guild: Potion Recipe'] = 'Gilda dei Ladri: La ricetta della pozione'
  T["Thieves Guild: Ra'Zhid's Dwemer Artifacts"] = "Gilda dei Ladri: I manufatti dwemer di Ra'Zhid"
  T['Thieves Guild: Redoran Cookbook'] = 'Gilda dei Ladri: Il ricettario Redoran'
  T['Thieves Guild: Redoran Master Helm'] = "Gilda dei Ladri: L'elmo da maestro Redoran"
  T['Thieves Guild: Retrieve the Scrap Metal'] = 'Gilda dei Ladri: Recuperare i rottami di metallo'
  T['Thieves Guild: Speak With Percius'] = 'Gilda dei Ladri: Parlare con Percius'
  T['Thieves Guild: The Bitter Cup'] = 'Gilda dei Ladri: La Coppa Amara'
  T['Thieves Guild: The Brothers Ienith'] = 'Gilda dei Ladri: I fratelli Ienith'
  T['Thieves Guild: The Darts of Judgement'] = 'Gilda dei Ladri: I Dardi del Giudizio'
  T["Thieves Guild: The Grandmaster's Retort"] = 'Gilda dei Ladri: La storta del Gran Maestro'
  T['Thieves Guild: The Mission Report'] = 'Gilda dei Ladri: Il rapporto di missione'
  T['Thieves Guild: The Vintage Brandy'] = "Gilda dei Ladri: Il brandy d'annata"
  T['Thieves Guild: Withershins'] = 'Gilda dei Ladri: Withershins'
  T['Thieves Guild: Wizard For Hire'] = 'Gilda dei Ladri: Stregone a noleggio'
  T['Thirsk Hunters'] = 'I cacciatori di Thirsk'
  T["Thormoor's Doom"] = 'Il destino di Thormoor'
  T['Tiras Sadus and Ienas Sarandus'] = 'Tiras Sadus e Ienas Sarandus'
  T['To the Fields of Kummu'] = 'Verso i campi di Kummu'
  T['Trade Mission to the Zainab'] = 'Missione commerciale presso gli Zainab'
  T["Tul's Escape"] = 'La fuga di Tul'
  T['Tymvaul in the Well'] = 'Tymvaul nel pozzo'
  T['Urshilaku Nerevarine'] = 'Il Nerevarine degli Urshilaku'
  T['Viatrix, The Annoying Pilgrim'] = 'Viatrix, la pellegrina fastidiosa'
  T['Vivec Informants'] = 'Gli informatori di Vivec'
  T['Wood Elf with a Grievance'] = 'Un Elfo dei Boschi con un rancore'
  T['Yagrum Bagarn and Wraithguard'] = 'Yagrum Bagarn e Wraithguard'
  T['Zainab Nerevarine'] = 'Il Nerevarine degli Zainab'
  T['Zainsubani Informant'] = "L'informatore Zainsubani"
end
M.requires = {}
do
  local T = M.requires
  T['Agility >= 50'] = 'Agilità >= 50'
  T['Clan Aundae vampire (global VampClan == 1)'] = 'Vampiro del clan Aundae (globale VampClan == 1)'
  T['Clan Berne vampire (global VampClan == 2)'] = 'Vampiro del clan Berne (globale VampClan == 2)'
  T['Expelled == 1'] = 'Sei stato espulso'
  T['Freed more than 15 slaves'] = 'Hai liberato più di 15 schiavi'
  T['Gender == 0'] = 'Sesso: maschile'
  T['Gender == 1'] = 'Sesso: femminile'
  T['Health >= 220'] = 'Salute >= 220'
  T['Health >= 230'] = 'Salute >= 230'
  T['Intelligence >= 50'] = 'Intelligenza >= 50'
  T['Intelligence >= 70'] = 'Intelligenza >= 70'
  T['Intelligence >= 90'] = 'Intelligenza >= 90'
  T['Level 5 or lower'] = 'Livello 5 o inferiore'
  T['Level >= 1'] = 'Livello >= 1'
  T['Level >= 20'] = 'Livello >= 20'
  T['Level >= 3'] = 'Livello >= 3'
  T['Level >= 4'] = 'Livello >= 4'
  T['Level >= 40'] = 'Livello >= 40'
  T['Level >= 6'] = 'Livello >= 6'
  T['Member of Blades'] = 'Membro: Lame'
  T['Member of East Empire Company'] = "Membro: Compagnia dell'Impero Orientale"
  T['Member of Fighters Guild'] = 'Membro: Gilda dei Guerrieri'
  T['Member of Fighters Guild, rank Champion or higher'] =
    'Membro: Gilda dei Guerrieri, grado Champion o superiore'
  T['Member of Fighters Guild, rank Guardian or higher'] =
    'Membro: Gilda dei Guerrieri, grado Guardian o superiore'
  T['Member of Great House Hlaalu'] = 'Membro: Grande Casata Hlaalu'
  T['Member of Great House Hlaalu, rank Councilman or higher'] =
    'Membro: Grande Casata Hlaalu, grado Councilman o superiore'
  T['Member of Great House Hlaalu, rank House Brother or higher'] =
    'Membro: Grande Casata Hlaalu, grado House Brother o superiore'
  T['Member of Great House Hlaalu, rank House Father or higher'] =
    'Membro: Grande Casata Hlaalu, grado House Father o superiore'
  T['Member of Great House Hlaalu, rank Kinsman or higher'] =
    'Membro: Grande Casata Hlaalu, grado Kinsman o superiore'
  T['Member of Great House Hlaalu, rank Lawman or higher'] =
    'Membro: Grande Casata Hlaalu, grado Lawman o superiore'
  T['Member of Great House Redoran'] = 'Membro: Grande Casata Redoran'
  T['Member of Great House Redoran, rank Councilman or higher'] =
    'Membro: Grande Casata Redoran, grado Councilman o superiore'
  T['Member of Great House Redoran, rank House Brother or higher'] =
    'Membro: Grande Casata Redoran, grado House Brother o superiore'
  T['Member of Great House Redoran, rank House Father or higher'] =
    'Membro: Grande Casata Redoran, grado House Father o superiore'
  T['Member of Great House Redoran, rank Kinsman or higher'] =
    'Membro: Grande Casata Redoran, grado Kinsman o superiore'
  T['Member of Great House Redoran, rank Lawman or higher'] =
    'Membro: Grande Casata Redoran, grado Lawman o superiore'
  T['Member of Great House Telvanni'] = 'Membro: Grande Casata Telvanni'
  T['Member of Great House Telvanni, rank Lawman or higher'] =
    'Membro: Grande Casata Telvanni, grado Lawman o superiore'
  T['Member of Great House Telvanni, rank Master or higher'] =
    'Membro: Grande Casata Telvanni, grado Master o superiore'
  T['Member of Great House Telvanni, rank Mouth or higher'] =
    'Membro: Grande Casata Telvanni, grado Mouth o superiore'
  T['Member of Great House Telvanni, rank Spellwright or higher'] =
    'Membro: Grande Casata Telvanni, grado Spellwright o superiore'
  T['Member of Great House Telvanni, rank Wizard or higher'] =
    'Membro: Grande Casata Telvanni, grado Wizard o superiore'
  T['Member of Imperial Cult'] = 'Membro: Culto Imperiale'
  T['Member of Imperial Cult, rank Acolyte or higher'] = 'Membro: Culto Imperiale, grado Acolyte o superiore'
  T['Member of Imperial Cult, rank Disciple or higher'] =
    'Membro: Culto Imperiale, grado Disciple o superiore'
  T['Member of Imperial Cult, rank Initiate or higher'] =
    'Membro: Culto Imperiale, grado Initiate o superiore'
  T['Member of Imperial Cult, rank Oracle or higher'] = 'Membro: Culto Imperiale, grado Oracle o superiore'
  T['Member of Imperial Legion'] = 'Membro: Legione Imperiale'
  T['Member of Imperial Legion, rank Knight Protector or higher'] =
    'Membro: Legione Imperiale, grado Knight Protector o superiore'
  T['Member of Imperial Legion, rank Knight of the Garland'] =
    'Membro: Legione Imperiale, grado Knight of the Garland'
  T['Member of Mages Guild'] = 'Membro: Gilda dei Maghi'
  T['Member of Mages Guild, rank Conjurer or higher'] = 'Membro: Gilda dei Maghi, grado Conjurer o superiore'
  T['Member of Mages Guild, rank Evoker or higher'] = 'Membro: Gilda dei Maghi, grado Evoker o superiore'
  T['Member of Mages Guild, rank Journeyman or higher'] =
    'Membro: Gilda dei Maghi, grado Journeyman o superiore'
  T['Member of Mages Guild, rank Master Wizard or higher'] =
    'Membro: Gilda dei Maghi, grado Master Wizard o superiore'
  T['Member of Mages Guild, rank Warlock or higher'] = 'Membro: Gilda dei Maghi, grado Warlock o superiore'
  T['Member of Mages Guild, rank Wizard or higher'] = 'Membro: Gilda dei Maghi, grado Wizard o superiore'
  T['Member of Morag Tong'] = 'Membro: Morag Tong'
  T['Member of Morag Tong, rank Exalted Master or higher'] =
    'Membro: Morag Tong, grado Exalted Master o superiore'
  T['Member of Morag Tong, rank Grandmaster or higher'] = 'Membro: Morag Tong, grado Grandmaster o superiore'
  T['Member of Morag Tong, rank Master or higher'] = 'Membro: Morag Tong, grado Master o superiore'
  T['Member of Morag Tong, rank Thrall or higher'] = 'Membro: Morag Tong, grado Thrall o superiore'
  T['Member of Temple'] = 'Membro: Tempio'
  T['Member of Temple, rank Adept or higher'] = 'Membro: Tempio, grado Adept o superiore'
  T['Member of Temple, rank Curate or higher'] = 'Membro: Tempio, grado Curate o superiore'
  T['Member of Temple, rank Disciple or higher'] = 'Membro: Tempio, grado Disciple o superiore'
  T['Member of Temple, rank Diviner or higher'] = 'Membro: Tempio, grado Diviner o superiore'
  T['Member of Temple, rank Master or higher'] = 'Membro: Tempio, grado Master o superiore'
  T['Member of Thieves Guild'] = 'Membro: Gilda dei Ladri'
  T['Merchantile >= 40'] = 'Commercio >= 40'
  T['Merchantile >= 60'] = 'Commercio >= 60'
  T['Merchantile >= 80'] = 'Commercio >= 80'
  T['Reputation >= 50'] = 'Reputazione >= 50'
  T['Speechcraft >= 30'] = 'Eloquenza >= 30'
  T['Speechcraft >= 50'] = 'Eloquenza >= 50'
  T['Vampire == 1'] = 'Sei un vampiro'
end
M.regions = {}
do
  local T = M.regions
  T['Ascadian Isles Region'] = 'Regione delle Ascadian Isles'
  T['Ashlands Region'] = 'Regione delle Ashlands'
  T["Azura's Coast Region"] = 'Regione della Costa di Azura'
  T['Bitter Coast Region'] = 'Regione della Bitter Coast'
  T['Grazelands Region'] = 'Regione delle Grazelands'
  T['Molag Amur Region'] = 'Regione di Molag Amur'
  T['Mournhold Region'] = 'Regione di Mournhold'
  T['Red Mountain Region'] = 'Regione di Red Mountain'
  T['Sheogorad Region'] = 'Regione di Sheogorad'
  T['Solstheim, Brodir Grove Region'] = 'Solstheim, Regione di Brodir Grove'
  T['Solstheim, Felsaad Coast Region'] = 'Solstheim, Regione della costa di Felsaad'
  T['Solstheim, Hirstaang Forest'] = 'Solstheim, Foresta di Hirstaang'
  T['Solstheim, Isinfier Plains'] = 'Solstheim, Piane di Isinfier'
  T['Solstheim, Moesring Mountains'] = 'Solstheim, Monti Moesring'
  T['Thirsk Region'] = 'Regione di Thirsk'
  T['West Gash Region'] = 'Regione di West Gash'
end
M.topicInfo = {}
do
  local T = M.topicInfo
  T['1000-drake pledge'] = '24327223743162511959'
  T['about my family'] = '2539043763107130609'
  T['absurd notion'] = '2336626427211545337'
  T['accompany you'] = '2682512249265228814'
  T['adamantium armor'] = '117521593821444478'
  T['add fire'] = '1902315279187616752'
  T['addhiranirr'] = '92883195733039123'
  T['adraria vandacia'] = '604202253078327746'
  T['advancement'] = '2796421667402826914'
  T['aesliip'] = '2661814100341231315'
  T['ahemmusa nerevarine'] = '183557536996218764'
  T['ahnassi'] = '28803227101115229726'
  T['ahnia'] = '23178191041217228903'
  T['aid a poor argonian'] = '5596160032549621512'
  T['aiding me'] = '1198821995279888290'
  T['alchemical formulas'] = '26010153641561725387'
  T['ald velothi'] = '83172224776130996'
  T['all the problems out there'] = '7253154481398616761'
  T['alms for the poor'] = '18853478199388158'
  T['altmer'] = '19314305732467947'
  T['altmer trainers'] = '2080483792882917730'
  T['amulet of ashamanu'] = '145351405091549046'
  T['amulet of unity'] = '15819209241060928312'
  T['an errand for you'] = '223631120519718084'
  T["anareren's devil tanto"] = '141097491317022'
  T['ancestral burial tombs'] = '22740284191090024659'
  T['ancestral tomb'] = '3261911888271042070'
  T['andasreth'] = '18164134072046025127'
  T['andrano ancestral tomb'] = '1091431135261045346'
  T['anes vendu'] = '18282305761257212117'
  T['annoying fool'] = '29324731118607449'
  T['anonymous writer'] = '16163305779004195'
  T['antecedents of dwemer law'] = '10228523674922289'
  T['antonius nuncius'] = '41399997211571207'
  T['anumidium'] = '4324141266358109'
  T['apographa'] = '22365249941864310790'
  T['apologies'] = '3682258062850715304'
  T['apology from gadayn'] = '164191972610637287'
  T['arch-mage'] = '36622168230729808'
  T['arethan mandas'] = '59169665234742575'
  T['armed escort'] = '298895681609520594'
  T['armor repair debts'] = '2138942642793929072'
  T['arrange a meeting'] = '13510216552649118339'
  T['asciene rane'] = '1392327964637821771'
  T['ash ghoul'] = '296718227730327448'
  T['ash statue'] = '897415265175130814'
  T['ash yams'] = '20678115821225727170'
  T['ashimanu mine'] = '27411300681963417023'
  T['ashlanders'] = '169562763275484215'
  T['ashstorms in mournhold'] = '16142421669897694'
  T['aspect and uncertain parents'] = '1426926134384111555'
  T['assantus hansar'] = '3590442825469591'
  T['assassin would attack'] = '2619626622184621791'
  T['assassinated'] = '226023593226057884'
  T['assernerairan'] = '22997706194302552'
  T['assignment'] = '21442174642482515647'
  T['assist'] = '69743063319895931'
  T['assist you'] = '1379215723152159737'
  T['athyn sarethi'] = '20542384186359985'
  T['attack on a guar hide trader'] = '295522156660626532'
  T['attack on guar hide trader'] = '295522156660626532'
  T['attack on the imperial fort'] = '18291215111498823645'
  T['attacked while sleeping'] = '12209570617068966'
  T['attract more settlers'] = '7984216862523425252'
  T['available for hire'] = '180439746220217800'
  T['back for another round'] = '24466270221780819366'
  T['background'] = '31285247721166026012'
  T['backup plan'] = '172327200121925816'
  T['bad people'] = '42482119487863166'
  T['bal molagmer'] = '26301293161474010072'
  T['baladas'] = '2145027261323703623'
  T['balmora'] = '170572976442710089'
  T['banden indarys'] = '478166382114232658'
  T['bandit nearby'] = '3081131253116599307'
  T['bandits in suran'] = '2079521272787732564'
  T["barbarian's sad tale"] = '191342994444195886'
  T["barilzar's mazed band"] = '4351258781176015618'
  T['baslod'] = '223453039296044114'
  T['bastard ashlanders'] = '5531264002817717188'
  T['be of some use'] = '61247831742318017'
  T['beast must be stopped'] = '1307729941889517608'
  T['become an adventurer'] = '10847146571599122168'
  T['beden giladren'] = '2443424536883314001'
  T['been infected'] = '605190083225324351'
  T['belan makes the leaflets'] = '2606582081921021143'
  T['bels uvenim'] = '1892120318932723612'
  T["beluelle's silver bowl"] = '123094218728210030'
  T['bethamez'] = '21250289262982410476'
  T['bit of help'] = '1231127201388311321'
  T['bitter cup'] = '81581064827739327'
  T['bivale teneran'] = '239167611342921001'
  T['black dart gang'] = '13713322272732317010'
  T['black jinx'] = '258030180245451464'
  T['blades apprentice'] = '1010328727326818700'
  T['bloodbath'] = '305841595426487649'
  T['bloody lies'] = '1740610969133214148'
  T['blueprints'] = '8002247802714130809'
  T["boethiah's pillow book"] = '9525116802602111359'
  T['bolvyn venim'] = '27137308752017710760'
  T['boots of the apostle'] = '7510246052564832378'
  T['booze'] = '199715231049310802'
  T['bounty'] = '332611849223094322'
  T['bralen carvaren'] = '1210182061964819402'
  T["brallion's ring"] = '4238270821071427189'
  T['breeding netch'] = '2511519096284397713'
  T['brilnosu llarys'] = '20802310122905011178'
  T['brood of lord irarak'] = '1098044641198410150'
  T['brother in need'] = '13609269541783720976'
  T['bureaucracy'] = '2224711222298521084'
  T['business'] = '20963185872032015548'
  T['business partner'] = '1299818210450917823'
  T['caius cosades'] = '20372057273332064'
  T['caldera ebony mines'] = '240069588124013849'
  T['camonna tong'] = '14807917288444646'
  T['careless travelers'] = '33010797316628781'
  T['caryarel'] = '22462173461938525337'
  T['cassius olcinius'] = '31469430572663846'
  T['cast that spell'] = '1927731052240797090'
  T['castle karstaag'] = '28183214392602821366'
  T['catch some slaughterfish'] = '1557846653087023795'
  T['causing problems'] = '643514478144145764'
  T['cave rat'] = '1373217258705328919'
  T['census and excise agent'] = '8622962508027069'
  T['ceramic bowl'] = '143602792842043915'
  T['change her luck'] = '3188110543824626258'
  T['chimarvamidium'] = '7967257031745615915'
  T['chores'] = '3020412033189484199'
  T['chronicles of nchuleft'] = '2951510500150015041'
  T['chrysamere'] = '18533321852598013334'
  T['clay-brained nord'] = '3103123602944418742'
  T['cleaver of st. felms'] = '25201251371378727023'
  T['cloudcleaver'] = '9126137691851022437'
  T['code book'] = '19824177531142629010'
  T['coded message'] = '14907237482778020549'
  T['collector'] = '2311161141269921179'
  T['compassion'] = '1996065662610329587'
  T['compensation'] = '1637761982177931739'
  T['competition'] = '2258216575441922351'
  T['conjuration expert'] = '102361280251481491'
  T['conspiracy against the emperor'] = '10059168633212818068'
  T['control the ordinators'] = '1053715775136832877'
  T['convinced my son'] = '2644813540383817125'
  T['corprus disease'] = '23639108742988324234'
  T['corprus stalker'] = '21544562309526795'
  T['corprus victims'] = '1467992021035227056'
  T['corruption'] = '26120146972871926459'
  T['counsel'] = '287577552860613661'
  T['counsel of sul-matuul'] = '40578834989622568'
  T['courtesy'] = '1953354682713416801'
  T['credentials'] = '16308231382007919299'
  T['crew has failed me'] = '1543524373184712036'
  T['crimson plague'] = '3027331034519626179'
  T['crosier of st. llothis'] = '26222170711033919771'
  T['cunius pelelius'] = '181181347727546403'
  T['cure blight'] = '171061544681826985'
  T['cure disease potion'] = '905612119606851'
  T['cure skooma addict'] = '265023107688328478'
  T['curse of dagoth ur'] = '28951235932104245'
  T['daedra skin'] = '626330163484113756'
  T['dagoth brandy'] = '1077130385364227457'
  T['dagoth tanis'] = '10084316391314629090'
  T['dagoth ur'] = '14148643117627102'
  T['dahrk mezalf'] = '2478714652731015772'
  T['dandsa'] = '275344075627317805'
  T['dangerous trip'] = '30315275591875210745'
  T['dark brotherhood'] = '100473047913081416'
  T['dark business'] = '3129392061652731795'
  T['darts of judgement'] = '253522969535623419'
  T['death of the horkers'] = '1602531779484757'
  T['debt money'] = '194112542032469572'
  T['debt to pay'] = '6607131942262019218'
  T['decision'] = '96263195263629694'
  T['defeat dagoth ur'] = '1953121723209921247'
  T['deliver the payment'] = '1499031200718225917'
  T['deliver the potion'] = '957510438114732399'
  T['delivery for llaalam dredil'] = '8821218292437615716'
  T['delvam andarys'] = '198642015546015508'
  T['delyna mandas'] = '1917030057390231850'
  T['detect creatures potion'] = '164524821272239103'
  T['diamond'] = '14032238021023711406'
  T['die like a warrior'] = '92389111277639271'
  T['dilborn'] = '680331054211436846'
  T['disappearance of the dwarves'] = '262792804229627712'
  T['discontent in the temple'] = '3061732459285127428'
  T['discovery'] = '2031219269994318440'
  T['disloyalty among the guards'] = '2004131462269438308'
  T['dissapla mine'] = '31160165801759211286'
  T['dissident priests'] = '90545112261530298'
  T['distract the guard'] = '1551510542703230506'
  T['disturbing information'] = '2052928225302921166'
  T['divine intervention'] = '5080143422909823943'
  T['divine intervention scrolls'] = '133612291843529903'
  T['divine metaphysics'] = '2272040503210818856'
  T['do me a favor'] = '1059528040223128969'
  T['doing some business'] = '32475177602518519027'
  T['donate 500 drakes'] = '2097528165111130958'
  T['donate cyrodilic brandy'] = '24456497358673462'
  T["drake's pride"] = '2145425348324619427'
  T['dram bero'] = '11267200122771531096'
  T['drastic measures'] = '2173313512850310823'
  T['dreams and visions'] = '6104246921143712024'
  T['drinar varyon'] = '32226176311314830510'
  T['drink away'] = '2545215469614928165'
  T["dro'sakhar"] = '2273119457622526861'
  T['droth dagger'] = '1624527493102516439'
  T['drulene falen'] = '107193086989225800'
  T['dry fort'] = '232673708231219126'
  T['duel'] = '101011560431457346'
  T['dunirai caverns'] = '149801966424020181'
  T['dura gra-bol'] = '1315817146980114093'
  T['duties'] = '1729913769476329813'
  T['duty'] = '2154429080250047345'
  T['dwarven limeware'] = '249493202032721949'
  T['dwemer animunculi'] = '2669115851278242069'
  T['dwemer artifacts'] = '1911025251312228169'
  T['dwemer battle shield'] = '1860927287954315624'
  T['dwemer boots'] = '11310263561489620560'
  T['dwemer goblet'] = '12110311893013414604'
  T['dwemer language'] = '2099524978108755870'
  T['dwemer piece'] = '264121530229865298'
  T['dwemer tube'] = '23780154241691614441'
  T['ebony armor'] = '29201284541475918122'
  T['ebony mail'] = '2121520152675421911'
  T['ebony trade'] = '73312833611087136'
  T['edgy'] = '2110454261754829984'
  T['egg mining'] = '2637812803295831604'
  T['egg of time'] = '2026430241122548226'
  T['egg poachers'] = '6773155293010824296'
  T['eggmine'] = '7303132632473122520'
  T['elanande'] = '4037281022886126308'
  T['elberoth'] = '20441198903816337'
  T['elbert nermarc'] = '571330019848219892'
  T['elith-pal mine'] = '288922933456666301'
  T['elone'] = '8189320552006926953'
  T['elven ancestry'] = '73568883172923504'
  T['embezzled funds'] = '80754844312411190'
  T['enchantment'] = '26937280761915621216'
  T['end of times'] = '307116005277014479'
  T['engaer'] = '63745851461018789'
  T['engar ice-mane'] = '205974650243422228'
  T['ensure our success'] = '33121380253777860'
  T['equipment'] = '173913733139984782'
  T['erabenimsun nerevarine'] = '2474023659324475839'
  T['errand'] = '288918185757411443'
  T['erroneous documents'] = '6220231571311115105'
  T['escape'] = '1511919980298518197'
  T['escape from cultists'] = '2446212823104645957'
  T['escort'] = '2787118627358723517'
  T['essential supplies'] = '25281185372478627323'
  T['estate'] = '82322042238015790'
  T['eternal wakefulness'] = '22813145269358705'
  T['ethal seloth'] = '8913202573267231606'
  T['evidence of conspiracy'] = '2943615344769027125'
  T['evidence of corruption'] = '1055416741058315531'
  T['excavation report'] = '130047342226573905'
  T['explanation'] = '1528423784974317322'
  T['explore together'] = '123233179153245831'
  T['exquisite shoes'] = '8014268033164926233'
  T['extra payment'] = '159662259130238840'
  T['eydis fire-eye'] = '172029969243517829'
  T['eye of the needle'] = '514147192365320330'
  T['failed in our quest'] = '427228952896820789'
  T['fake soul gem'] = '4976244511819622984'
  T['false gods'] = '411894133082222078'
  T['false incarnate'] = '29734213442724123767'
  T['family crest'] = '1318722250291721515'
  T['family heirlooms'] = '36289612230810856'
  T["fargoth's hiding place"] = '88631762947825776'
  T['farvyn oreyn'] = '29218143373270011561'
  T['fast eddie'] = '36492714322234116'
  T["father's amulet"] = '1307855232072227075'
  T['favor'] = '266351095457551500'
  T['fedris tharen'] = '22756156191232620'
  T["felen maryon's staff"] = '1047476964612360'
  T['festering witch'] = '2763820566258111868'
  T['fight me'] = '27319242181131618799'
  T['fight my champion'] = '29068919923063464'
  T['fight through'] = '31349130311423327956'
  T['fight together'] = '20346204972850912813'
  T['filthy lizard'] = '788124170173441370'
  T['final questions'] = '2571748642982115907'
  T['find our way'] = '2476326893296078206'
  T['find the captain'] = '46301907810277546'
  T['fire and faith'] = '260551696074030628'
  T['flesh made whole'] = '2126929372337219181'
  T['flin'] = '30120308861557115251'
  T['flowers'] = '15190141021775821033'
  T['fons beren'] = '940247173197116552'
  T['food and drink'] = '278772356180906548'
  T['forge the blade'] = '21502324831334826970'
  T['forged land deed'] = '111723425101266659'
  T['fork of horripilation'] = '2542131431752713556'
  T['found dead'] = '216768793141223076'
  T["founder's helm"] = '204892144858615534'
  T['four corners'] = '85761739158131290'
  T['four smugglers'] = '218815622763318246'
  T['fourth trial'] = '6287125583265526398'
  T["friend's bookstore"] = '2061188022966727680'
  T['friendly wager'] = '7546307851172928459'
  T['further assistance'] = '9805145802245724869'
  T['galasa uvayn'] = '161895937281871758'
  T["galur rithari's papers"] = '7104163042119422624'
  T['gambolpuddy'] = '7845286491425821777'
  T['game of shells'] = '67064490254354737'
  T['game rats'] = '17500308341805313254'
  T['gateway haunting'] = '220207212153138530'
  T['gedna relvel'] = '22085548745848909'
  T['generous pledge'] = '24327223743162511959'
  T['geon auline'] = '19163106472196721469'
  T['get me out'] = '1910828842270183680'
  T['get rid of him'] = '18398208342280023944'
  T['get that contract'] = '217772183310916781'
  T['get upstairs'] = '1941822209192246392'
  T['giant bull netch'] = '651543032975627186'
  T['gildan'] = '963216702824014293'
  T["girith's guar hides"] = '31430220782394327972'
  T['glass armor'] = '1753110833182108840'
  T['go fishing'] = '2819428756258831443'
  T['go free'] = '2112269131757221074'
  T['go with you'] = '315296961007521657'
  T['goblin army'] = '487528561775030244'
  T['gold kanet flower'] = '191357945195430247'
  T['golena sadri'] = '2110088442093314536'
  T['gone missing'] = '1679304871480331162'
  T['goval ralen'] = '59809181197121642'
  T['grandmaster'] = '888737321202418321'
  T["grandmaster's retort"] = '1857689260431831'
  T['graring'] = '141679553288525324'
  T['greater purpose'] = '29842256181166017895'
  T['grew old'] = '3258053912282825504'
  T['grove'] = '1953925123536530804'
  T['guar hide shipment'] = '11082198441326114665'
  T['guar hides'] = '157596102512713237'
  T['guarskin drum'] = '194628832854511441'
  T['guild dues'] = '5554327322441623692'
  T['guril retheran'] = '253982127393952961'
  T['had my revenge'] = '206199461851720931'
  T['haj-ei'] = '20208306532946321830'
  T['hannat zainsubani'] = '204882359639141175'
  T['hassour'] = '16186187232437826792'
  T['held prisoner'] = '252783019320518892'
  T['help a poor pilgrim'] = '18841244891597816788'
  T['help me'] = '1822523079911950'
  T['help shunari'] = '104727280798029011'
  T['help us fight'] = '291602494131264362'
  T['her hands'] = '27777314393253622461'
  T['her profession'] = '23130724226028218'
  T['hides his eyes is haj-ei'] = '18532298121074631179'
  T['hire a wizard'] = '20056111982881732606'
  T['hire an explorer'] = '29691247171687613591'
  T['hire guards'] = '23826453195821891'
  T['his saber'] = '174222919029913354'
  T['history books'] = '23345157991826127550'
  T['hlaalu councilors'] = '291762421118566037'
  T['hlaalu hortator'] = '298067796324716060'
  T['hlervu locket'] = '2436329922181731048'
  T['hlormar'] = '6214273581581826775'
  T['holy place'] = '184785664582518059'
  T['honthjolf'] = '17800272171933632584'
  T['hope of escape'] = '334760582671918832'
  T['hospitality papers'] = '15866309532730625261'
  T['hostile mudcrabs'] = '2892831394170643924'
  T['house telvanni'] = '149583057249028990'
  T["hrundi's woman"] = '955617456775519810'
  T["huleen's hut"] = '20148464162028183'
  T["hunter's plan"] = '3071122502250459764'
  T['husband was murdered'] = '15039233462678614391'
  T['idroso vendu'] = '8913202573267231606'
  T['ienith'] = '589526253142388710'
  T['ihinipalit'] = '15056236732001914979'
  T['ilnori faustus'] = '22994285112239929504'
  T['ilunibi shrine'] = '2496610693542231715'
  T['imperial matter'] = '403914234323723754'
  T['inanius egg mine'] = '1904620615887414253'
  T['information gathering'] = '1169290472039916356'
  T['initiation rite'] = '798277064645198'
  T['investigate a crime'] = '156293051273478360'
  T['investigate the disturbance'] = '13337227452428020193'
  T["itermerel's notes"] = '281951452092615360'
  T['jewels'] = '3246023492512728471'
  T['jobs'] = '3304234993260222307'
  T['jocien ancois'] = '28039319222421214231'
  T['join our cause'] = '3250848271566021940'
  T['join the council'] = '16951298402629024787'
  T['join the imperial cult'] = '2585332132899910599'
  T['join the morag tong'] = '1672228472121934760'
  T['join the royal guards'] = '23604239301151429151'
  T['join us'] = '156328139317187146'
  T['joncis dalomax'] = '18031287202092918345'
  T['juicedaw feather ring'] = '90852076372625148'
  T['kagouti'] = '2967828969255723460'
  T['kagouti den'] = '1617913282209311210'
  T["kagrenac's journals"] = '363222484272530665'
  T["kagrenac's planbook"] = '725311865685757'
  T['karrod'] = '125921085894130037'
  T['karstangz-bcharn'] = '11288317631552513275'
  T['khajiit'] = '295234816246867566'
  T['kharag gro-khar'] = '5135287642595727737'
  T['kill me'] = '23967208972677224599'
  T['killed by your kind'] = '2749711022211083083'
  T['kindly redguard'] = '888613916393018165'
  T["king llethan's death"] = '794754106717220'
  T['kiss'] = '2521766932062316625'
  T['kjeld'] = '17482286171379830385'
  T['know my husband'] = '2808077562358230196'
  T['koal cave'] = '31579256291980919993'
  T['lady in distress'] = '10718714332459322'
  T['land deed'] = '28477173912627218819'
  T['larrius varro'] = '1976331762827310505'
  T['latest rumors'] = '6923112947019593'
  T['leaflet'] = '1257214170202691606'
  T['learn more about the attacks'] = '13081256672324114807'
  T['leave vivec city'] = '2571219538167074711'
  T['lesson in power'] = '11508263819450846'
  T['lette'] = '2347828951792628035'
  T['lifeless one'] = '27244228822679317120'
  T['line of work'] = '21541118321089624775'
  T['little advice'] = '2611027953307205476'
  T['little secret'] = '124974922249611126'
  T['little story'] = '10487264542732116629'
  T['looks like tarvus'] = '28382180941312210499'
  T['lorbumol gro-aglakh'] = '419314420283384079'
  T['lord irarak'] = '13904176242290924464'
  T["lord's mail"] = '6618179852210128456'
  T['losing a new customer'] = '2502455282139131423'
  T['lost kogoruhn'] = '302742234350549193'
  T['lost prophecies'] = '2619330914230387314'
  T['love letter'] = '9208160352001232312'
  T["lucan's shipment"] = '2814559022850731348'
  T['lugrub gro-ogdum'] = '2499839573515549'
  T['maar gan'] = '4291603098312320'
  T['mabrigash'] = '2398977363820583'
  T['mad hermit'] = '12183253001855532391'
  T['made invisible'] = '22968129811135110534'
  T['madura seran'] = '854610607761931976'
  T["maiden's token"] = '208093104199499030'
  T['make a deal'] = '14337273261010026742'
  T['make it safe'] = '361921234262745713'
  T['making a deal'] = '27049231571584021920'
  T['marsus tullius'] = '1582818284250414443'
  T["marsus tullius' hides"] = '1582818284250414443'
  T['master thief'] = '272228573618720353'
  T['material gains'] = '1243815991029010317'
  T['mathis dalobar'] = '837124045333916612'
  T['mathyn bemis'] = '11728214551281420013'
  T['maurrie aurmine'] = '18467256072786617284'
  T["maurrie's glove"] = '2330831989973316120'
  T["maurrie's jewels"] = '3246023492512728471'
  T['mavon drenim'] = '1667870252344816433'
  T['mead hall business'] = '3222013492445325239'
  T['meet someone new'] = '2340109093080931974'
  T['meet the archcanon'] = '2763538231500206'
  T['merta'] = '14033221161550124909'
  T['messenger'] = '10492314988691336'
  T['mirisa never returned'] = '6391326961312014944'
  T['missing hand'] = '15483227322906913509'
  T['missing silver bowl'] = '3220717647633128828'
  T['mistress therana'] = '2789416162641318477'
  T['misuse it'] = '10044103771892030405'
  T['moon sugar investigation'] = '5554153612468918286'
  T['moon-and-star'] = '15768297661664816899'
  T['morale has been low'] = '26577323112283225245'
  T['morrowind history'] = '31831207152653332496'
  T['morvayn manor'] = '227435610686626587'
  T['mossanon'] = '5001165173158213456'
  T['mount kand'] = '13349528327226309'
  T['mouth'] = '30012123941681426245'
  T['mouth of the cave'] = '1525730953857510032'
  T['movis darys'] = '161785176720129674'
  T['much to atone for'] = '4615203871510729869'
  T['muck'] = '29192195712933023503'
  T['mudan-mul egg mine'] = '13951190932475731227'
  T['muddled'] = '30448140721617019032'
  T['murder of processus vitellius'] = '321671945225437535'
  T["murderer's description"] = '2830442713314981'
  T['murderous outlaws'] = '1915129571230053201'
  T['murudius flaeus'] = '638821392390214347'
  T['museum of artifacts'] = '31090275961975317592'
  T['mushrooms'] = '2599357752391912393'
  T['must act'] = '1984363691010128667'
  T['must be cleansed'] = '16030276502417825843'
  T['must be stopped'] = '5011294721301725275'
  T['must get home'] = '1346910058101422147'
  T['my airship'] = '43758722053027926'
  T['my collection'] = '4187652432496126'
  T['my friend'] = '5607194882299732557'
  T['my glove'] = '9247199701826111512'
  T['my husband'] = '21913211202890123078'
  T['my imprisonment'] = '668886872354931319'
  T['my judgement'] = '2252210634255823777'
  T['my locket'] = '6086255182550620740'
  T['my only friend'] = '49258192596714542'
  T['my own problems'] = '30933148762572015263'
  T['my story'] = '9090145591785413729'
  T['my unfortunate brother'] = '8100438141326000'
  T['myn dhrur'] = '2978479209707870'
  T['mythopoeic enchantments'] = '24468292803119319792'
  T['nads tharen'] = '8202149042713212257'
  T['nalvilie saren'] = '949497961969428025'
  T['nalvyna sarinith'] = '64203837122239076'
  T['name is unimportant'] = '202192173398937963'
  T['name you nerevarine'] = '212441521742418353'
  T['nchuleft'] = '1050229730214181415'
  T['nchuleftingth'] = '30149342957665081'
  T['nchurdamz'] = '9195317552314821510'
  T['necromancers'] = '1771327817254703194'
  T['necromancy'] = '173721191397023906'
  T['need'] = '16141241131273120260'
  T['need wives'] = '2807467109238591'
  T['nerano manor'] = '3701102661900723915'
  T['nerer beneran'] = '191217264158619624'
  T['nerevar'] = '31650111442429118517'
  T['nerevarine'] = '497629294140376717'
  T['nerevarine cult'] = '5662240352721728034'
  T['nerevarine prophecies'] = '7363218522289716027'
  T['new clothes'] = '36537283597219742'
  T['new play'] = '7101222872264716142'
  T['new recruits'] = '12366207102559928084'
  T['new-shoes bragor'] = '2691820839186609562'
  T['nice present'] = '224556293123381480'
  T['nine-toes'] = '30183198372594919477'
  T['nord village'] = '2667819882822310011'
  T['nord woman'] = '3190416226829188'
  T['not his real name'] = '378827494105215493'
  T['not the one'] = '254753852702421420'
  T['note from bashuk'] = '7466327432458532550'
  T['note from bugrol'] = '2315126544231858736'
  T['note from ernil'] = '8172272613189828252'
  T['note from nelos'] = '2829522118217825567'
  T['nothing could be better'] = '11890323041436530010'
  T['odaishah yasalmibaal'] = '185655039131626073'
  T['odirniran'] = '1845781701148113995'
  T['official matter'] = '32017246936863611'
  T['old blue fin'] = '15351327632079127551'
  T["old man's anguish"] = '12158155531868129447'
  T['ominous signs'] = '15628193861261426220'
  T['one more task'] = '16522287571872312706'
  T['one thing further'] = '6541224493213219367'
  T["oracle's quests"] = '144639881200232761'
  T['orcs at a daedric ruin'] = '17551309881956830497'
  T['orders'] = '2090431221919117613'
  T['ordinators have failed'] = '284814946197612674'
  T['oreyn bearclaw'] = '262414732219459819'
  T['orphan of arnesia'] = '20835245682093714155'
  T['our enemy'] = '346031212707530374'
  T['overdue payment'] = '32147262272102422806'
  T['owe me money'] = '12702298852038222342'
  T['pants'] = '8615663153723166'
  T['particular item'] = '414645092472315247'
  T['pass the test'] = '309174525291904929'
  T['people cannot read'] = '1733254642009716012'
  T['personal vengeance'] = '2056330183302113826'
  T['pick axes'] = '13777963420716707'
  T['plan'] = '12418299592592317393'
  T['plan to serve me'] = '16276279542531830053'
  T['please the all-maker'] = '2749520910868810387'
  T['plot'] = '2320847242466921805'
  T['potion'] = '15488233542752612417'
  T['potion of cure common disease'] = '10170247351350624353'
  T['potion recipe'] = '2757166561925818522'
  T['prelude'] = '1444219234163709208'
  T['present'] = '90098216319059077'
  T['pressing business'] = '843215059274174023'
  T['prices are a bit high'] = '28009251562031024030'
  T["processus' ring"] = '132381979266658957'
  T['progress of truth'] = '674262862325718452'
  T['promoted to operative'] = '2114127706259639893'
  T['proof'] = '28029214682771030601'
  T['proper authorization'] = '30608182281366221362'
  T['proposition'] = '5184237901321513008'
  T['protect barenziah'] = '14621163341000426850'
  T['prove your strength'] = '12121272521404025336'
  T['prove your wisdom'] = '4227200423022818518'
  T['pudai egg mine'] = '30688139953226211452'
  T['pyroil tar'] = '20800164032569316370'
  T['quarra blood potion'] = '1675511975201230755'
  T['rabinna'] = '486556011656210881'
  T['ragash gra-shuzgub'] = '2915623406106918097'
  T['ralen hlaalo'] = '1457720140491219752'
  T['ralen tilvur'] = '32448320552425730362'
  T["rasha's shirts"] = '4398001642310675'
  T['rat infestation'] = '286249991299529386'
  T['raw materials'] = '3220021953679228145'
  T['raynasa rethan'] = '264238851038814188'
  T['ready to go'] = '2532031899315718403'
  T['recruit some miners'] = '31481326321608422602'
  T['redas tomb'] = '7491153122350620021'
  T['redoran cooking secrets'] = '2803814228427516'
  T['redoran councilors'] = '313867236248843459'
  T['redoran hortator'] = '644392992292611115'
  T['redoran master helm'] = '25633151693140617565'
  T['reeh-jah'] = '29149262761479023067'
  T['relam arinith'] = '215733096575319625'
  T['rels tenim'] = '1054520043147619122'
  T['rent and taxes'] = '1509231550499427378'
  T['repair my bots'] = '26701409899124786'
  T['report'] = '15097271261058031761'
  T['report to caius cosades'] = '1987530856903725209'
  T['respect house hlaalu'] = '931856961938321820'
  T['restore the power of the skaal'] = '100445432127576055'
  T['return your favor'] = '11534295138828240'
  T['reward'] = '19440298672556929048'
  T['reynel uvirith'] = '1304331594307123541'
  T['rid me of this unlife'] = '533721845842719046'
  T['riddle'] = '1812628789569222026'
  T['rigmor halfhand'] = '294588451987332653'
  T['rimintil'] = '1353924080408622944'
  T['ring'] = '3245423813243151497'
  T['ring in darkness'] = '12934243098927089'
  T['ring of equity'] = '16657149642242823302'
  T['ring of the wind'] = '19995174332597810918'
  T['ristaag'] = '26117263882304727628'
  T['rithleen'] = '1169687611517710353'
  T['ritual of the gifts'] = '393426861271606581'
  T['robbed me'] = '20763273143961623'
  T['robot arena'] = '15054228382056317142'
  T['roots'] = '541317710237612514'
  T['rufinus alleius'] = '679917671276097269'
  T['rules'] = '26164482857116358'
  T['running an errand'] = '274292533383316844'
  T['safe place'] = '2506946612893128418'
  T['sanctus shrine'] = '60769063282655868'
  T['sanguine balanced armor'] = '3020531837167412839'
  T['sanguine deep biting'] = '327162818482521907'
  T['sanguine denial'] = '674154801802524559'
  T['sanguine fleetness'] = '31021275302309512454'
  T['sanguine fluid evasion'] = '30194956196301748'
  T['sanguine glib speech'] = '127472892159423017'
  T['sanguine golden wisdom'] = '30194956196301748'
  T['sanguine green wisdom'] = '3020531837167412839'
  T['sanguine hewing'] = '378148362883618147'
  T['sanguine horny fist'] = '127472892159423017'
  T['sanguine impaling thrust'] = '327162818482521907'
  T['sanguine leaping'] = '3020531837167412839'
  T['sanguine martial craft'] = '674154801802524559'
  T['sanguine nimble armor'] = '3020531837167412839'
  T['sanguine red wisdom'] = '327162818482521907'
  T['sanguine safekeeping'] = '674154801802524559'
  T['sanguine silver wisdom'] = '674154801802524559'
  T['sanguine smiting'] = '30194956196301748'
  T['sanguine stalking'] = '327162818482521907'
  T['sanguine stolid armor'] = '3020531837167412839'
  T['sanguine sublime wisdom'] = '127472892159423017'
  T['sanguine sureflight'] = '327162818482521907'
  T['sanguine swiftblade'] = '378148362883618147'
  T['sanguine transcendence'] = '378148362883618147'
  T['sanguine transfiguring'] = '30194956196301748'
  T['sanguine unseen wisdom'] = '3020531837167412839'
  T['saprius entius'] = '5304159542364922173'
  T['sarano tomb'] = '15865178062262113089'
  T['sarayn sadus'] = '2749329124257632103'
  T['sargon'] = '29089101551222532221'
  T["saryoni's sermons"] = '2263911968445330526'
  T['say that again'] = '1732111579259325430'
  T['scared'] = '9834610729124059'
  T['scrap metal'] = '30513273241457424703'
  T['scrib jelly'] = '1539433321411228868'
  T['scroll'] = '1682848571679112884'
  T['sculptor'] = '13922325701797817131'
  T['sealed orders'] = '25341164732839914687'
  T['sealed report'] = '2460174521348913213'
  T['secret passage'] = '30965174272964617161'
  T['see my husband'] = '93917393130427581'
  T['seen anything'] = '4005274721648019481'
  T['seen him get angry'] = '1703384842895428632'
  T['seler favelnim'] = '2403636022325222352'
  T['selling off'] = '2969128699121477891'
  T['sensitive matters'] = '1053123401240582096'
  T['serve me'] = '1605629794349424573'
  T['service to our lady'] = '3095912007739921190'
  T['setting the prices'] = '21438159911183310319'
  T['seven trials'] = '93728737641024069'
  T['seven victims'] = '12528203581531321491'
  T['seventh trial'] = '667913681206439501'
  T['sevil'] = '2206382451871429663'
  T['share a care'] = '675710523272372743'
  T['share a gift'] = '117971235311411748'
  T['shipment of ebony'] = '189125915823032577'
  T['shipments stopped arriving'] = '362532767723326978'
  T['shirt and vest'] = '1589285712415113961'
  T['shishi'] = '2273622215745215611'
  T['shishi report'] = '2264113185113765599'
  T['shoes of st. rilms'] = '3356299751213721194'
  T['shrine of the dead'] = '1143028911208902181'
  T['shulk egg mine'] = '3009916962322256274'
  T['shurdan-raplay'] = '130134272615918876'
  T['silly song'] = '1972258172233232461'
  T['silver staff of shaming'] = '567632522863720191'
  T['sixth house'] = '24786265931023614933'
  T['sixth house base'] = '883622486114287813'
  T['sixth house cult'] = '1011126011849311346'
  T['sixth house servants'] = '1849614430326495910'
  T['sixth trial'] = '19883147782108323984'
  T['sjoring hard-heart'] = '2601311142807014922'
  T['sjorvar horse-mouth'] = '185161417613490273'
  T['skaal attack'] = '27904206931239217662'
  T['skin of the pearl'] = '110112860212483241'
  T['skooma pipe'] = '246726257187299582'
  T['slander'] = '12197115281836728675'
  T['slaughter'] = '138381380186356242'
  T['slave rebellion'] = '12221252512500912603'
  T['slavery'] = '2440965123064717614'
  T['sleepers'] = '1800316828321866805'
  T['sload soap'] = '1309268552924313700'
  T['smuggling raw ebony'] = '1287728712205243774'
  T['snow bear armor'] = '19687285231110129998'
  T['snow bears'] = '266835893170245266'
  T['snow wolf armor'] = '2721026021117127366'
  T['snow wolves'] = '2804023943275593227'
  T['solstheim'] = '2798917491184915920'
  T['some notorious thieves'] = '23322234183080623390'
  T['some presents'] = '605882651780015993'
  T['some research'] = '2825917023607604'
  T['some work'] = '3167635102034421974'
  T['someone killed'] = '1104444413038726341'
  T['something special'] = '2835389051537227090'
  T['sondaale of shimmerene'] = '19680231976348865'
  T['sorkvild the raven'] = '3076022391730410549'
  T['soscean'] = '2929819171493218297'
  T["sosia's offer"] = '30647273571651030033'
  T['south wall'] = '929928635506023643'
  T['sovor trandel'] = '14843235153159213783'
  T['special offers'] = '29950135741694612978'
  T['spell breaker'] = '156044058427417824'
  T['spell to cure disease'] = '287852786910279005'
  T['splendid armor'] = '1735615606132715643'
  T['spoken to eraldil'] = '347519186940419024'
  T['spriggans'] = '3126634002263314275'
  T['staff of magnus'] = '32078146102290132692'
  T['staff of the silver dawn'] = '1053881362062210014'
  T['stalhrim'] = '1126922898306423231'
  T['stole all my goods'] = '32452274732759623696'
  T['stolen book'] = '26583237742411730446'
  T['stolen reports'] = '7300276011471223511'
  T['strange devices'] = '26082108611162423596'
  T['strange man'] = '5450236161264522728'
  T['strong souls'] = '19389260531509322592'
  T['stronghold'] = '128111350625721310'
  T['stupid slaves'] = '17556321133049020413'
  T['sudanit mine'] = '1836922163495712218'
  T['sujamma'] = '1173828402961619074'
  T['suldreni salandas'] = '1025348241675312570'
  T['sunel hlas'] = '2041219568279462154'
  T['support on the council'] = '60374343133924659'
  T['surane leoriane'] = '20811492412079275'
  T['take over'] = '3732126002875911563'
  T['taken by cultists'] = '12283819899019726'
  T['taking cloudcleaver'] = '26332259411248911020'
  T['talk to a dwemer'] = '21490174462795716160'
  T['talos cult'] = '16659161031010627963'
  T['tarvyn faren'] = '34807678397810688'
  T['task'] = '1406841961381683'
  T['taunt the daedra'] = '1646375372901932545'
  T['taxes from gnisis'] = '69896061108197290'
  T['teeth of the wind'] = '29853163621318224312'
  T['tel fyr'] = '21305261013183016692'
  T['telvanni agents'] = '105593384169091353'
  T['telvanni bride'] = '1772430844181427661'
  T['telvanni councilors'] = '2531875621888917458'
  T['telvanni hortator'] = '7899193542304016090'
  T['telvanni spy'] = '325873048222706211'
  T['temple informant'] = '207903074616370281'
  T["temple's doctrine"] = '2797614330243724767'
  T['tenyeminwe'] = '3537108143220331174'
  T['terrible haunting'] = '274962412726645629'
  T['that night at sea'] = '2915219787326317995'
  T['the choice i give you'] = '196461299188713836'
  T['the cleansing'] = '279916338606412388'
  T['the dream is the door'] = '310118542274486670'
  T['the lost prophecy'] = '151991598915516193'
  T['the moon-and-star'] = '902225787121725962'
  T['the power of the skaal'] = '100445432127576055'
  T['the seven curses'] = '26247323472996427214'
  T['the seven visions'] = '2296923122880928794'
  T['the star is the key'] = '25728199411347021771'
  T['the stranger'] = '1297126814324225932'
  T['theater troupe'] = '1167237432045126568'
  T['thieves guild'] = '1360325103014126085'
  T['thieves guild bosses'] = '10883256021598227631'
  T['thieving ashlanders'] = '76991909872623933'
  T['third trial'] = '3220269021649926963'
  T['this matter'] = '1691123165242221147'
  T['thoughtful gift'] = '3002928192381218202'
  T['three questions'] = '279935469262087704'
  T['three signs'] = '261332120581947192'
  T['tirer belvayn'] = '25016217124903865'
  T['tongue-toad'] = '14735257442199212328'
  T['toris saren'] = '2749526863171126654'
  T['totem of claw and fang'] = '253583915584114124'
  T['trade goods wanted'] = '4789216531527029884'
  T['transport to mournhold'] = '25282287292091227193'
  T['travel together'] = '23461218033190417363'
  T['trels varis'] = '176817386118212416'
  T['trouble with bandits'] = '2651717557106344741'
  T['troublesome fools'] = '6972632857616578'
  T['trueflame'] = '160306841980319182'
  T['twin blades'] = '875511454298682155'
  T['twin lamps'] = '29441273042461020174'
  T['tyermaillin'] = '29756244422232211876'
  T['uleni heleran'] = '4100315981020626804'
  T['ultimatum'] = '2408482173113921420'
  T['uncle sweetshare'] = '14101185552659010756'
  T["uncle's farm"] = '1042420696336013991'
  T['unholy ritual'] = '28553310901496231627'
  T['unsanctioned training'] = '205511909430229634'
  T['urshilaku burial caverns'] = '109157293168932349'
  T['urshilaku camp'] = '472922052261189196'
  T['urshilaku nerevarine'] = '2760712338141454142'
  T['uryn maren'] = '10515140221890110987'
  T['use to me'] = '319637422773129631'
  T['valbrandr draugr'] = '627514773120215849'
  T['vampire dust'] = '11346512280524452'
  T['vampire hunter'] = '11551130611020729672'
  T['vampires of vvardenfell'] = '175953201983853105'
  T["variner's ghost"] = '129275605776815127'
  T['varvur sarethi'] = '10344307872774730541'
  T['vas'] = '90823152810811864'
  T['vassir didanat mine'] = '9955158783081828813'
  T['velfred the outlaw'] = '17831157013069028708'
  T['verdict is yours'] = '1787327048204436044'
  T['verethi gang'] = '7704965455886442'
  T['vilandon'] = '2763725737200808910'
  T['vintage brandy'] = '888611031597618902'
  T['visit anyone'] = '2435555341558612371'
  T['vodunius nuccius'] = '167861857297358695'
  T['vorar helas'] = '32226176311314830510'
  T["vorar's moon sugar"] = '11356187656004010'
  T['want to be ashkhan'] = '26588194362381330374'
  T['wanted to know'] = '3172397422600115451'
  T["warlock's ring"] = '935410727927029042'
  T['watched by ordinators'] = '186031325674083625'
  T['way to escape'] = '3145650071658710677'
  T['weapons being smuggled'] = '3248155271616910453'
  T['wergild'] = '9634118372773615656'
  T['white guar'] = '3188417923451722673'
  T['who are you'] = '1840787983837895'
  T['widowmaker'] = '9171283732884432720'
  T['wild nix hounds'] = '275542387028617392'
  T['witch nearby'] = '8740270002906713552'
  T['withershins'] = '1266419891067229822'
  T['witnesses'] = '28282285111638331684'
  T['wizard spells'] = '6357211092137920258'
  T["wizard's staff"] = '532963032433411353'
  T['woman with a dagger'] = '14084282822740328547'
  T['work'] = '951829803251657388'
  T['worthy enough'] = '1385622378776530137'
  T['you are the one'] = '128222541607924142'
  T['your business here'] = '2053125750103547972'
  T['zainab nerevarine'] = '518828099127173574'
  T['zallay subaddamael'] = '234474573173624647'
end
return M
