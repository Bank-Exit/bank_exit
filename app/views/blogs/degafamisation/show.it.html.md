Le nostre email, foto, documenti, viaggi e conversazioni passano mostly attraverso una manciata di aziende americane, i [[GAFAM]]. I loro servizi sono comodi e spesso gratuiti, ma questo comfort ha un prezzo: i nostri dati alimentano il loro modello di business, le nostre abitudini dipendono dai loro termini, e un account può essere chiuso da un giorno all'altro, senza ricorso. Il collettivo incoraggia le persone a uscire dalle banche per riprendere il controllo del proprio denaro; la stessa logica si applica alla vita digitale. De-GAFAMizzare significa sostituire questi servizi, uno per uno, con alternative che rispettano la tua privacy e ti lasciano al comando dei tuoi strumenti.

{{toc}}

## Perché riprendere il controllo

Il primo problema è la **privacy**. Un servizio gratuito di solito guadagna i suoi soldi sfruttando i dati dei suoi utenti: contenuto email analizzato, cronologia di navigazione, posizione, rubrica. Queste informazioni vengono usate per mirare la pubblicità, ma possono anche essere consegnate alle autorità. Negli Stati Uniti, il Cloud Act permette al governo di richiedere a un'azienda americana i dati che ospita, anche su server situati in Europa.

Il secondo è la **dipendenza**. Quando tutti i tuoi file, i tuoi contatti e il tuo accesso ad altri servizi dipendono da un unico account, la sua sospensione basta a tagliarti fuori da una gran parte della tua vita. I termini di utilizzo possono cambiare, un servizio può diventare a pagamento o scomparire, e non hai voce in capitolo.

Il terzo è collettivo: **sovranità**. Un paese, un'azienda o un'associazione i cui strumenti dipendono da poche imprese straniere non controlla né la disponibilità di quegli strumenti né il destino dei propri dati. Scegliere [[FOSS|software libero]] e provider di hosting indipendenti aiuta a costruire un mondo digitale più diversificato e resiliente.

## Software libero, open source, gratuito: cosa li differenzia

Queste parole ricorrono constantly quando si cerca un'alternativa, e vengono spesso confuse. In inglese, "free" da solo è ambiguo: può significare libertà o prezzo.

Il **software libero** garantisce quattro libertà ai suoi utenti: usarlo per qualsiasi scopo, studiarne il codice, modificarlo e redistribuirlo, anche per guadagnarci. Queste libertà impediscono a un editore di rinchiuderti: se il progetto cambia rotta, altri possono prenderne il codice e portarlo avanti. Firefox, LibreOffice o Signal sono software libero.

L'**open source** si riferisce in pratica allo stesso software, sotto le stesse licenze. Il termine evidenzia un metodo di sviluppo aperto, dove "software libero"强调 la libertà degli utenti. Eppure viene spesso usato male: il codice che è merely pubblicato non è open source se la sua licenza ne vieta il riutilizzo.

**Gratuito** parla solo del prezzo. Chrome, Gmail o WhatsApp non costano nulla ma sono chiusi: non c'è modo di verificare cosa fanno con i tuoi dati, che è esattamente come li paghi. Viceversa, il software libero può essere a pagamento o offrire un piano a pagamento, come Bitwarden o Proton.

**Non commerciale** descrive una licenza che rende il codice leggibile e modificabile, ma vieta l'uso commerciale senza il consenso dell'editore. Il software non è allora né software libero né open source, poiché manca una delle libertà: questo è il caso di [Anytype](https://anytype.io), un'app crittografata per note personali e database.

| Tipo | <div class="text-center">Usare per qualsiasi scopo</div> | <div class="text-center">Studiare il codice</div> | <div class="text-center">Modificare</div> | <div class="text-center">Redistribuire</div> | Prezzo | Esempi |
| --- | --- | --- | --- | --- | --- | --- |
| Software libero | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | Gratuito o a pagamento | Firefox, LibreOffice, Signal |
| Open source | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | Gratuito o a pagamento | Brave, Bitwarden, Proton Mail |
| Non commerciale | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> senza uso commerciale</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì,</span> senza scopo di lucro</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sì,</span> senza scopo di lucro</div> | Gratuito o a pagamento | Anytype |
| Proprietario gratuito | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> ai termini dell'editore</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | Gratuito | Chrome, WhatsApp, Gmail |

## Le alternative, dalla più semplice alla più avanzata

Non c'è bisogno di cambiare tutto in un fine settimana: una transizione troppo brusca scoraggia rapidamente. Le alternative sotto sono ordinate dalla più semplice alla più avanzata, e per ogni uso, la più accessibile viene prima. I primi passi richiedono pochi minuti, senza perdere nulla; gli ultimi richiedono un po' di tempo e abilità tecnica.

| Difficoltà                                                 | Servizio GAFAM                  | Alternative                                 |
| ---------------------------------------------------------- | ------------------------------ | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Facile</span>   | Google Search                  | DuckDuckGo, Startpage, SearXNG               |
| <span class="badge badge-soft badge-success">Facile</span>   | Chrome, Edge, Safari           | Brave, Firefox, LibreWolf, Tor Browser       |
| <span class="badge badge-soft badge-success">Facile</span>   | Google Translate               | Traduzione Firefox, LibreTranslate          |
| <span class="badge badge-soft badge-success">Facile</span>   | WhatsApp, Messenger            | Signal, Session, Matrix                      |
| <span class="badge badge-soft badge-success">Facile</span>   | Facebook, X, Instagram         | Mastodon, Nostr                              |
| <span class="badge badge-soft badge-success">Facile</span>   | Google Maps, YouTube           | CoMaps, OsmAnd, NewPipe, FreeTube            |
| <span class="badge badge-soft badge-warning">Medio</span> | Gmail, Outlook                 | Proton Mail, Tuta                            |
| <span class="badge badge-soft badge-warning">Medio</span> | Un indirizzo email ovunque   | Alias Proton o Tuta, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Medio</span> | Il gestore di Google o Apple    | Bitwarden, KeePassXC                         |
| <span class="badge badge-soft badge-warning">Medio</span> | Google Drive, OneDrive, iCloud | Proton Drive, Nextcloud                      |
| <span class="badge badge-soft badge-warning">Medio</span> | Google Docs, Microsoft 365     | CryptPad, OnlyOffice, LibreOffice            |
| <span class="badge badge-soft badge-warning">Medio</span> | ChatGPT, Gemini, Copilot       | LM Studio, Ollama, con Mistral o Qwen      |
| <span class="badge badge-soft badge-error">Avanzato</span> | L'Android di Google, iOS          | /e/OS, GrapheneOS, LineageOS                 |
| <span class="badge badge-soft badge-error">Avanzato</span> | Windows, macOS                 | Linux Mint, Ubuntu, Fedora, Omarchy          |
| <span class="badge badge-soft badge-error">Avanzato</span> | Il cloud dei GAFAM                    | Nextcloud, Immich, Vaultwarden               |

### Il motore di ricerca

<span class="badge badge-soft badge-success">Facile</span>

Questo è il cambiamento più semplice: un'impostazione nel tuo browser. Google registra ogni tua ricerca e le usa per profilarti. [DuckDuckGo](https://duckduckgo.com) non conserva la tua cronologia e funziona proprio come Google. [Startpage](https://www.startpage.com) mostra i risultati di Google senza trasmettere la tua identità, e Brave Search si basa sul proprio indice. I più curiosi possono provare SearXNG, un meta-motore di ricerca libero che puoi anche ospitare tu stesso.

### Il browser web

<span class="badge badge-soft badge-success">Facile</span>

Il browser vede tutto ciò che fai online: i siti web visitati, i moduli compilati, le password digitate. Eppure Chrome è costruito dalla più grande azienda pubblicitaria del mondo, ed Edge da Microsoft; entrambi sono legati all'account del loro editore.

Il più semplice è [Brave](https://brave.com): costruito sulla base libera di Chrome, ne mantiene l'aspetto e importa i tuoi segnalibri, ma blocca pubblicità e tracker out of the box. Puoi disattivare le sue funzioni di criptovaluta e intelligenza artificiale se non le usi. [Firefox](https://www.mozilla.org/firefox/) è il principale browser libero che non si basa sul motore di Google; ha bisogno di un po' di configurazione, come aktivieren la protezione avanzata dal tracciamento e aggiungere l'estensione uBlock Origin. [LibreWolf](https://librewolf.net) è una sua versione già configurata per la privacy. Infine, il browser [[Tor]] instrada la tua connessione attraverso diversi relay per nascondere il tuo indirizzo IP; più lento, è meglio riservarlo agli usi che richiedono anonimato.

Firefox e LibreWolf traducono anche le pagine direttamente sul tuo computer, senza inviarle a un server. Per un testo, [LibreTranslate](https://libretranslate.com) sostituisce Google Translate: questo traduttore software libero può essere usato online o self-hosted.

### Conversazioni e social network

<span class="badge badge-soft badge-success">Facile</span>

WhatsApp crittografa il contenuto dei messaggi, ma Meta raccoglie i metadati: chi parla con chi, quando e quanto spesso. Signal è l'alternativa più facile da adottare: funziona come WhatsApp, con il tuo numero di telefono. [Session](<%= tutorial_path("session-messaging") %>) va oltre non chiedendo nemmeno un numero, e Matrix si adatta a grandi gruppi, o a un collettivo che vuole il proprio server. Tutti e tre sono [[E2EE|crittografia end-to-end]].

Un'app di messaggistica è utile solo se i tuoi amici e familiari la usano: suggerisci loro di installare la stessa app e aiutali a fare il passo.

Per pubblicare e seguire le notizie, Mastodon assomiglia a X e funziona con un account semplice. [[Nostr]] richiede di gestire una chiave privata, ma nessuna piattaforma può eliminare il tuo account lì. L'articolo sul [workshop #KipInTouche](<%= blog_path("workshop-kipintouche") %>) confronta questi strumenti in dettaglio.

### Mappe e video

<span class="badge badge-soft badge-success">Facile</span>

Basta installare un'app. Le mappe libere di [[OSM|OpenStreetMap]] sono spesso più dettagliate di quelle di Google, specialmente per sentieri e negozi locali. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), molto semplice, e OsmAnd, più completo, le usano offline, senza localizzarti per conto di terzi.

Per guardare YouTube senza account o tracciamento, NewPipe su Android e FreeTube su computer agiscono come client. PeerTube, una piattaforma video federata che chiunque può ospitare, ti permette anche di pubblicare i tuoi video.

### Email

<span class="badge badge-soft badge-warning">Medio</span>

Cambiare il tuo indirizzo email richiede un po' più di organizzazione, poiché è ciò che ti permette di recuperare le password di quasi tutti i tuoi account. [Proton Mail](https://proton.me/mail), con sede in Svizzera, e [Tuta](https://tuta.com), con sede in Germania, crittografano i tuoi messaggi e non ne leggono il contenuto. Entrambi offrono anche un calendario e contatti crittografati, che sostituiscono Google Calendar.

Per cambiare senza perdere nulla, conserva il tuo vecchio indirizzo per un po' e inoltralo al nuovo, mentre aggiorni i tuoi account e avverti i tuoi contatti.

Cogli l'occasione per smettere di dare lo stesso indirizzo a tutti. Usato ovunque, permette di incrociare i tuoi account da un servizio all'altro, e la minima falla di dati lo consegna agli spammer. Un alias è un indirizzo sostituto che inoltra i messaggi alla tua casella di posta reale: ne crei uno per sito web, e lo disattivi se inizia a ricevere spam, senza toccare il resto. Il più semplice è usare gli alias integrati in Proton o Tuta; servizi dedicati come [SimpleLogin](https://simplelogin.io), parte di Proton, o [addy.io](https://addy.io), che è open source, li generano con un clic dal browser.

### Password

<span class="badge badge-soft badge-warning">Medio</span>

Affidare le tue password al browser di Google o al portachiavi di Apple approfondisce la tua dipendenza dal loro account. [Bitwarden](https://bitwarden.com), software libero, sincronizza le tue password su tutti i tuoi dispositivi e importa quelle di Chrome con pochi clic. [KeePassXC](https://keepassxc.org) memorizza tutto in un file crittografato che conservi tu; sei tu a sincronizzare e fare backup.

### Archiviazione e documenti

<span class="badge badge-soft badge-warning">Medio</span>

Spostare i tuoi file richiede tempo, specialmente se sono molti. Proton Drive è l'opzione più semplice, crittografata end-to-end, nello stesso account di Proton Mail. [Nextcloud](https://nextcloud.com) sostituisce Google Drive, ma anche il calendario, i contatti e la galleria fotografica: apri un account presso un host di fiducia o installalo sul tuo server se sei a tuo agio con la parte tecnica.

Per i documenti, [CryptPad](https://cryptpad.org) permette a più persone di scrivere testi e fogli di calcolo crittografati online, senza nulla da installare, proprio come Google Docs. Su computer, [OnlyOffice](https://www.onlyoffice.com), vicino a Microsoft Office, e [LibreOffice](https://www.libreoffice.org) lo sostituiscono senza abbonamento.

### Intelligenza artificiale

<span class="badge badge-soft badge-warning">Medio</span>

Ogni domanda fatta a ChatGPT, Gemini o Copilot va ai server del loro editore, insieme a ciò che rivela sulla tua salute, il tuo lavoro o i tuoi piani. L'unico modo per tenere questi scambi per te è eseguire il modello sulla tua macchina: nulla esce da casa tua, e l'assistente funziona anche offline.

Il più semplice è installare [LM Studio](https://lmstudio.ai), che scarica un modello e lo usa come ChatGPT, senza account e senza riga di comando. I cosiddetti modelli aperti pubblicano i loro pesi, spesso sotto una licenza libera, ma raramente i dati usati per addestrarli: quelli di Mistral, un'azienda francese, o Qwen, di Alibaba, più capace ma discreta su argomenti sensibili per Pechino. Conta su un computer recente con almeno 16 GB di memoria; una buona scheda grafica rende le risposte molto più veloci, e i modelli piccoli restano meno rilevanti dei grandi servizi online.

Per accedervi da tutti i tuoi dispositivi, [Ollama](https://ollama.com) esegue il modello su un server, a casa o su un [[VPS]], e [Open WebUI](https://openwebui.com) gli dà un'interfaccia web in stile ChatGPT. Senza scheda grafica, tuttavia, un VPS può gestire solo modelli piccoli, e quelli che ce l'hanno sono costosi da affittare.

### Il telefono

<span class="badge badge-soft badge-error">Avanzato</span>

Lo smartphone è il dispositivo che sa di più su di noi. Un telefono Android standard invia constantly dati a Google, e un iPhone ti rende completamente dipendente dalle scelte di Apple, poiché solo lui decide quali app sono permesse. Cambiare il sistema di un telefono è un passo più tecnico: cancella il suo contenuto, ed è meglio farlo su un dispositivo con backup, o anche di ricambio.

Il più semplice è comprare un telefono venduto con [/e/OS](https://e.foundation), un Android di origine francese privato dei servizi Google. [GrapheneOS](https://grapheneos.org), più sicuro, si installa da un semplice browser web, ma mainly su telefoni Pixel, il che è somewhat ironico: una volta installato, Google non ha più accesso ad esso. L'articolo <%= article_link_to(Blog, "grapheneos-private-phone") %> dettaglia le sue protezioni, la scelta del telefono e la sua installazione. [LineageOS](https://lineageos.org) funziona su molti modelli, ma la sua installazione richiede più passi.

Le app vengono poi installate da Aurora Store, che dà accesso al catalogo del Play Store senza account Google, o da [F-Droid](https://f-droid.org), che offre solo software libero.

### Il computer

<span class="badge badge-soft badge-error">Avanzato</span>

Windows e macOS possono cedere il passo a Linux. [Linux Mint](https://linuxmint.com), la cui interfaccia ricorda Windows, è la distribuzione più accogliente per i principianti; Ubuntu e Fedora sono altre scelte comuni. Puoi prima provare Linux Mint da una chiavetta USB, senza installare nulla. Per chi è a proprio agio con la tastiera, [Omarchy](https://omarchy.org) offre un desktop moderno, completamente configurato, guidato da scorciatoie invece del mouse. Linux dà anche una seconda vita ai computer che Windows ritiene troppo vecchi.

### Il server domestico

<span class="badge badge-soft badge-error">Avanzato</span>

Come ultimo passo, puoi ospitare i tuoi servizi: i tuoi file, le tue foto o il tuo assistente IA restano allora fisicamente a casa. Su un piccolo computer dedicato, come un mini PC, puoi installare app come Nextcloud per i file, Immich per le foto, Vaultwarden per le password, Ollama e Open WebUI per l'IA, o un [[Node|nodo]] Bitcoin.

Un server domestico resta acceso tutto il tempo e dipende dalla tua connessione: prevedi un backup dei tuoi dati su un altro supporto.

## Adottare una buona igiene digitale

Cambiare strumenti non basta se continui a spargere i tuoi dati ovunque. Alcune abitudini, valide whatever software usi, riducono greatly le tracce che lasci: creare un alias email per sito web, chiudere gli account che non usi più, evitare servizi che richiedono un documento d'identità, fare consegne in un punto di ritiro, o tagliare l'accesso delle app al microfono, alla fotocamera e alla tua posizione.

L'articolo <%= article_link_to(Blog, "digital-hygiene") %> dettaglia queste abitudini e mostra da dove iniziare.

## I limiti da conoscere

De-GAFAMizzare richiede sforzo. Alcune alternative sono meno rifinite dei servizi dei GAFAM, e il self-hosting significa mantenere il tuo server, fare backup e applicare aggiornamenti. Passare attraverso un host non profit o un servizio a pagamento ma rispettoso è spesso un buon compromesso. Il costo è infatti un buon segno: un servizio per cui paghi ha meno ragioni di venderti.

L'obiettivo non è la purity, ma l'autonomia: ogni servizio sostituito riduce la tua esposizione e la tua dipendenza. Tenere un account Google per un uso specifico, mentre hai ripreso il controllo del resto, è molto meglio che non cambiare nulla.

## Andare oltre

Uscire dai GAFAM e uscire dalle banche fanno parte dello stesso movimento: riprendere il controllo degli strumenti da cui dipendiamo ogni giorno. Per continuare, scopri come [comunicare in privato con Session](<%= tutorial_path("session-messaging") %>), [iniziare su Nostr](<%= tutorial_path("nostr-social-network") %>) o [usare un wallet Monero](<%= tutorial_path("cakewallet-monero") %>).

## Link utili

- [Dégooglisons Internet, di Framasoft](https://degooglisons-internet.org) (in francese)
- [Privacy Guides, un confronto di strumenti che rispettano la privacy](https://www.privacyguides.org/en/)
- [AlternativeTo, per trovare un'alternativa a un software](https://alternativeto.net)
