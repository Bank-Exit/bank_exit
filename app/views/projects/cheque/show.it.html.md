Dare un po' di Monero, Bitcoin o June a qualcuno che non ha un wallet diventa soon una lezione di informatica. Il nostro [generatore di assegni](https://monero-map.org/cheque) aggira il problema: stampi un assegno di carta, lo infili in una busta, e la persona lo incassa quando è pronta, scansionando un codice QR. Questo articolo spiega come prepararne uno, come incassarlo e quali precauzioni prendere.

<p class="text-center"><%= link_to "Crea un assegno", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Un wallet stampato su carta

La parola "assegno" descrive bene l'oggetto, ma non come funziona. Un assegno bancario è una promessa: la banca preleverà i soldi dal tuo conto più tardi. Qui, i soldi ci sono già. Ogni assegno è un [[Wallet|wallet]] completamente nuovo (Monero, Bitcoin o June), a cui invii l'importo prima di regalarlo.

Il codice QR stampato a destra contiene la [[Seed|frase di recupero]] di questo wallet. Le parole sono anche scritte sotto, nel caso il codice diventi illeggibile. A sinistra ci sono l'importo, la data di creazione e una riga "usato il" da compilare. Il testo sull'assegno è in francese.

<figure>
  <%= image_tag @record.figure, alt: "Tre assegni di carta su un tavolo: Monero, Bitcoin e June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Illustrazione con codici fittizi.
  </figcaption>
</figure>

## Preparare un assegno

Sulla pagina del generatore, scegli un design: Francia, Svizzera, Armenia, Stati Uniti e Messico hanno ciascuno il proprio, e la Francia ha diverse versioni regionali. Poi scegli la valuta (Monero, Bitcoin o June) e inserisci l'importo, in quella valuta o in euro. La conversione usa il tasso attuale.

Clicca su "Générer les chèques", poi invia l'importo dal tuo wallet. Per esercitarti senza spendere nulla, puoi creare assegni di prova vuoti. Non resta che stampare la pagina su un foglio A4 ordinario e ritagliarla.

Questo video, in francese, mostra l'intero processo:

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "ASSEGNO CRIPTO MONERO - Accelerare l'adozione, tangibile e senza telefono #MoneroCheque",
created_at: "2024-10-26"
) %>

## Incassarlo

La persona che riceve l'assegno installa un wallet per la valuta dell'assegno sul suo telefono, poi ripristina il wallet dell'assegno usando il codice QR o le parole stampate. L'importo appare una volta che il wallet è sincronizzato.

Consigliale di spostare subito i fondi in un wallet che ha creato lei stessa. Finché i soldi restano nel wallet dell'assegno, chiunque abbia visto le parole può spenderli. Per crearne uno proprio: <%= article_link_to(Tutorial, "cakewallet-monero") %> (per Monero) e <%= article_link_to(Tutorial, "crash-course") %> (per Bitcoin).

> [!WARNING]
> Tratta un assegno come una banconota: chiunque lo tenga, o ne abbia scattato una foto, può incassarlo. Non pubblicarlo mai online o inviarlo tramite un'app di messaggistica.

## Quando usarlo

L'assegno si adatta a importi piccoli e prime volte: un compleanno, un workshop introduttivo, un ringraziamento a un volontario. C'è qualcosa da tenere in mano, e la parte tecnica può aspettare fino a domani.

Per un pagamento quotidiano tra due persone che hanno già wallet, non aggiunge nulla. Un bonifico diretto è più veloce e sicuro.

## Da dove viene l'idea

Non abbiamo inventato il principio. L'abbiamo preso in prestito dagli G-chèques, gli assegni di carta con codici QR fatti dalla comunità [[G1|June]], e l'abbiamo adattato a Monero e Bitcoin.

Non crea nemmeno denaro o banconote. L'assegno trasporta semplicemente denaro che esiste già.

## Link utili

- [Il generatore di assegni](https://monero-map.org/cheque)
- [Il video dimostrativo](https://www.youtube.com/watch?v=mK3AaPkwxSk)
