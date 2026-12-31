WhatsApp, Telegram oder Signal erfordern eine Telefonnummer, um ein Konto zu erstellen, und diese Nummer reicht oft aus, um ein Messaging-Konto mit einer echten Identität zu verknüpfen. **Session** funktioniert anders: Die App fragt weder nach einer Telefonnummer noch nach einer E-Mail-Adresse, [[E2EE|verschlüsselt Nachrichten von Ende zu Ende]] und leitet sie durch ein dezentralisiertes Netzwerk, das deine [[IP|IP-Adresse]] verbirgt. Es ist die Messaging-App, die das Kollektiv für den täglichen Gebrauch empfiehlt; dieses Tutorial zeigt dir, wie du sie installierst und deine erste Nachricht sendest.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Messaging-Tutorial SESSION unzensierbar! - 12 min - stop Telegram censorship #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## Warum Session wählen?

Mainstream-Messaging-Apps beruhen auf den Servern eines einzigen Unternehmens, das den Gesetzen eines einzigen Landes unterliegt. Sie können gezwungen werden, Metadaten herauszugeben, wie wer mit wem und wann spricht, oder über Nacht blockiert werden. Session läuft auf einem Netzwerk von [[Node|Knoten]], die über die ganze Welt verteilt sind, ohne zentralen Server: Es gibt kein Benutzerverzeichnis zu beschlagnahmen und keinen einzelnen Punkt abzuschalten.

Die Website [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) vergleicht Messaging-Apps im Detail danach, wie gut sie die Privatsphäre respektieren, wenn du sehen möchtest, wo Session unter den anderen steht.

## Installiere Session

Session ist auf Telefonen sowie Computern verfügbar. Lade die Version herunter, die zu deinem Gerät passt:

<%= render "tutorials/session_messaging/session_download" %>

Die Screenshots in diesem Tutorial wurden unter Windows aufgenommen, aber die Schritte sind auf den anderen Plattformen die gleichen.

## Erstelle dein Konto

Klicke beim ersten Start auf **Konto erstellen**. Session gibt dir sofort eine öffentliche Kennung, die Account-ID: eine lange Zeichenkette, die mit `05` beginnt. Sie spielt die Rolle einer Telefonnummer, ohne etwas über dich zu verraten, und ist es, was du mit deinen Kontakten teilen wirst.

![Konto erstellen](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Wähle dann einen Anzeigenamen. Es ist der Name, den deine Kontakte sehen werden; er muss nicht eindeutig sein oder mit deinem echten Namen übereinstimmen.

![Anzeigenamen wählen](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

Du erreichst dann den Session-Startbildschirm, der deine Gespräche auflisten wird.

![Auf das Nachrichtendashboard zugreifen](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Füge einen Kontakt hinzu und sende eine Nachricht

Um jemandem zu schreiben, klicke auf **Neue Nachricht**, füge dann die Account-ID deines Kontakts ein oder scanne seinen QR-Code.

![Eine neue Nachricht erstellen](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Einen Kontakt hinzufügen](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

Es bleibt nur noch, deine erste Nachricht zu schreiben. Session lässt dich auch Dateien und Sprachnachrichten senden und Anrufe tätigen.

![Die erste Nachricht senden](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Sichere dein Wiederherstellungspasswort

Da Session weder deine Telefonnummer noch deine E-Mail-Adresse kennt, gibt es kein "Passwort vergessen"-Verfahren. Dein Konto beruht vollständig auf deinem **Wiederherstellungspasswort**, einer Reihe von Wörtern, die du in den App-Einstellungen findest. Es lässt dich dein Konto und deine Kontakte auf einem neuen Gerät wiederherstellen oder Session sowohl auf deinem Telefon als auch auf deinem Computer verwenden: Installiere einfach die App und wähle, ein bestehendes Konto wiederherzustellen.

![Wiederherstellungspasswort-Backup](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Kopiere dein Wiederherstellungspasswort von Hand oder bewahre es in einem sicheren Passwort-Manager auf. Mache niemals einen Screenshot davon und teile es niemals mit jemandem: Wer es kennt, kann sich als du ausgeben. Ohne es bedeutet ein verlorenes Gerät ein verlorenes Konto.

## Nützliche Links

- [Offizielle Session-Website](https://getsession.org/)
- [Messaging-App-Vergleich auf PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
