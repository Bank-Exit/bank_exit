I progetti europei di "Controllo Chat" che permetterebbero alle istituzioni di leggere i messaggi privati, i controlli di identità annunciati in Francia per aprire un account social media, la crescente pressione sulle piattaforme: le nostre comunicazioni sono sempre più esposte. Nel luglio 2026, il workshop #KipInTouche ha presentato strumenti liberi per riprenderne il controllo, che si tratti di conversazioni private, gruppi o post pubblici, senza dipendere da una singola giurisdizione o attore che potrebbe essere costretto a consegnare i tuoi dati.

Sono state trattate due famiglie di strumenti: messaggistica crittografata, con Session e Matrix, e social network decentralizzati, con Nostr e Mastodon. Questo articolo riassume l'essenziale.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Workshop Anti-censura #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Decentralizzato o federato

Prima di scegliere uno strumento, devi capire come è organizzata la sua rete, perché è da lì che viene la sua resistenza alla censura.

In una rete **decentralizzata**, come Session o Nostr, nessun server ha un ruolo speciale: il tuo account esiste indipendentemente da ciascuno di essi e sopravvive se uno chiude. Non c'è nulla da amministrare, ma la forza dell'insieme dipende dalla vitalità della rete: se non resta nessuno a gestire i nodi, si spegne.

In una rete **federata**, come Matrix o Mastodon, server indipendenti komunikano tra loro. Il tuo account viene creato su uno di essi e scompare con esso se va giù. In cambio, puoi gestire il tuo server e mantenerne il controllo totale: la resilienza riposa allora sulla persona o colectivo che lo amministra.

| Criterio                | Decentralizzato         | Federato                  |
| ------------------------ | --------------------- | -------------------------- |
| Dipendenza da un server   | Nessuna                  | Legata al server scelto  |
| Primi passi          | Nulla da gestire     | Un server da amministrare     |
| Se un nodo/server va giù   | L'account sopravvive  | L'account può scomparire  |
| Self-hosting             | Non necessario         | Possibile e raccomandato   |

## Messaggistica crittografata

### Session

Session riprende i principi di crittografia di Signal, ma senza il suo punto debole: Signal è centralizzato e ospitato da Amazon negli Stati Uniti, dove il Cloud Act permette alle autorità di richiedere l'accesso ai dati. Session invece applica la [[E2EE|crittografia end-to-end]] su una rete mondiale di nodi, senza server centrale, senza nome di dominio unico e senza giurisdizione da cui dipendere. Chiuderlo sarebbe estremamente difficile per un censore.

La registrazione non richiede né numero di telefono né indirizzo email. L'app funziona su telefoni e computer, supporta chiamate audio e crittografa gruppi fino a 50 persone. Il [tutorial di Session](<%= tutorial_path("session-messaging") %>) dettaglia la sua installazione.

> [!NOTE]
> La fondazione che mantiene Session ha avuto difficoltà di finanziamento, ma ha assicurato abbastanza per continuare per altri sei-dodici mesi. Anche se si fermasse, la rete continuerebbe a funzionare finché restano nodi attivi, proprio come Bitcoin funziona senza dipendere da un'organizzazione.

### Matrix ed Element

Matrix è un protocollo di messaggistica federato e crittografato end-to-end, il cui client più noto è Element. La sua forza principale è la dimensione dei gruppi: un server ben dimensionato può ospitare stanze di diverse decine di migliaia di persone. Element è disponibile sul web senza installazione su [app.element.io](https://app.element.io), come app desktop per Windows, macOS e Linux, e su mobile come Element X.

Per creare un account, scegli prima il tuo **homeserver**, poi un nome utente e una password forte, prima di confermare il tuo indirizzo email. Quando imposti le preferenze, è meglio rifiutare la condivisione dei dati per limitare i metadati.

> [!IMPORTANT]
> Il server di default, matrix.org, ha sede nel Regno Unito: se dovesse conformarsi a un ordine giudiziario, tutti i suoi utenti sarebbero coinvolti. Preferisci un server indipendente gestito da un collettivo o un'associazione, come il [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org) della comunità, o gestisci il tuo.

Una volta registrato, puoi unirti a stanze pubbliche, creare il tuo spazio pubblico o privato, e condividere il tuo link profilo così le persone possono raggiungerti. Matrix ti chiede anche di creare una chiave di recupero: conservala bene, poiché ti permette di recuperare i tuoi messaggi su un nuovo dispositivo e revocare una sessione compromessa, per esempio su un telefono rubato.

Per ospitare il tuo server, la comunità fornisce uno script di installazione automatica: devi solo inserire il nome del server. Una macchina modesta, con circa 100 GB di disco e 4 GB di memoria, può ospitare diverse migliaia di utenti, e un semplice backup dei file è sufficiente per spostarsi su un'altra macchina.

## Social network decentralizzati

### Nostr

[[Nostr]] è un protocollo di social network decentralizzato. Offre gli usi di Twitter, profili, reazioni, repost e commenti, ma senza server centrale: una volta pubblicato e copiato su più [[Relay|relay]], un messaggio diventa praticamente impossibile da rimuovere, anche per il suo autore. Questa è la sua forza principale contro la censura.

Come con l'email, dove Thunderbird e Outlook leggono lo stesso protocollo, Nostr si usa attraverso app chiamate client:

| Piattaforma | Client raccomandato                       | Nota                                                                    |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| Web      | [phoenix.social](https://phoenix.social) | Accesso diretto, nessun account richiesto                                      |
| iPhone   | Damus o Primal                          | Primal = più fluido, Damus = più resiliente                               |
| Android  | Amethyst o Primal                       | Amethyst = più lento ma resiliente, Primal = fluido ma dipende da una cache  |

Primal offre l'esperienza quotidiana più fluida, ma dipende da un server cache; Amethyst è preferibile quando la resilienza viene prima. Per iniziare, leggi la [presentazione del protocollo Nostr](<%= blog_path("nostr-protocol") %>), poi segui il tutorial <%= article_link_to(Tutorial, "nostr-social-network") %>.

Nostr supporta anche gli _zap_, micropagamenti Bitcoin attraverso la [[LN|Lightning Network]] per supportare direttamente un autore o un media, senza carta bancaria. La comunità preferisce Monero per motivi di privacy, e i client che accettano zap Monero sono in sviluppo. Infine, i bridge relayano i post di molti media su Nostr: anche se Twitter fosse bloccato, potresti continuare a seguire le notizie.

Per trovare la comunità, cerca l'hashtag [#KipInTouche](https://phoenix.social/t/Kipintouche) nel tuo client.

### Mastodon

Mastodon funziona sullo stesso modello federato di Matrix, con un'interfaccia vicina a quella di Twitter. Creat il tuo account su [mastodon.social](https://mastodon.social) o un altro server, poi scegli un'app tra i molti client disponibili su telefono, computer o web.

Contrariamente a una credenza comune, Mastodon non è uno spazio senza regole: ogni server ha i suoi amministratori, moderatori e codice di condotta, e può escludere account abusivi. I gruppi possono essere pubblici, solo su invito o ristretti.

> [!IMPORTANT]
> Come con Matrix, la scelta del server è decisiva: mastodon.social dipende da una giurisdizione, e la pressione legale su di esso colpirebbe tutti i suoi utenti. L'ideale resta un server gestito dal tuo collettivo.

### SimpleX, come bonus

SimpleX, un'app di messaggistica avanzata che ti permette di gestire più identità, è stata menzionata alla fine del workshop. La comunità non la promuove per una ragione semplice: moltiplicare gli strumenti disperde gli utenti e impedisce a ogni piattaforma di raggiungere una massa critica.

## Riepilogo degli strumenti

| Strumento                  | Tipo                                                      | Architettura                                        | Uso                           | Tutorial                                             |
| --------------------- | --------------------------------------------------------- | --------------------------------------------------- | ----------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Messaggistica</span>        | <span class="badge badge-info">Decentralizzato</span> | 1-a-1 e gruppi ≤ 50        | [Link](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Messaggistica</span>        | <span class="badge badge-success">Federato</span>  | Gruppi grandi, scalabile        | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Social network</span> | <span class="badge badge-info">Decentralizzato</span> | Post resistenti alla censura    | [Link](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Social network</span> | <span class="badge badge-success">Federato</span>  | Alternativa a Twitter moderata | /                                                    |
| **SimpleX** _(bonus)_ | <span class="badge badge-primary">Messaggistica</span>        | <span class="badge badge-info">Decentralizzato</span> | Identità multiple           | /                                                    |

## Da dove iniziare

Il più semplice è iniziare con Session per le conversazioni quotidiane, poiché non c'è nulla da amministrare, e con Nostr per seguire e pubblicare notizie senza timore della censura. Matrix ha tutto il senso se il tuo collettivo può gestire il proprio server, e Mastodon se vuoi una presenza pubblica con moderazione.

Anche la scelta del telefono conta. Su iPhone, Apple decide da sola quali app sono permesse, il che lo rende un vicolo cieco per chiunque cerchi resilienza. Android è più aperto, anche se Google sta iniziando a limitare l'installazione di app fuori dal Play Store; il computer resta la piattaforma più libera. Nello stesso spirito, il workshop ha menzionato [OnlyOffice](https://www.onlyoffice.com), un'alternativa libera a Microsoft Office, o LibreOffice, con un'interfaccia più datata.

> [!IMPORTANT]
> L'obiettivo non è usare tutti questi strumenti contemporaneamente, ma convergere su alcuni. Se Peter è su Session, Paul su SimpleX e James su Matrix, nessuno si trova: scegliete insieme.
