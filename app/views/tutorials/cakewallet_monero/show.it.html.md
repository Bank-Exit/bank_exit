Lasciare le tue criptovalute su un exchange significa consegnarle a un terzo, che può congelare il tuo account, fallire o trasmettere i tuoi dati. Questo tutorial ti mostra come riprendere il controllo con **Cake Wallet**, un [[Wallet|wallet non-custodial]] gratuito e open source: crei il tuo wallet Monero, fai il backup della tua [[Seed|frase di recupero]], poi impari a ricevere, inviare, comprare e spendere i tuoi [[XMR]].

> [!IMPORTANT]
> Questo tutorial segue il video "Vivere senza banca" del collettivo. Prevedi circa un quarto d'ora, seguendo i passi sul tuo telefono.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: 'Tutorial di 15 minuti "Vivere senza banca" - Cake Wallet e Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## Perché un wallet non-custodial?

Un wallet non-custodial è un wallet le cui chiavi private sono detenute solo da te. Nessuno altro può congelare i tuoi fondi o chiederti di giustificare un pagamento: l'app semplicemente firma, sul tuo telefono, le transazioni che decidi di inviare. Questo è tutto il senso del detto "not your keys, not your coins".

Questa libertà ha un prezzo: la sicurezza dei tuoi fondi riposa su di te. Non c'è servizio clienti per reimpostare una password, motivo per cui il backup della tua frase di recupero, descritto sotto, è il passo più importante di questo tutorial.

Quattro app sono usate nel video:

| App         | Scopo                                             |
| ----------- | --------------------------------------------------- |
| Cake Wallet | Wallet Monero e Bitcoin                           |
| Relai       |Compra di Bitcoin verso un wallet non-custodial            |
| BTC Map     | Mappa delle attività che accettano Bitcoin                 |
| Bitrefill   | Carte regalo di negozi mainstream, pagate con crypto |

## Installa Cake Wallet

Scarica l'app dal sito web ufficiale, [cakewallet.com](https://cakewallet.com), che collega alle varie fonti di installazione. Su Android, puoi scegliere tra Google Play, F-Droid e il file APK scaricato direttamente: gli ultimi due ti evitano di dipendere dall'app store di Google. Cake Wallet è disponibile anche su iPhone e desktop.

> [!WARNING]
> Installa Cake Wallet solo dai link del suo sito web ufficiale. App wallet false appear regolarmente negli app store per rubare i fondi dei loro utenti.

## Crea il tuo wallet Monero

Quando apri l'app, accetta i termini di utilizzo, scegli **Crea un nuovo wallet**, poi imposta un codice PIN. Questo codice protegge solo l'accesso all'app sul tuo telefono: non può ripristino il wallet. Scegline uno diverso dal codice di sblocco del tuo telefono, così che qualcuno che ti ha visto digitarlo non possa aprire anche il tuo wallet.

Cake Wallet supporta diverse criptovalute. Seleziona **Monero (XMR)**, dai un nome al tuo wallet, poi scegli il formato della frase di recupero. Il video usa il formato **Legacy a 25 parole**, il più diffuso tra i wallet Monero.

## Fai il backup della tua frase di recupero

Cake Wallet mostra poi la tua frase di recupero di 25 parole. Queste parole sono il tuo wallet: ti permettono di ripristinarlo su un nuovo telefono dopo una perdita, un furto o un guasto. Viceversa, chiunque le conosca può svuotare i tuoi fondi senza mai toccare il tuo telefono.

Copiale a mano, su carta, in ordine, e controlla ogni parola. Per importi grandi, una piastra di metallo incisa resiste meglio al fuoco e all'acqua, e più copie conservate in luoghi diversi ti proteggono da un disastro.

> [!CAUTION]
> Non fare mai una foto o uno screenshot della tua frase di recupero, non conservarla mai in un cloud o in un'app di note, e non darla mai a nessuno, nemmeno a qualcuno che afferma di essere il supporto di Cake Wallet.

## Visualizza gli importi in euro

Di default, Cake Wallet può mostrare il valore del tuo saldo in dollari. Per passare agli euro, apri le impostazioni, vai a **Display** e seleziona **EUR** come valuta.

## Ricevi Monero

Per ricevere un pagamento, tocca **Ricevi**: l'app mostra il tuo indirizzo Monero come testo e come codice QR. Entrambi rappresenano lo stesso indirizzo; dai uno dei due alla persona che ti sta pagando, copiando l'indirizzo o facendogli scansionare il codice QR.

Il pagamento appare nell'app shortly dopo essere stato inviato, ma deve ancora essere confermato dalla rete Monero. Il saldo corrispondente resta non disponibile per circa venti minuti, mentre la transazione viene inclusa in diversi blocchi.

## Invia Monero

Per pagare, tocca **Invia**, poi inserisci l'indirizzo del destinatario o, meglio, scansiona il suo codice QR: un indirizzo Monero è lungo quasi cento caratteri, e un errore di battitura è facile. Poi inserisci l'importo, aggiungi una nota se vuoi, e conferma.

Le commissioni di transazione di Monero sono basse, generalmente pochi centesimi. Cake Wallet ti permette di aumentare la priorità della transazione, e quindi le sue commissioni, se hai fretta.

> [!TIP]
> Prima di inviare un pagamento, controlla che l'app sia sincronizzata con la rete. Un wallet non aggiornato può mostrare un saldo sbagliato o non riuscire a inviare la transazione.

## Compra Monero con euro

Cake Wallet ti permette di comprare Monero senza uscire dall'app. Tocca **Compra**, scegli uno dei fornitori offerti e l'importo che vuoi, poi effettua il bonifico bancario richiesto. Il tuo indirizzo Monero viene compilato automaticamente: gli XMR arrivanno direttamente nel tuo wallet.

Questi fornitori addebitano generalmente tra l'1 e il 3% di commissioni, e possono richiedere la verifica dell'identità ([[KYC]]) a seconda dell'importo. Se preferisci evitarla, il tutorial <%= article_link_to(Tutorial, "monero-nokyc") %> presenta un altro metodo.

## Spendi i tuoi Monero

Il modo più semplice di spendere i tuoi XMR è pagare un commerciante che li accetta direttamente. La [mappa di Bank-Exit](<%= maps_path %>) elenca le attività che accettano Monero o Bitcoin, vicino a te e online.

Se nessuna attività è ancora a portata, servizi come Bitrefill vendono carte regalo e ricariche per molti negozi mainstream, pagabili in criptovalute.

## Best practice di sicurezza

Una volta configurato il tuo wallet, alcune abitudini bastano a mantenerlo sicuro: conserva la tua frase di recupero offline, controlla l'indirizzo del destinatario prima di ogni pagamento, e aggiorna regolarmente l'app. Conserva sul tuo telefono solo ciò che potresti permetterti di perdere, come il contante in un portafoglio, e non usare mai un wallet le cui chiavi non detieni.

Ora hai un wallet Monero personale, con cui puoi ricevere, inviare, comprare e spendere XMR senza dipendere da alcun intermediario. La sovranità finanziaria inizia lì: con il controllo delle tue chiavi.
