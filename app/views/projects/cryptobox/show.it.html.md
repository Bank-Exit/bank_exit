Per ricevere una donazione o un pagamento in criptovaluta, tutto ciò di cui hai bisogno è un indirizzo. Devi ancora mostrarlo: quasi cento caratteri incollati in fondo a una pagina non ispirano fiducia, e nessuno li digiterà a mano. [CryptoBox](https://monero-map.org/crypto_box), il nostro strumento gratuito, trasforma quell'indirizzo in un banner pulito con un codice QR, da attaccare sulla vetrina di un negozio o posizionare su un sito web. Questo articolo mostra come creare il tuo e usarlo.

<p class="text-center"><%= link_to "Crea il mio banner", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Adesivo o banner di donazione

CryptoBox fa due tipi di visual. Il primo è un adesivo per i commercianti, da mettere sulla porta o vicino alla cassa, così i clienti sanno che possono pagare in questo modo. Il secondo è un banner di donazione, per un'associazione, un creator o un progetto di software libero.

In entrambi i casi, scegli tra Monero, Bitcoin e [[G1|June]]. Ogni banner copre una singola valuta. Se ne accetti diverse, creane uno per ciascuna.

[![Tre adesivi CryptoBox per Monero, Bitcoin e June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Creare il tuo

Seleziona la valuta, poi incolla il tuo indirizzo di ricezione. Lo troverai nel tuo [[Wallet|wallet]], sulla schermata usata per ricevere un pagamento. Se non ne hai ancora uno, inizia con il tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Poi puoi aggiungere un nome o soprannome, insieme a un indirizzo di sito web o un'email di contatto. Il banner appare con il suo codice QR, e puoi stamparlo o salvarlo come immagine.

> [!TIP]
> Prima di stampare, scansiona il codice con un altro telefono e invia a te stesso un importo minuscolo. Un errore nell'indirizzo è facile da correggere sullo schermo, molto meno su cinquanta adesivi.

## Visualizzarlo su un sito web

Per un sito web, CryptoBox fornisce codice HTML da copiare e incollare, insieme all'immagine. Una versione più semplice contiene solo l'immagine e l'indirizzo. Una volta posizionato, il banner non dipende più da CryptoBox: se lo strumento scomparisse, il tuo continuerebbe a funzionare.

Il denaro va direttamente al tuo wallet. CryptoBox non raccoglie nulla e non prende commissioni, poiché tutto ciò che fa è impaginare il tuo indirizzo.

## Un indirizzo che tutti possono vedere

Chiunque può leggere un indirizzo visualizzato in pubblico, e le tre valute non si comportano allo stesso modo. Con Bitcoin e June, le transazioni possono essere tracciate: chiunque conosca l'indirizzo può cercare gli importi ricevuti. Con Monero, queste informazioni restano illeggibili. Se preferisci non rivelare il tuo totale di donazioni, scegli Monero.

## Usare lo strumento offline

Il [codice sorgente](https://github.com/Bank-Exit/Crypto_Box_sticker) è pubblico, sotto la licenza libera AGPL-3.0. Puoi scaricare l'archivio, decomprimerlo e aprire il file `index.html` nel tuo browser: CryptoBox funziona allora dal tuo computer.

## Cosa non fa

CryptoBox mostra un indirizzo, nient'altro. Non calcola un importo, non ti dice quando arriva un pagamento e non può dire quale cliente ha pagato. Per un negozio online, quel tracciamento è il lavoro di <%= article_link_to(Project, "libremonero") %>. Per un negozio fisico, il tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presenta gli strumenti per accettare pagos.

Per ora, l'interfaccia è disponibile solo in francese. Prevediamo di tradurla in inglese.

## Link utili

- [CryptoBox](https://monero-map.org/crypto_box)
- [Codice sorgente](https://github.com/Bank-Exit/Crypto_Box_sticker)
