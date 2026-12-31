[[Nostr]] ist ein offenes Protokoll, auf dem dezentralisierte soziale Netzwerke aufgebaut sind. Deine Beiträge werden nicht von einem Unternehmen gespeichert, sondern an [[Relay|Relays]] übertragen, Server, die jeder betreiben kann: Wenn einer von ihnen sie löscht, bleiben sie auf den anderen verfügbar. Dein Konto ist seinerseits nur ein Paar kryptografischer Schlüssel, die allein du kontrollierst. Dieses Tutorial führt dich durch deine ersten Schritte mit **Snort**, einem Nostr-Client, der direkt im Browser läuft.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - dezentralisiertes, unzensierbares Twitter!",
created_at: "2024-08-17"
) %>

{{toc}}

## Erstelle dein Konto auf Snort

Gehe zu [snort.social](https://snort.social) und klicke auf **Registrieren**. Die Registrierung dauert ein paar Bildschirme, und die Schritte sind auf den meisten anderen Nostr-Clients sehr ähnlich.

![Snort-Startseite](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Beginne damit, einen Benutzernamen zu wählen, dann einen Avatar.

![Konto erstellen](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Bild wählen](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

Snort schlägt dann vor, deine Interessen und ein paar Konten zum Folgen auszuwählen, damit dein Feed bei deiner Ankunft nicht leer ist.

![Interessen auswählen](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Freunden folgen](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Schließlich kannst du einige Inhaltstypen in deinem Feed ausblenden, wie Erwachseneninhalte oder Politik. Alle diese Optionen können später geändert werden.

## Eine Identität, die dir gehört

Vielleicht ist dir aufgefallen: Snort fragte weder nach einer E-Mail-Adresse noch nach einer Telefonnummer. Auf Nostr reduziert sich deine Identität auf zwei Schlüssel, die bei der Registrierung generiert werden. Der öffentliche Schlüssel, genannt [[npub]] nach seinen ersten Buchstaben, ist deine Kennung: Er lässt andere dich finden und überprüfen, dass deine Beiträge wirklich von dir stammen. Der private Schlüssel, genannt [[nsec]], signiert diese Beiträge und muss geheim bleiben.

Diese Identität hängt nicht von Snort ab. Du kannst deinen privaten Schlüssel jederzeit in eine andere Nostr-App importieren und dort dein Profil und deine Follows finden.

![Sauberer Feed](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Erkunde deinen Feed und folge Profilen

Hier ist dein Nachrichten-Feed. Um Personen oder Themen zu finden, verwende **Suche** im Menü und klicke dann auf **Folgen** bei den Profilen, die dich interessieren: Ihre Beiträge erscheinen jetzt in deinem Feed.

![Inhalte suchen](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Profilen folgen](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Sichere deinen privaten Schlüssel

Bevor du weitergehst, sichere deinen privaten Schlüssel: Er ist der einzige Weg, dein Konto wiederherzustellen, wenn du das Gerät wechselst oder deinen Browser leerst. Klicke in den Einstellungen auf **Schlüssel exportieren** und schreibe den angezeigten Schlüssel auf, oder die Wiederherstellungsphrase, falls Snort eine anbietet.

![Schlüssel exportieren](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Bestätigung des Schlüsselexports](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Niemand kann einen verlorenen privaten Schlüssel zurücksetzen: Ohne ihn sind dein Konto, deine Kontakte und deine Nachrichten weg. Umgekehrt kann jeder, der ihn kennt, in deinem Namen posten. Bewahre ihn offline auf und teile ihn niemals.

## Bearbeite dein Profil

Du kannst dein Profil jederzeit vervollständigen, indem du dein Bild, Banner oder deine Beschreibung änderst.

![Profil bearbeiten](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Veröffentliche deine erste Notiz

Auf Nostr wird ein Beitrag als Notiz bezeichnet. Klicke auf die Schaltfläche **Neue Notiz** in der unteren linken Ecke, schreibe deine Nachricht in das sich öffnende Fenster und bestätige dann.

![Nachricht veröffentlichen](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Bestätigung der Nachrichtenveröffentlichung](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

Deine Notiz wird sofort an die Relays übertragen, mit denen Snort verbunden ist, und ist von jedem Nostr-Client aus sichtbar.

![Nachricht übertragen](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Gehe davon aus, dass alles, was du auf Nostr veröffentlichst, für immer online bleiben kann. Eine Löschanfrage existiert, aber nichts zwingt Relays, sie zu ehren, und eine Notiz kann auf Relays kopiert werden, die du nicht kennst. Das ist es, was Nostr so zensurresistent macht: Behalte es im Hinterkopf, bevor du postest.

## Weiter gehen

Um im Detail zu verstehen, wie Schlüssel, Relays und Events funktionieren, lies den Artikel <%= article_link_to(Blog, "nostr-protocol") %>. Du kannst dann andere Clients mit derselben Identität ausprobieren, wie Amethyst auf Android, Damus auf iPhone oder Primal im Web und mobil.

## Nützliche Links

- [Snort](https://snort.social)
- [Offizielle Nostr-Website](https://nostr.com/)
