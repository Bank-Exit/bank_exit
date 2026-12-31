WhatsApp, Telegram o Signal richiedono un numero di telefono per creare un account, e quel numero è spesso sufficiente a collegare un account di messaggistica a un'identità reale. **Session** funziona in modo diverso: l'app non chiede né numero di telefono né indirizzo email, [[E2EE|crittografa i messaggi end-to-end]] e li instrada attraverso una rete decentralizzata che nasconde il tuo [[IP|indirizzo IP]]. È l'app di messaggistica che il collettivo raccomanda per l'uso quotidiano; questo tutorial ti mostra come installarla e inviare il tuo primo messaggio.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Tutorial di messaggistica SESSION incensurabile! - 12 min - stop Telegram censorship #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## Perché scegliere Session?

Le app di messaggistica mainstream si basano sui server di una singola azienda, soggetta alle leggi di un singolo paese. Possono essere costrette a consegnare metadati, come chi parla con chi e quando, o essere bloccate da un giorno all'altro. Session funziona su una rete di [[Node|nodi]] distribuiti in tutto il mondo, senza server centrale: non c'è directory utenti da sequestrare né punto singolo da interrompere.

Il sito web [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) confronta le app di messaggistica in dettaglio in base a quanto bene rispettano la privacy, se vuoi vedere dove si posiziona Session tra le altre.

## Installa Session

Session è disponibile su telefoni e computer. Scarica la versione che corrisponde al tuo dispositivo:

<%= render "tutorials/session_messaging/session_download" %>

Gli screenshot di questo tutorial sono stati scattati su Windows, ma i passi sono gli stessi sulle altre piattaforme.

## Crea il tuo account

Al primo avvio, clicca **Crea account**. Session ti dà immediatamente un identificatore pubblico, l'Account ID: una lunga stringa di caratteri che inizia con `05`. Svolge il ruolo di un numero di telefono senza rivelare nulla su di te, ed è ciò che condividerai con i tuoi contatti.

![Crea account](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Poi scegli un nome visualizzato. È il nome che vedranno i tuoi contatti; non deve essere univoco né corrispondere al tuo nome reale.

![Scegli un nome visualizzato](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

Raggiungi poi la schermata home di Session, che elencherà le tue conversazioni.

![Accedi al dashboard dei messaggi](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Aggiungi un contatto e invia un messaggio

Per scrivere a qualcuno, clicca **Nuovo messaggio**, poi incolla l'Account ID del tuo contatto o scansiona il suo codice QR.

![Crea un nuovo messaggio](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Aggiungi un contatto](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

Non resta che scrivere il tuo primo messaggio. Session ti permette anche di inviare file e messaggi vocali, e fare chiamate.

![Invio del primo messaggio](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Fai il backup della tua password di recupero

Poiché Session non conosce né il tuo numero di telefono né il tuo indirizzo email, non esiste una procedura "password dimenticata". Il tuo account si basa interamente sulla tua **password di recupero**, una serie di parole che troverai nelle impostazioni dell'app. Ti permette di recuperare il tuo account e i contatti su un nuovo dispositivo, o usare Session sia sul tuo telefono che sul tuo computer: basta installare l'app e scegliere di ripristinare un account esistente.

![Backup password di recupero](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Copia la tua password di recupero a mano, o conservala in un gestore di password sicuro. Non farne mai uno screenshot e non condividerla mai con nessuno: chiunque la conosca può impersonarti. Senza di essa, un dispositivo perso significa un account perso.

## Link utili

- [Sito web ufficiale di Session](https://getsession.org/)
- [Confronto app di messaggistica su PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
