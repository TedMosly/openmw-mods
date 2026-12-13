# Wayfinder - traduzione italiana

L’edizione Base include la traduzione italiana di Morrowind, Tribunal e Bloodmoon per Wayfinder. Usa i dati inglesi delle missioni e, dove possibile, i nomi della tua installazione.

## Cosa è tradotto
- Interfaccia: finestra delle missioni, bussola, impostazioni, messaggi e percorsi.
- Titoli delle missioni. Se il tuo gioco italiano ha già il titolo tradotto nel diario, Wayfinder usa quello, così coincide con il diario.
- Obiettivi e suggerimenti (circa 3.100 frasi), requisiti e nomi delle regioni.
- Gli argomenti di dialogo tra virgolette vengono letti dal tuo gioco installato quando è possibile: per esempio "Trueflame" diventa il nome dell'argomento della tua traduzione. Lo stesso vale per i nomi di personaggi, creature e oggetti.
- Gli incantesimi si chiamano Vista del Viandante e Guida del Viandante.

## Passi bloccati da altre missioni
Se un passo di una missione è disponibile solo dopo aver fatto progressi in un'altra missione, Wayfinder non lo nasconde più senza dire niente. In fondo agli obiettivi compare una riga come:
`Dopo «Il campione di Helseth»: Parla con Barenziah di "Karrod".`
Questa riga non ha indicatore: ti dice solo cosa fare prima.

## Argomenti di dialogo
Quando nel diario non compare ancora una conversazione su un argomento, Wayfinder invita a controllare le opzioni di dialogo. L'argomento potrebbe essere già disponibile.

Per L'Organizzatore di Incontri ci sono anche dei passi aggiunti apposta: trovare i tre pretendenti di Marena.

## Personaggi che si spostano
Se un personaggio manca dalla sua posizione abituale, Wayfinder controlla i personaggi attivi, quelli visti di recente e le eventuali destinazioni note della missione. Può indicare la nuova posizione o segnalare che un personaggio è morto o assente. Se non lo hai mai incontrato e si è spostato in una zona sconosciuta, la posizione può restare incerta.

La ricerca dei personaggi si attiva insieme a `wayfinder.omwscripts`.

## Correzioni ai dati della mod
- La lama di Nerevar: "Parla con Yagak di forgiare la lama" compare solo quando Yagak sta già forgiando la lama, cioè per ritirarla. Prima veniva mostrato anche senza i pezzi.
- Dilborn: non compare più tra le missioni da iniziare se hai già iniziato «Il barbaro e il libro» (sono due strade alternative della stessa storia).
- Asta: avvisa che la missione non si può iniziare durante le tempeste di cenere su Mournhold.
- Una ventina di obiettivi che mostravano solo un codice interno (es. "Vai a act_dwe_weather00") ora hanno una descrizione.
- Nomi di luoghi scritti in minuscolo corretti (Tel Fyr, Gnaar Mok, Molag Mar).

## Cosa resta in inglese
- Le risposte da scegliere nei dialoghi, quelle indicate con (scegli: "..."). Wayfinder non può leggerle dal gioco: scegli quella con lo stesso senso.
- Alcuni argomenti che il gioco non permette di collegare, e i nomi dei luoghi interni (celle).

## Installazione
Sostituisci la cartella Wayfinder con questa, come per un aggiornamento. Il file da attivare è sempre wayfinder.omwscripts.

La lingua viene riconosciuta da sola dal gioco italiano. Se non succede, vai in Opzioni > Script > Wayfinder e imposta "Game data language" / "Lingua dei dati di gioco" su Italiano e "Language" / "Lingua" su Italiano. Poi riavvia il gioco.

In openmw.log trovi una riga simile a questa: `data locale=it reason=gmst-it`. Ti conferma che la traduzione è attiva.

### Indicatore più preciso sugli NPC
- Il marker segue la posizione reale dell'NPC frame per frame, invece di una foto aggiornata ogni 2 secondi.
- Con più copie dello stesso NPC o oggetto, punta a quella su cui è stato costruito il percorso, non alla prima della lista.
- Se l'NPC si allontana di più di circa 4 m dal punto finale del percorso, il percorso viene ricalcolato.
- Limite: un NPC che sta fuori dall'area caricata (circa una cella attorno a te all'esterno) viene indicato nel punto in cui il gioco lo piazza. Quando ti avvicini, la posizione diventa quella reale.
