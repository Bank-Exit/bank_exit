Le classifiche abituali ordinano le criptovalute per il loro valore sui mercati. Ti dicono quanto denaro è investito in esse, ma nulla su come vengono usate: quante attività le accettano realmente? Questa è la domanda a cui risponde [CoinAdoptionScore](https://coinadoptionscore.com), l'indicatore creato da Bank-Exit. Confronta il numero di attività che accettano una valuta con il valore che il mercato le dà. Questo articolo spiega come viene calcolato il punteggio, come leggerlo e dove sono i suoi limiti.

<p class="text-center"><%= link_to "Vedi la classifica", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Il prezzo non racconta tutta la storia

La capitalizzazione di mercato di una criptovaluta è il suo prezzo moltiplicato per il numero di unità in circolazione. Mostra cosa i compratori sono disposti a pagare, non cosa fanno con le loro monete. Una valuta può valere miliardi e non essere accettata da nessuna parte.

Le attività ci dicono qualcosa di diverso. Un proprietario di ristorante che mette Monero in vetrina ha configurato un wallet e accetta di essere pagato in quel modo. Questo può essere contato, ed è ciò che fa CoinAdoptionScore.

## Come viene calcolato il punteggio

La formula sta in una riga: il numero di attività, diviso per la capitalizzazione di mercato in miliardi di dollari. Prendi una valuta accettata da 500 attività e del valore di 10 miliardi di dollari. Il suo punteggio è 50, cioè 50 attività per ogni miliardo.

Più alto è il punteggio, più la valuta viene usata rispetto al suo prezzo. Una valuta piccola popolare presso i commercianti può quindi classificarsi davanti a un gigante.

Le attività vengono contate usando [[OSM|OpenStreetMap]], la mappa libera su cui è costruita anche [la nostra mappa](<%= maps_path %>). Gli [[ATM|sportelli bancomat]] sono esclusi, perché sono usati per купить o vendere criptovalute, non per pagare un acquisto. Le capitalizzazioni di mercato vengono da CoinMarketCap.

<%= image_tag @record.figure, alt: "Esempio di calcolo: 500 attività diviso 10 miliardi di dollari danno un punteggio di 50" %>

## Cosa mostra la tabella

Seguiamo circa quindici criptovalute. Accanto al punteggio, la tabella dà il numero di attività, come è cambiato in tre mesi e la capitalizzazione di mercato. Un grafico ne traccia il progresso nel tempo.

Altre colonne valutano la privacy e la sovranità di ogni valuta. Quelle che proteggono la privacy di default si distinguono da quelle dove devi attivare un'opzione.

Tutti i dati possono essere scaricati in formati [[CSV]] e [[JSON]], così puoi rifare i calcoli tu stesso o disegnare i tuoi grafici.

## Perché solo queste valute

Ci sono migliaia di criptovalute, e abbiamo fatto una selezione. Teniamo progetti con codice open source e un lancio equo, la cui rete si basa almeno in parte su [[PoW|proof of work]]. Questa è una scelta deliberata, e spiega perché mancano alcuni nomi familiari.

## Leggere il punteggio con cautela

Il risultato dipende da due numeri che si muovono entrambi. Se il prezzo di una valuta si dimezza, il suo punteggio raddoppia senza che una singola attività aggiuntiva la accetti. Guarda quindi sempre il numero di attività e come sta cambiando, non solo la classifica.

I dati possono anche mancare. Nel dicembre 2026, per esempio, la capitalizzazione di mercato di diverse valute, incluso Bitcoin, non era disponibile, e il loro punteggio era mostrato come zero, anche se Bitcoin aveva più di 30.000 attività. Uno zero non significa sempre che nessuno usi la valuta.

Infine, il punteggio dipende dalle attività elencate in OpenStreetMap. Quelle che nessuno ha segnalato non contano, e il punteggio non dice nulla su quanti pagos vengono realmente effettuati.

> [!WARNING]
> Un buon punteggio non significa che una valuta guadagnerà valore. Misura l'uso, e non è un consiglio di acquisto.

## Migliorare la misurazione

Se un'attività vicino a te accetta Bitcoin o Monero e non è sulla mappa, puoi segnalarla con il modulo <%= link_to "Suggerisci un commerciante", new_merchant_proposal_path %>. Una volta aggiunta a OpenStreetMap, può essere contata anche lei.

La nostra app <%= article_link_to(Project, "open-crypto-portfolio") %> segue anche questa adozione: la sua scheda "Notizie" mostra come sta crescendo il numero di attività, basato sui dati di OpenStreetMap.

## Link utili

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
