Avere bitcoin o monero sul tuo telefono è una cosa. Sapere dove spenderli è un'altra. La mappa di Bank-Exit elenca le attività in tutto il mondo che accettano [[BTC|Bitcoin]], [[XMR|Monero]] o [[G1|June]]: ristoranti, posti dove soggiornare, artigiani, professionisti della salute e molti altri. Questo articolo spiega come trovare un indirizzo, da dove vengono le informazioni e come aggiungere un'attività.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![La mappa dei commercianti](/pwa/screenshot-wide-en.jpg)](<%= maps_path %>)

## Trovare un'attività

Se sai cosa stai cercando, digita un nome, un indirizzo o una parola chiave nella casella di ricerca. Altrimenti, inizia con i filtri: scegli un paese, un tipo di attività e la valuta con cui vuoi pagare. La mappa copre Bitcoin, Monero e June, nonché oro e argento.

Altre opzioni restringono la lista. Puoi tenere solo le attività aperte ora, quelle che consegnano, quelle aggiunte di recente o quelle che non chiedono [[KYC|verifica dell'identità]]. Un'altra opzione esclude le attività che prendono Bitcoin solo sulla rete [[LN|Lightning]].

Cliccare su un'attività apre la sua pagina, con le valute che accetta e tutto ciò che si sa su di essa, come il suo indirizzo o gli orari di apertura. Se preferisci non usare una mappa, gli stessi risultati possono essere mostrati come griglia o tabella.

> [!TIP]
> Chiama prima di un lungo viaggio. Un cambio di proprietario o di abitudini non viene sempre segnalato subito.

## Portare la mappa con te

Quando viaggi, la rete tende a cadere nel momento peggiore. Puoi esportare le attività visualizzate in un file [[GPX]], poi aprirlo in un'app di mappe che funziona offline. Il tutorial <%= article_link_to(Tutorial, "import-merchants-in-comaps") %> copre ogni passo.

La mappa può anche essere visualizzata su un altro sito web, come quello di un'associazione locale, e limitata a un paese o una valuta. Vedi il tutorial <%= article_link_to(Tutorial, "documentation-embed-map") %>.

## Da dove vengono le informazioni

La mappa è costruita su [[OSM|OpenStreetMap]], una mappa gratuita del mondo a cui chiunque può aggiungere, un po' come Wikipedia. Non teniamo quindi alcuna lista privata di commercianti: leggiamo i dati pubblici di OpenStreetMap quattro volte al giorno per aggiornare la mappa.

Questo ha un приятный effetto collaterale. Un'attività aggiunta per la nostra mappa beneficia ogni app che usa OpenStreetMap, e una correzione fatta altrove alla fine raggiunge noi.

## Aggiungere un'attività

Il tuo fornaio ha appena accettato un primo pagamento in Monero? Il modulo <%= link_to "Suggerisci un commerciante", new_merchant_proposal_path %> ti permette di segnalarlo, anche se non sai nulla di OpenStreetMap. Ogni suggerimento viene revisionato prima di essere aggiunto. Una volta che l'attività è in OpenStreetMap, appare sulla mappa al prossimo aggiornamento.

OpenStreetMap accetta solo luoghi reali. Un'attività che esiste puramente online non può essere elencata lì: appartiene al nostro directory piuttosto che alla mappa.

## Se gestisci un'attività

Essere sulla mappa significa essere trovati da clienti che cercano esattamente questo modo di pagare. Devi prima essere in grado di accettare pagos: il tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> passa attraverso i passi uno per uno, dal wallet ai conti. Poi suggerisci la tua attività usando lo stesso modulo di tutti gli altri.

Ricorda di dirlo ai clienti che già varcano la tua porta. Con <%= link_to "CryptoBox", project_path("cryptobox") %>, puoi stampare un adesivo per la tua vetrina o cassa.

## Cosa tenere a mente

La mappa è buona solo quanto i suoi contributi. Alcune regioni sono ben coperte, altre quasi vuote, e una voce può essere obsoleta. Se noti un errore, segnalalo dalla pagina dell'attività: risparerai al prossimo un viaggio sprecato.

## Link utili

- [La mappa dei commercianti](<%= maps_path %>)
- [Suggerisci un commerciante](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
