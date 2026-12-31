Ricevere un pagamento in Monero è semplice. Sapere quale dei venti clienti di oggi ha appena pagato è molto meno, perché Monero non mostra chi invia il denaro. [LibreMonero](https://libremonero.com), il servizio di rilevamento pagos di Bank-Exit, se ne occupa per i negozi online: individua ogni pagamento, lo abbina all'ordine giusto e lo dice al tuo sito, senza mai toccare i fondi. Questo articolo spiega come funziona, cosa ci affidi e quanto costa.

<p class="text-center"><%= link_to "Scopri LibreMonero", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Un indirizzo per ordine

Un wallet Monero può creare quanti indirizzi di ricezione vuoi. Si chiamano sottoindirizzi: sono tutti diversi, ma il denaro finisce nello stesso posto.

LibreMonero ne assegna uno a ogni ordine. Se Alice e Bruno comprano lo stesso articolo contemporaneamente, ciascuno vede un indirizzo diverso al checkout. Quando un pagamento raggiunge l'indirizzo di Alice, non c'è dubbio: il suo ordine è quello che è stato pagato.

<%= image_tag @record.figure, alt: "Un tablet elenca tre ordini, ciascuno con il proprio indirizzo e stato di pagamento" %>

## Vede i pagos, ma non può spenderli

Un [[Wallet|wallet]] Monero ha due chiavi. La chiave di visualizzazione mostra gli importi in entrata. La chiave di spesa li invia. LibreMonero chiede solo la prima, e la memorizza crittografata.

I tuoi clienti quindi pagano direttamente nel tuo wallet. LibreMonero non detiene mai il denaro e non può né bloccarlo né spostarlo.

> [!WARNING]
> LibreMonero non ha bisogno della tua chiave di spesa né della tua [[Seed|frase di recupero]]. Non darle a nessuno, nemmeno a qualcuno che afferma di essere il nostro supporto tecnico.

## Il percorso di un pagamento

Il tuo cliente conferma il suo carrello e riceve l'indirizzo e l'importo da inviare. Ha un'ora per pagare. Non appena la transazione viene individuata, entro secondi, l'ordine viene segnato come "rilevato".

La rete poi conferma il pagamento. LibreMonero lo tratta come definitivo dopo dieci conferme, o circa venti minuti. Per un caffè, il rilevamento può bastare. Per un computer, aspetta la conferma prima di spedire.

Se il cliente non ha inviato abbastanza, l'ordine viene segnato come sottopagato e viene monitorato per ventiquattro ore, dandogli tempo di inviare la differenza.

## Installarlo sul tuo sito

Prevedi circa dieci minuti per la configurazione, senza server da gestire. Crei un account, per il quale basta un soprannome, poi inserisci l'indirizzo e la chiave di visualizzazione del tuo wallet. Un dashboard mostra poi i pagos ricevuti.

L'opzione più semplice è aggiungere un pulsante di pagamento alla tua pagina. Gli sviluppatori hanno anche un'[[API]] e webhook, che sono messaggi inviati automaticamente al tuo sito quando un pagamento cambia stato. Tutto è descritto nella [documentazione](https://libremonero.com/docs), e una [demo](https://libremonero.com/demo) ti permette di vedere il risultato prima di registrarti.

BTCPay Server, l'altra soluzione libera ben nota, richiede di installare e mantenere il tuo server. Ti rende più indipendente, ma richiede più lavoro.

## Prezzi

LibreMonero non prende commissioni sulle tue vendite. Paghi in base al numero di pagos da rilevare. Questi sono i nostri piani nel dicembre 2026:

|                   | Gratuito            | Pro                         |
| ----------------- | --------------- | --------------------------- |
| Prezzo             | $0              | $10 al mese o $80 all'anno |
| Pagos rilevati | 100 al mese   | 100.000 al mese           |
| Tempo di rilevamento    | 5 a 10 secondi | 3 secondi                   |

Il piano gratuito permette un extra del 50% se superi. Oltre quello, i tuoi clienti possono ancora pagare e il denaro arriva al tuo wallet, ma il rilevamento automatico si ferma fino al primo del mese successivo. Un piano personalizzato è disponibile per volumi maggiori.

## Cosa sappiamo di te

Non chiediamo [[KYC|verifica dell'identità]] e non conserviamo indirizzi [[IP]]. Il servizio è raggiungibile anche attraverso [[Tor]].

Dovresti comunque essere consapevole di cosa permette la chiave di visualizzazione. Chiunque la detiene conosce gli importi che ricevi e quando. Per limitare ciò che ci affidi, crea un wallet riservato al tuo negozio, separato dai tuoi risparmi.

## Chi lo usa

Il nostro marketplace, <%= link_to "Freedom Grocers", project_path("grocery") %>, prende i suoi pagos con LibreMonero. Monero Feeder lo usa anche. La nostra app <%= article_link_to(Project, "open-crypto-portfolio") %> si affida al suo servizio di prezzi gratuito per mostrare quanto valgono i tuoi risparmi.

## Cosa non è ancora pronto

Stiamo lavorando a un terminale per i negozi fisici e a estensioni per i website builder. Pubblicheremo anche un'edizione community open source. Fino ad allora, devi fidarti di noi su come vengono conservate le chiavi di visualizzazione.

Se accetti pagos al banco, il tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presenta soluzioni che puoi usare oggi.

## Link utili

- [LibreMonero](https://libremonero.com)
- [Demo](https://libremonero.com/demo)
- [Documentazione](https://libremonero.com/docs)
- [Prezzi](https://libremonero.com/pricing)
- [Aiuto](https://libremonero.com/help)
