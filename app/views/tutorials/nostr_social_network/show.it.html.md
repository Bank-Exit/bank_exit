[[Nostr]] è un protocollo aperto su cui sono costruiti i social network decentralizzati. I tuoi post non sono memorizzati da un'azienda ma trasmessi a [[Relay|relay]], server che chiunque può gestire: se uno di essi li elimina, restano disponibili sugli altri. Il tuo account, da parte sua, è solo una coppia di chiavi crittografiche che solo tu controlli. Questo tutorial ti guida nei tuoi primi passi con **Snort**, un client Nostr che funziona direttamente nel browser.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - twitter decentralizzato, incensurabile!",
created_at: "2024-08-17"
) %>

{{toc}}

## Crea il tuo account su Snort

Vai su [snort.social](https://snort.social) e clicca **Registrati**. La registrazione richiede alcune schermate, e i passi sono molto simili sulla maggior parte degli altri client Nostr.

![Homepage di Snort](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Inizia scegliendo un nome utente, poi un avatar.

![Crea account](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Scegli foto](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

Snort suggerisce poi di selezionare i tuoi interessi e alcuni account da seguire, così il tuo feed non è vuoto quando arrivi.

![Seleziona interessi](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Segui amici](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Infine, puoi nascondere alcuni tipi di contenuto dal tuo feed, come contenuti per adulti o politica. Tutte queste scelte possono essere cambiate più tardi.

## Un'identità che ti appartiene

Potresti aver notato: Snort non ha chiesto né indirizzo email né numero di telefono. Su Nostr, la tua identità si riduce a due chiavi generate quando ti registri. La chiave pubblica, chiamata [[npub]] dalle sue prime lettere, è il tuo identificatore: permette agli altri di trovarti e verificare che i tuoi post vengono davvero da te. La chiave privata, chiamata [[nsec]], firma quei post e deve rimanere segreta.

Questa identità non dipende da Snort. Puoi importare la tua chiave privata in un'altra app Nostr in qualsiasi momento e trovare lì il tuo profilo e i tuoi follow.

![Feed pulito](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Esplora il tuo feed e segui profili

Ecco il tuo feed di notizie. Per trovare persone o argomenti, usa **Cerca** nel menu, poi clicca **Segui** sui profili che ti interessano: i loro post appariranno ora nel tuo feed.

![Cerca contenuti](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Segui profili](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Fai il backup della tua chiave privata

Prima di andare oltre, fai il backup della tua chiave privata: è l'unico modo per recuperare il tuo account se cambi dispositivo o cancelli il browser. Nelle impostazioni, clicca **Esporta chiavi** e scrivi la chiave mostrata, o la frase di recupero se Snort ne offre una.

![Esporta chiavi](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Conferma esportazione chiavi](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Nessuno può reimpostare una chiave privata persa: senza di essa, il tuo account, i contatti e i messaggi sono persi. Viceversa, chiunque la conosca può postare in tuo nome. Conservala offline e non condividerla mai.

## Modifica il tuo profilo

Puoi completare il tuo profilo in qualsiasi momento cambiando la tua foto, banner o descrizione.

![Modifica profilo](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Pubblica la tua prima nota

Su Nostr, un post si chiama nota. Clicca il pulsante **Nuova nota** nell'angolo in basso a sinistra, scrivi il tuo messaggio nella finestra che si apre, poi conferma.

![Pubblica messaggio](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Conferma pubblicazione messaggio](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

La tua nota viene immediatamente trasmessa ai relay a cui Snort è connesso, ed è visibile da qualsiasi client Nostr.

![Messaggio trasmesso](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Supponi che qualsiasi cosa pubblichi su Nostr possa rimanere online per sempre. Esiste una richiesta di cancellazione, ma nulla obbliga i relay a onorarla, e una nota può essere copiata su relay che non conosci. Questo è ciò che rende Nostr così resistente alla censura: tienilo a mente prima di postare.

## Andare oltre

Per capire in dettaglio come funzionano chiavi, relay ed eventi, leggi l'articolo <%= article_link_to(Blog, "nostr-protocol") %>. Puoi poi provare altri client con la stessa identità, come Amethyst su Android, Damus su iPhone o Primal su web e mobile.

## Link utili

- [Snort](https://snort.social)
- [Sito web ufficiale di Nostr](https://nostr.com/)
