Le piattaforme di crowdfunding come Leetchi o GoFundMe appartengono a empresas private. Possono sospendere una raccolta fondi che non gli piace, richiedere documenti di supporto o bloccare l'accesso ai fondi, e l'hanno già fatto per cause perfectly legali. Una raccolta fondi in Monero evita questo rischio: le donazioni vanno direttamente al tuo wallet, senza alcun intermediario finanziario capace di trattenerle. Questo tutorial ti mostra come crearne una con **Kuno**, una piattaforma dedicata open source.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "Crea una raccolta fondi IMPARABILE in 10 minuti con Monero e KUNO!",
created_at: "2024-08-07"
) %>

{{toc}}

## Perché una raccolta fondi in Monero?

Con una raccolta fondi in Monero, ogni donazione è una transazione inviata direttamente al tuo indirizzo. Una volta confermata, non può essere né invertita né bloccata, e nessuna azienda detiene il denaro per tuo conto. Kuno presenta solo il progetto e mostra le donazioni ricevute: se il sito web andasse giù, i fondi già raccolti resterebbero nel tuo wallet, e i tuoi sostenitori potrebbero continuare a inviare donazioni allo stesso indirizzo.

Oltre a questa resistenza alla censura, Monero mantiene le sue transazioni private. I donatori restano anonimi, ma puoi provare gli importi ricevuti e le loro date, il che ti permette di rendere conto senza esporre nessuno.

## Scopri Kuno

[Kuno](https://kuno.anne.media) ospita ogni tipo di raccolta fondi: documentari, progetti artistici, iniziative civiche, aiuto umanitario, traduzioni o progetti comunitari. Ogni pagina presenta il progetto e il suo organizzatore, l'obiettivo di finanziamento, l'indirizzo di ricezione Monero con il suo codice QR, e la cronologia delle donazioni. Per contribuire, un donatore deve solo scansionare il codice QR o copiare l'indirizzo dal proprio wallet.

La prima raccolta fondi del collettivo, istituita per sostenere gli agricoltori, è un buon esempio. Ha raccolto più di 5,65 [[XMR]] da circa trenta contribuenti, beberapa centinaia di euro all'epoca. La sua pagina dettaglia come sono destinati a essere usati i fondi, con foto, e chiunque può seguire la cronologia delle donazioni lì.

## Prepara il tuo wallet Monero

Kuno ha bisogno di due informazioni dal tuo wallet: il tuo indirizzo primario, per ricevere le donazioni, e la tua chiave di visualizzazione privata, per visualizzarle. Se non hai ancora un wallet, segui prima il tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>. Idealmente, crea un wallet dedicato alla raccolta fondi, separato da quello che usi ogni giorno.

### Ottieni il tuo indirizzo primario

In Cake Wallet, tocca **Ricevi** sulla schermata principale e copia il tuo indirizzo. Assicurati che sia l'indirizzo primario, che inizia con `4`, e non un sottoindirizzo, che inizia con `8`: Kuno può tracciare le donazioni solo con l'indirizzo primario.

### Ottieni la tua chiave di visualizzazione privata

La chiave di visualizzazione privata ti permette di vedere i pagos ricevuti da un wallet, ma non di spenderli. È ciò che permette a Kuno di rilevare le donazioni e calcolare l'importo raccolto, senza mai poter toccare i tuoi fondi.

Per visualizzarla in Cake Wallet, apri le impostazioni, vai a **Sicurezza e backup**, scegli **Mostra seed e chiavi** e inserisci il tuo codice PIN. Scorri verso il basso fino alla riga `Secret view key` e copia solo questa chiave.

> [!CAUTION]
> Non condividere mai la tua [[Seed|frase di recupero]] o la tua chiave di spesa privata (`Secret spend key`), con Kuno o con chiunque altro: danno accesso completo ai tuoi fondi.

## Crea la raccolta fondi

Vai su [Kuno](https://kuno.anne.media) e clicca **Avvia un Kuno**. Inizia con il titolo, poi la descrizione, che ti guadagnerà la maggior parte della fiducia dei donatori. Spiega chi sei, perché stai lanciando questa raccolta fondi, come verranno usati i soldi e cosa speri di ottenere. Di' anche come contattarti o verificare la tua identità, per esempio collegandoti al tuo sito web o social network se hai già una comunità. Immagini, tag e link di contatto completano la pagina.

Poi imposta l'obiettivo, in Monero. Un importo realistico è meglio: una prima raccolta fondi che raggiunge il suo obiettivo rassicura i contributori e dà slancio alle successive.

Infine, inserisci il tuo indirizzo Monero, la tua chiave di visualizzazione privata e una password. L'indirizzo email è opzionale, ma ti permetterà di modificare la raccolta fondi più tardi e ricevere una notifica per ogni donazione. Clicca **Avvia**: la tua raccolta fondi è online.

## Ricevi e traccia le donazioni

La tua pagina ora mostra il codice QR, l'indirizzo, l'obiettivo e il progresso della raccolta fondi. Per donare, i tuoi sostenitori aprono il loro wallet Monero, scansionano il codice QR, scelgono un importo e inviano la transazione. Grazie alla chiave di visualizzazione privata, ogni donazione appare automaticamente sulla raccolta fondi.

Kuno, tuttavia, vede solo i pagos in entrata: ciò che spendi da questo wallet resta privato. Se vuoi riferire su come vengono usati i fondi, pubblica tu stesso aggiornamenti sul progetto nella descrizione.

## Best practice

Una raccolta fondi di successo si basa sulla fiducia. Conserva la tua frase di recupero offline, usa un wallet dedicato alla raccolta fondi, spiega chiaramente come verranno usati i fondi e dai ai contributori modi per verificare chi sei. Riprendi il controllo di come vengono finanziati i tuoi progetti, senza alcun intermediario capace di fermarli.
