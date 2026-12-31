Quando inizi a risparmiare in Monero o Bitcoin, finisci soon per aprire un foglio di calcolo o un'app per sapere quanto possiedi, quanto hai pagato e quanto vale oggi. CoinGecko e CoinMarketCap, per esempio, legano la lista delle tue disponibilità a un account, collegato al tuo indirizzo email. [Open Crypto Portfolio](https://libremonero.com/portfolio), l'app di tracciamento di Bank-Exit, fa lo stesso lavoro senza account, e senza che i tuoi dati lascino il tuo dispositivo. Questo articolo spiega cosa può fare, come protegge la tua privacy e come usarla bene.

<p class="text-center"><%= link_to "Lancia Open Crypto Portfolio", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Una lista solo per i tuoi occhi

Tracciare i tuoi risparmi sembra innocuo. Eppure è uno dei documenti più sensibili che puoi conservare: dice esattamente cosa possiedi. Collegata a un nome, un indirizzo email o un numero di telefono, questa lista diventa preziosa per un truffatore, e una falla di dati non può essere annullata.

Open Crypto Portfolio risolve il problema alla fonte: la lista non viene mai inviata. Le tue transazioni, importi e note sono memorizzati nel tuo browser o sul tuo telefono, e tutti i calcoli avvengono lì. L'app usa internet solo per richiedere informazioni pubbliche, come prezzi di mercato o notizie, senza rivelare nulla su ciò che possiedi.

<%= image_tag @record.figure, alt: "Un tablet mostra il valore dei risparmi in Monero, Bitcoin, oro e argento, accanto a un telefono bloccato con un codice" %>

## Come si differenzia da CoinGecko o CoinMarketCap

CoinGecko e CoinMarketCap offrono anche tracciamento gratuito. La differenza sta in cosa imparano su di te. Ecco cosa dicono le loro pagine ufficiali e informative sulla privacy, a dicembre 2026:

<div class="comparison-table">

|                    | Open Crypto Portfolio  | CoinGecko                | CoinMarketCap          |
| ------------------ | ---------------------- | ------------------------ | ---------------------- |
| Account            | ✅ Nessuno                | ❌ Richiesto             | ❌ Obbligatorio            |
| Le tue disponibilità      | ✅ Sul tuo dispositivo      | ❌ Legate al tuo account  | ❌ Legate al tuo account |
| Indirizzo IP         | ✅ Non conservato            | ❌ Raccolto             | ❌ Raccolto           |
| Tracciamento           | ✅ Nessuno                | ❌ Misurazione del pubblico  | ❌ Cookie pubblicitari |
| Più dispositivi    | ⚠️ Backup da importare    | ✅ Automatico             | ✅ Automatico           |
| Seguire un wallet | ⚠️ Manuale o file CSV  | ✅ Disponibile             | ✅ Tramite indirizzo pubblico   |

</div>

Le ultime due righe mostrano l'altro lato della bilancia: questi servizi trovano il tuo tracciamento su tutti i tuoi dispositivi, e possono seguire un wallet senza che tu debba inserire tutto. In cambio, la tua lista è legata a un account, e CoinMarketCap afferma che tratta l'indirizzo pubblico e le transazioni del wallet che gli affidi.

Abbiamo fatto la scelta opposta. Open Crypto Portfolio richiede un po' più di sforzo, ma non c'è account da hackerare, e nessun file clienti che potrebbe trapelare.

## Un quaderno, non un wallet

La parola "[[Portfolio|portafoglio]]" può essere fuorviante. Open Crypto Portfolio non è un [[Wallet|wallet]]: non detiene alcuna criptovaluta, e non può né ricevere né inviarne. È un quaderno dove scrivi i tuoi acquisti, vendite e swap, mentre i tuoi fondi restano dove sono. Se non hai ancora un wallet, inizia con il tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> L'app non ha mai bisogno della tua [[Seed|frase seed]] o delle tue chiavi private. Se qualcuno te le chiede in suo nome, è una truffa.

## Tracciare i tuoi risparmi giorno per giorno

La schermata dei prezzi mostra Monero, Bitcoin, oro e argento, con grafici che vanno da una settimana alla cronologia completa. Puoi aggiungere altre criptovalute. Dalla prima transazione che registri, l'app calcola il tuo prezzo di acquisto medio e il tuo guadagno o perdita, e traccia come evolvono i tuoi risparmi.

Nulla ti obbliga a mescolare tutto. Puoi tenere più portafogli, per esempio uno per i risparmi a lungo termine e un altro per le spese quotidiane, e spostare disponibilità da uno all'altro. Ognuno ha uno spazio per le note, utile per rememberare, due anni dopo, perché hai fatto una certa scelta. E se hai già usato CoinMarketCap, puoi importare la tua cronologia in formato [[CSV]].

Gli avvisi possono informarti su un grande movimento di prezzo. Il loro numero è deliberatamente limitato ogni settimana: l'app favorisce il lungo termine rispetto ai movimenti del giorno.

L'app guarda anche come vengono usate le criptovalute nella vita reale. La sua scheda "Notizie" segue la crescita della loro adozione da parte dei negozi, basata sui dati di [[OSM|OpenStreetMap]], che alimenta anche [la nostra mappa](<%= maps_path %>). Un'altra scheda confronta i modi di conservare una frase seed, dalla carta alle piastre di metallo.

## Da dove vengono i prezzi

Di default, l'app contatta un solo servizio: l'[[API]] del nostro servizio <%= article_link_to(Project, "libremonero") %>, che non richiede né account né chiave e non conserva registri degli indirizzi [[IP]].

Esistono altre fonti, come CoinGecko, per le monete che LibreMonero non offre o quando smette di rispondere. Non vengono mai usate senza il tuo consenso, perché questi servizi vedono il tuo indirizzo IP e le monete che richiedi.

Al primo avvio, l'app chiede come vuoi connetterti, e non invia nulla prima che tu risponda. La modalità automatica, quella che raccomandiamo, passa attraverso [[Tor]] quando possibile, e si connette normalmente altrimenti. La modalità diretta non prova Tor. La modalità "Solo Tor" è la più rigorosa: se Tor non è disponibile, non viene visualizzato alcun prezzo, invece di rivelare il tuo indirizzo.

## Installare l'app

Su un computer, non c'è nulla da installare: apri la [web app](https://libremonero.com/portfolio/web/) nel tuo browser abituale o in Tor Browser. Alcuni browser offrono anche di installarla o aggiungerla alla schermata home. Si avvia allora come software ordinario, e si apre anche senza connessione.

Su Android, un'app dedicata aggiunge notifiche in background. Raccomandiamo di installarla dalla [pagina ufficiale](https://libremonero.com/portfolio) con Obtainium, che si occupa degli aggiornamenti, ma puoi anche scaricare direttamente il file [[APK]]. L'app fa a meno dei servizi Google, quindi funziona sui telefoni descritti nell'articolo <%= article_link_to(Blog, "grapheneos-private-phone") %>.

Infine, i più autosufficienti possono [[Self-hosting|ospitare loro stessi la versione web]]: sta in una semplice cartella di file, senza database.

## Iniziare con il piede giusto

Prima di inserire la tua prima transazione, imposta un codice di blocco e attiva la crittografia nelle impostazioni. Entrambi sono opzionali, ma senza di essi, chiunque usi il tuo dispositivo può aprire l'app e leggere i tuoi importi. Ricorda bene questo codice: nessuno può reimpostarlo per te, e senza di esso, i tuoi dati crittografati sono persi.

Poi inserisci i tuoi acquisti, con la data, la quantità e il prezzo pagato per ciascuno. Se ne hai molti, inizia dai più grandi, e compila il resto nel tempo.

Finisci con un backup crittografato, esportato dalle impostazioni e conservato altrove rispetto allo stesso dispositivo.

> [!TIP]
> Fai un nuovo backup dopo ogni lotto di transazioni. Poiché nulla è memorizzato online, un telefono perso o un browser i cui dati vengono cancellati si porta via tutta la tua cronologia.

## Software che puoi verificare

Promettere di rispettare la privacy non costa nulla; deve ancora essere verificabile. Il [codice sorgente](https://gitlab.com/bank_exit/open_crypto_portfolio) di Open Crypto Portfolio è pubblico, sotto la licenza open source AGPL-3.0, e ogni versione è pubblicata con il suo [[Hash|hash]]. Confrontalo semplicemente con l'hash del file che hai scaricato per sapere se è stato modificato. La sezione di aiuto dell'app mostra anche questo hash, ma è meglio calcolarlo tu stesso: una copia modificata potrebbe mostrare qualsiasi cosa.

L'app è gratuita, senza pubblicità o acquisti in-app, e vive di donazioni in Monero. Il servizio di prezzi è finanziato dai commercianti che usano LibreMonero per accettare pagos.

## Cosa devi accettare in cambio

Questa discrezione richiede un po' più di lavoro. L'app non si connette né ai tuoi wallet né agli exchange: a parte l'importazione CSV, sei tu a dover registrare ogni operazione. Non sincronizza nemmeno i tuoi dispositivi tra loro. Per trovare il tuo tracciamento sul tuo telefono, devi esportare un backup dal computer, poi importarlo.

Questo è il prezzo di uno strumento che non sa nulla di te.

## Andare oltre

Il modo più facile è provarla: [apri l'app](https://libremonero.com/portfolio/web/), aggiungi una transazione e vedi se lo strumento fa per te. Idee, rapporti di bug e contributi sono benvenuti su GitLab.

E se vuoi applicare la stessa logica al resto della tua vita digitale, l'articolo <%= article_link_to(Blog, "degafamisation") %> passa in rassegna le alternative ai servizi dei giganti del web.

## Link utili

- [Pagina ufficiale di Open Crypto Portfolio](https://libremonero.com/portfolio)
- [Web app](https://libremonero.com/portfolio/web/)
- [Codice sorgente](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [Elenco dei server contattati dall'app](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md) (in francese)
- Tracciamento e account: [Aiuto CoinGecko](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [Guida CoinMarketCap](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Informative privacy a confronto: [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
