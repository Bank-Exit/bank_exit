Il tuo telefono sa dove dormi, chi chiami, cosa compri e a che ora ti alzi. Su un telefono Android normale, gran parte di queste informazioni va a Google; su un iPhone, Apple decide da sola cosa ti è permesso installare. [GrapheneOS](https://grapheneos.org) offre una terza via: un [[FOSS]] Android, privato di Google e indurito per la sicurezza, che si installa da un semplice browser web. Questo articolo spiega cosa cambia, su quali telefoni funziona, come installarlo e a cosa devi rinunciare. Approfondisce il passo del telefono, il più avanzato dell'articolo <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## Il tuo telefono sa troppo

Un telefono Android comprato in negozio non è solo un telefono: è anche un sensore che lavora per Google. I servizi Google, preinstallati e impossibili da disinstallare, hanno accesso privilegiato al sistema. Invia regularly la tua posizione, la lista delle tue app, le tue ricerche o i tuoi contatti, anche quando non usi alcuna app Google. Il produttore del telefono aggiunge spesso le proprie app, che raccolgono dati anche loro.

GrapheneOS sostituisce tutto questo software con un sistema che non contiene alcun servizio Google e non invia nulla senza il tuo consenso.

```mermaid
---
title: 📱 Android normale
---
flowchart LR
    P["📱 Il tuo telefono"]
    G["🏢 Servizi<br/>Google preinstallati"]
    D1["📍 Posizione"]
    D2["📇 Contatti"]
    D3["📦 App<br/>usate"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ Con GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Il tuo telefono", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 App isolate,<br/>permesse una per una"]
    N["🌐 Solo ciò che<br/>tu permetti"]

    P --> A
    A --> N
```

## GrapheneOS in poche parole

GrapheneOS è un sistema operativo per smartphone, costruito dalla versione open source di Android pubblicata da Google. I suoi sviluppatori rimuovono tutto ciò che appartiene a Google, poi lo induriscono: correggono vulnerabilità, rafforzano le protezioni del sistema e aggiungono impostazioni sulla privacy che Android non offre.

Il progetto è gestito da una fondazione non profit con sede in Canada e finanziato da donazioni. Il suo codice è pubblico e open source: chiunque può verificare cosa fa. L'interfaccia resta quella di Android: trovi una schermata home, notifiche e impostazioni familiari, e la maggior parte delle app funziona come prima.

> [!NOTE]
> GrapheneOS non è un telefono, ma software che sostituisce il sistema originale. Si installa su un telefono compatibile, oggi un Google Pixel: un'ironia che fa sorridere, ma una volta installato GrapheneOS, Google non ha più accesso al dispositivo.

## Cosa cambia GrapheneOS nella vita quotidiana

### Privacy sotto il tuo controllo

GrapheneOS aggiunge autorizzazioni che Android non offre, per decidere precisamente cosa può fare ogni app:

- **Rete**: puoi negare a un'app qualsiasi accesso a internet. Una tastiera, una calcolatrice o un'app di note non ne ha bisogno.
- **Sensori**: l'accelerometro o la bussola, spesso accessibili senza chiedere, possono essere bloccati.
- **Contatti e file limitati**: invece di dare accesso a tutta la tua rubrica o a tutte le tue foto, scegli alcuni contatti o alcune cartelle. L'app pensa di avere accesso a tutto, ma vede solo ciò che hai scelto di mostrarle.

### Profili per compartimentalizzare la tua vita

Un telefono GrapheneOS può contenere più **profili**, come più telefoni in uno. Ogni profilo ha le proprie app, file e account, senza accesso agli altri. Puoi per esempio tenere un profilo principale senza alcuna app Google, e un secondo profilo per le poche app che ne hanno bisogno.

```mermaid
---
title: Un telefono, due profili separati
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Il tuo telefono GrapheneOS", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Profilo<br/>principale"]
    SECOND["🧳 Secondo<br/>profilo"]
    M1["💬 Signal"]
    M2["🪙 Monero<br/>wallet"]
    M3["🗺️ CoMaps"]
    S1["🧩 Google Play<br/>sandboxed"]
    S2["🏦 App<br/>bancaria"]
    S3["🚆 App di<br/>trasporto"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

I due profili non condividono nulla: un'app nel secondo profilo non può né leggere i tuoi messaggi né conoscere i tuoi contatti del profilo principale.

### Sicurezza più forte

GrapheneOS protegge anche il telefono da attacchi e accesso fisico:

- gli **aggiornamenti di sicurezza** vengono rilasciati rapidamente e si installano automaticamente in background;
- il telefono **si riavvia da solo** dopo 18 ore senza essere sbloccato, di default: i tuoi dati tornano allora al loro stato più protetto, il che rende molto più difficile estrarre dati da un telefono rubato o sequestrato;
- la **porta USB-C** può rifiutare qualsiasi connessione dati quando lo schermo è bloccato;
- un **PIN di coercizione** opzionale cancella tutto il telefono se viene inserito al posto del codice abituale;
- sul Pixel 8 e successivi, una protezione hardware della memoria blocca un'intera famiglia di vulnerabilità usate dagli spyware.

## E le app?

La domanda surge sempre: "Le mie app funzioneranno?" La risposta è sì per la grande maggioranza, con alcune eccezioni che vale la pena conoscere.

### Dove trovare le tue app

- Il **GrapheneOS App Store** fornisce alcune app essenziali, incluso Google Play sandboxed, descritto sotto.
- [F-Droid](https://f-droid.org) offre solo software libero e open source, senza pubblicità o tracciamento.
- [Accrescent](https://accrescent.app), lo store raccomandato da GrapheneOS e disponibile nel proprio, verifica la firma e l'origine di ogni app. Ancora in alpha, offre per ora solo un piccolo catalogo.
- [Zapstore](https://zapstore.dev) è uno store decentralizzato, costruito su [[Nostr]]: ogni app è firmata dal suo sviluppatore, con la sua chiave Nostr.
- **Aurora Store** dà accesso al catalogo del Play Store senza account Google.

### Google Play, ma sandboxed

Alcune app non funzionano senza i servizi Google, per ricevere notifiche per esempio. GrapheneOS ti permette di installare Google Play in una [[Sandbox|sandbox]], come **app ordinaria**, senza alcun privilegio: ha accesso solo a ciò che permetti, come qualsiasi altra app. Installato in un secondo profilo, Google Play non vede nemmeno nulla del tuo profilo principale.

### App bancarie e pagamento contactless

Questo è il limite principale, e riguarda direttamente l'uscita dalle banche. La maggior parte delle app bancarie funziona, ma alcune verificano che il telefono esegua il sistema certificato da Google, e si rifiutano di aprirsi su GrapheneOS. La comunità mantiene una [lista aggiornata di app bancarie compatibili](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/): controllala prima di iniziare.

Il pagamento contactless con Google Wallet non funziona, perché Google lo riserva ai sistemi che certifica. Una carta bancaria, contante o un pagamento in criptovaluta restano alternative semplici.

> [!TIP]
> Per le tue criptovalute, GrapheneOS è un'ottima scelta: un wallet come Cake Wallet si installa da Accrescent o dal suo repository F-Droid, e puoi rimuovergli qualsiasi autorizzazione non necessaria. Puoi anche collegarlo al tuo [[Node|nodo]], come spiegato nel tutorial <%= article_link_to(Tutorial, "monero-node-easymonerod") %>.

## Quale telefono scegliere

GrapheneOS attualmente funziona solo su telefoni **Google Pixel**. Questa scelta non ha nulla di ideologico: sono gli unici telefoni sul mercato che permettono di installare un altro sistema mantenendo tutte le protezioni hardware, specialmente il bootloader bloccato e il chip di sicurezza.

GrapheneOS segue il calendario di aggiornamento di Google. È quindi meglio scegliere un modello recente, ancora supportato per diversi anni:

| Modello              | Aggiornamenti fino a | Consiglio                                  |
| ------------------ | ------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Terminato         | Evitare, tranne per test               |
| Pixel 6a           | 2027          | Evitare, supporto in scadenza soon              |
| Pixel 7, 7 Pro, 7a | 2027 a 2028  | Va bene usato, ma supporto più breve   |
| Pixel 8, 8 Pro, 8a | 2030 a 2031  | Buon compromesso, protezione memoria      |
| Pixel 9, 9 Pro, 9a | 2031 a 2032  | Raccomandato, il 9a per un budget piccolo  |
| Pixel 10, 10 Pro   | 2032          | Raccomandato, il supporto più lungo        |

I modelli "a" sono i più economici, e un Pixel usato in buone condizioni è perfectly adatto. Evita tuttavia i telefoni venduti da alcuni operatori, specialmente negli Stati Uniti, il cui bootloader è bloccato e impedisce l'installazione.

Anche il Pixel 10a è supportato. I modelli Pixel 11 lo sono già, ma ancora sperimentalmente.

La scelta si amplierà: nel marzo 2026, Motorola ha annunciato una partnership con GrapheneOS. I primi modelli compatibili sono attesi nel 2027, con sette anni di aggiornamenti.

## Installazione, passo passo

GrapheneOS si installa dal sito web ufficiale, con un **installatore web** che funziona in Chrome, Chromium, Edge o Brave, e un cavo USB. Firefox non funziona, perché non può comunicare con un dispositivo collegato via USB. Non c'è riga di comando da digitare: la pagina ti guida attraverso ogni passo.

> [!WARNING]
> L'installazione cancella tutto il contenuto del telefono. Fai il backup delle tue foto, contatti e file, e soprattutto della [[Seed|frase seed]] dei tuoi wallet, prima di iniziare.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Prepara il telefono"]
    direction LR
        A["⚙️ Abilita<br/>sblocco OEM"]
        B["🔌 Collega il telefono<br/>al computer"]
        C["🔓 Sblocca il<br/>bootloader"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ Installa GrapheneOS"]
    direction LR
        D["💾 Installa GrapheneOS<br/>dal browser"]
        E["🔒 Blocca di nuovo<br/>il bootloader"]
        F["📱 Configura<br/>il telefono"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

Il [[Bootloader|bootloader]] è il programma che avvia il sistema quando il telefono si accende. Sbloccarlo permette di installare GrapheneOS; **bloccarlo di nuovo dopo è essenziale**: è ciò che garantisce, a ogni avvio, che il sistema non è stato modificato. La [guida ufficiale](https://grapheneos.org/install/web) dettaglia ogni passo.

Una volta installato, GrapheneOS si aggiorna da solo, come un telefono ordinario. Non resta che installare le tue app e impostarne le autorizzazioni.

## Una questione francese

Nel novembre 2025, due articoli del giornale francese _Le Parisien_ hanno presentato GrapheneOS come uno strumento preferito dai trafficanti di droga, e un procuratore ha suggerito che il progetto potrebbe essere perseguito se non cooperasse con la giustizia. Gli sviluppatori hanno risposto rimuovendo tutti i loro server dalla Francia.

Questo episodio ricorda un vecchio dibattito: uno strumento che protegge la privacy di tutti può anche aiutare alcuni a sfuggire alla legge, come il contante, la crittografia o il segreto della corrispondenza. GrapheneOS non offre accesso privilegiato alla polizia, né a nessun altro, ed è esattamente ciò che lo rende affidabile per un giornalista, un attivista, una vittima di molestie o semplicemente qualcuno che si rifiuta di essere tracciato. Usare GrapheneOS è perfectly legale.

## Limiti da conoscere

GrapheneOS protegge meglio, ma richiede alcuni compromessi.

- **Solo Pixel.** Devi comprare un telefono Google, in attesa dei modelli Motorola.
- **Alcune app si rifiutano di funzionare**, specialmente app bancarie o di pagamento, e il pagamento contactless con Google Wallet è impossibile.
- **Devi fare scelte.** Autorizzazioni e profili sono potenti, ma richiedono di pensare a cosa ogni app dovrebbe poter fare.
- **Nessun supporto commerciale.** L'aiuto viene dalla documentazione e dal [forum](https://discuss.grapheneos.org) della comunità.

## Alternative a GrapheneOS

GrapheneOS non è l'unico Android senza Google. Le alternative sono più semplici o funzionano su più telefoni, ma proteggono meno bene dagli attacchi. /e/OS e iodéOS sono costruiti da LineageOS, e sostituiscono i servizi Google con **microG**, una riscrittura libera che è sufficiente perché la maggior parte delle app riceva le notifiche o ottenga una posizione, senza account Google.

### /e/OS, l'Android pronto all'uso

Creato dal francese Gaël Duval, fondatore della distribuzione Mandrake Linux, [/e/OS](https://e.foundation) punta prima di tutto alla semplicità. La sua azienda, Murena, vende telefoni con esso già installato, inclusi Fairphone, che Fairphone offre anche nel proprio store: lo accendi e lo usi, come un telefono ordinario. Murena offre anche un account opzionale, con email, calendario e archiviazione online, per sostituire Gmail e Google Drive in una volta.

La sua funzione **Advanced Privacy** blocca i tracker nelle app, può nascondere il tuo indirizzo IP passando attraverso [[Tor]] e dare una posizione falsa alle app che la chiedono senza motivo. D'altra parte, il bootloader può essere bloccato di nuovo solo su alcuni modelli, con le versioni ufficiali del sistema.

### iodéOS, il blocco tracker integrato

Sviluppato da iodé, un'azienda francese, [iodéOS](https://iode.tech) è simile a /e/OS. Il suo punto di forza è un **blocco pubblicità e tracker** integrato nel sistema: funziona in tutte le app e mostra, app per app, le connessioni che ha bloccato. Ti rendi rapidamente conto di quanto chiacchiera un telefono ordinaria in background.

iodé vende anche telefoni con esso preinstallato, nuovi o ricondizionati, inclusi Fairphone. L'azienda blocca il bootloader di nuovo whenever il modello lo permette, il che non è il caso di tutti.

### LineageOS, per estendere la vita di un telefono vecchio

[LineageOS](https://lineageos.org) è il progetto comunitario su cui si basano i due precedenti, successore di CyanogenMod. Funziona su centinaia di modelli, inclusi telefoni che il loro produttore ha smesso di aggiornare da tempo: è il modo migliore per dare una seconda vita a un dispositivo che dorme in un cassetto.

Non contiene alcun servizio Google, né microG di default, e la sua installazione comporta righe di comando. Soprattutto, il bootloader resta sbloccato sulla maggior parte dei modelli: LineageOS protegge bene la tua privacy da Google, molto meno da qualcuno che avrebbe il telefono in mano.

### Come scegliere

- Per la **migliore protezione**, anche in caso di furto o sequestro, scegli GrapheneOS su un Pixel.
- Per un telefono **pronto all'uso**, senza installare nulla, compra un dispositivo con /e/OS o iodéOS.
- Per **riciclare un telefono vecchio** che non è un Pixel, installa LineageOS.

| Sistema                               | Telefoni                   | Punti di forza                                          |
| ------------------------------------ | ------------------------ | -------------------------------------------------- |
| [GrapheneOS](https://grapheneos.org) | Pixel, soon Motorola     | Il più sicuro, profili e autorizzazioni avanzate |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, altri | Venduto preinstallato, di origine francese                |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, altri | Francese, blocco tracker integrato                   |
| [LineageOS](https://lineageos.org)   | Molti modelli         | Estende la vita dei telefoni vecchi                     |

## Andare oltre

GrapheneOS è probabilmente il passo più efficace per proteggere la tua privacy ogni giorno: il telefono è il dispositivo che sa di più su di noi, ed è anche quello con cui paghiamo sempre di più. Completa naturalmente l'approccio presentato nell'articolo <%= article_link_to(Blog, "degafamisation") %>.

Una volta configurato il tuo telefono, segui il tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> per gestire i tuoi monero su di esso, discreutamente.

## Link utili

- [Sito web ufficiale di GrapheneOS](https://grapheneos.org)
- [Guida all'installazione web](https://grapheneos.org/install/web)
- [Funzionalità di GrapheneOS](https://grapheneos.org/features)
- [Forum della comunità](https://discuss.grapheneos.org)
- [Compatibilità app bancarie](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
