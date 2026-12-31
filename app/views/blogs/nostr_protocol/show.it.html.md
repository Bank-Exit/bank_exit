Gran parte della nostra comunicazione online passa ora attraverso una manciata di piattaforme: social network, app di messaggistica, spazi di pubblicazione. Esse stabiliscono le regole, conservano i nostri dati e possono chiudere un account da un giorno all'altro. [[Nostr]] parte da un'altra idea: invece di un'ulteriore piattaforma, un protocollo aperto che ti permette di pubblicare e scambiare senza dipendere da un server o un'azienda. Questo articolo spiega come funziona, cosa offre e cosa gli manca ancora.

{{toc}}

## Un protocollo, non un'app

Nostr sta per _Notes and Other Stuff Transmitted by Relays_. Non è un social network, ma un insieme di regole condivise che permettono a diverse app di capirsi tra loro, come fa [[HTTP]] per il web o [[SMTP]] per l'email. Puoi scrivere da un'app Android e essere letto da qualcuno che usa un client web, senza che nessuno dei due controlli l'insieme.

Questa separazione tra protocollo e app è al cuore del progetto. La tua identità e la tua rete non sono più legate a uno strumento: puoi cambiare app senza perdere i tuoi follower o i tuoi post.

## Perché un nuovo protocollo

Su un social network tradizionale, tutto passa attraverso il server di una singola azienda. Essa memorizza i dati, decide attraverso i suoi algoritmi cosa vede tutti, e può cambiare le sue regole, limitare un account o cambiare come circolano i contenuti in qualsiasi momento.

```mermaid
flowchart LR
    You["👤 Tu"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Social network"]
    direction TB

    P(("Server centrale"))

    DATA["💾 Dati"]
    ALGO["🤖 Algoritmi"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

Nostr sostituisce questo server unico con molti **[[Relay|relay]]** indipendenti. Ognuno sceglie la propria app e i relay a cui connettersi; finché due persone condividono almeno un relay, possono leggersi.

```mermaid
flowchart TB
    You["👤 Tu"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 App Android <br> (Amethyst)"]
    AppAlice["🍎 App iOS <br> (Damus)"]
    AppBob["🕸️ App web <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Rete Nostr"]
    direction LR
        R1["Relay A"]
        R2["Relay B"]
        R3["Relay C"]
    end

    AppYou --> R1
    AppYou --> R2

    AppAlice --> R2

    AppBob --> R2
    AppBob --> R3

    R1 --- R2
    R2 --- R3
```

## Un'identità basata sulla crittografia

Nostr non chiede né indirizzo email né password. La tua identità è una coppia di chiavi. La [[nsec|chiave privata]] è il tuo segreto: resta sul tuo dispositivo e viene usata per firmare tutto ciò che pubblichi. La [[npub|chiave pubblica]] è il tuo identificatore: la condividi liberamente così gli altri possono trovare il tuo profilo e verificare che i tuoi messaggi vengono davvero da te.

Quando pubblichi, la tua app firma il messaggio con la tua chiave privata, poi lo invia ai tuoi relay. Essi non conoscono mai questa chiave: memorizzano e inoltrano solo messaggi già firmati. L'app del tuo lettore verifica la firma con la tua chiave pubblica, il che garantisce che nessuno بتو impersonarti o alterare il tuo testo lungo il percorso.

```mermaid
sequenceDiagram
    participant You as 👤 Tu
    participant YourApp as 📱 La tua app
    participant Relay as 🌐 Relay
    participant AliceApp as 📱 App di Alice
    participant Alice as 👩 Alice

    You->>YourApp: Scrivere un messaggio
    Note over YourApp: 🔐 Chiave privata<br/>Memorizzata solo sul tuo dispositivo
    YourApp->>YourApp: Firmare il messaggio
    YourApp->>Relay: Pubblicare il messaggio firmato
    Relay-->>AliceApp: Inoltrare il messaggio
    AliceApp-->>Alice: Mostrare il messaggio
```

## Eventi e relay

Tutto ciò che accade su Nostr prende la forma di un **evento**: un post, una reazione, un follow, un aggiornamento del profilo. Ogni evento riunisce un autore, un contenuto, una data e una firma, così resta verificabile ovunque venga copiato.

I relay sono i server che ricevono, conservano e redistribuiscono questi eventi. Chiunque può gestirne uno, pubblico, privato o riservato a una comunità, e ogni utente di solito si affida a più di uno contemporaneamente: se uno chiude o li censura, i loro messaggi restano disponibili altrove.

## Cosa offre Nostr

Il primo vantaggio è la portabilità. Poiché la tua identità è una chiave e non un account, ti segue da un'app all'altra, insieme ai tuoi follow e alla tua cronologia.

Il protocollo è anche completamente aperto: chiunque può costruire un'app, un relay o un servizio complementare senza chiedere permesso. Questa libertà ha già prodotto molto più dei social network: strumenti di pubblicazione long-form, app di messaggistica, marketplace, e persino pagos Bitcoin integrati nei post. Infine, l'assenza di un server centrale rende la rete nel suo insieme difficile da chiudere o censurare.

## Limiti attuali

Questa autonomia ha un prezzo. Tutto si basa sulla chiave privata: se la perdi, perdi la tua identità, e se qualcuno la ruba, può postare in tuo nome, senza servizio clienti che te la restituisca.

> [!WARNING]
> Non condividere mai la tua chiave privata, che inizia con `nsec`, e fai il backup offline. Nessun relay o app পারবে recuperarla per te.

L'esperienza resta anche più tecnica di un social network tradizionale: capire le chiavi e scegliere i relay richiede un po' di apprendimento. Per quanto riguarda la moderazione, non c'è autorità centrale che se ne occupi; le app e i relay offrono i propri filtri, e ogni utente sceglie quelli che gli convengono.

## Nostr tra le tecnologie aperte

Nostr appartiene a una lunga tradizione di strumenti costruiti su standard condivisi invece che su un'azienda:

| Tecnologia                  | Approccio                                                |
| --------------------------- | ------------------------------------------------------ |
| Email                       | Diversi provider compatibili con un protocollo comune     |
| Web                         | Siti web indipendenti collegati da standard aperti           |
| Nostr                       | Identità e messaggi scambiati tramite un protocollo aperto  |
| Social network tradizionali | Una piattaforma generalmente controlla gli account      |

Il suo futuro dipenderà dalla sua capacità di diventare accessibile al pubblico generale senza rinunciare a ciò che lo rende forte: apertura, portabilità e il controllo lasciato all'utente.

## Andare oltre

Per mettere questo in pratica, il tutorial <%= article_link_to(Tutorial, "nostr-social-network") %> ti guida passo passo: crea la tua identità, fai il backup della tua chiave privata, scegli i tuoi primi relay e pubblica un primo messaggio. Puoi poi provare altre app e scoprire un ecosistema in rapida evoluzione.

## Link utili

- [Sito web ufficiale di Nostr](https://nostr.com/)
- [Risorse Nostr](https://nostr.net/)
- [Specifiche del protocollo (NIPs)](https://github.com/nostr-protocol/nips)
- [Trova i tuoi contatti Twitter su Nostr](https://nostr.directory/)
- App: [Primal](https://primal.net/) (web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
