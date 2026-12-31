Europäische "Chat-Control"-Projekte, die Institutionen erlauben würden, private Nachrichten zu lesen, in Frankreich angekündigte Identitätsprüfungen, um ein Social-Media-Konto zu öffnen, wachsender Druck auf Plattformen: Unsere Kommunikationen sind zunehmend exponiert. Im Juli 2026 stellte der #KipInTouche-Workshop freie Werkzeuge vor, um die Kontrolle darüber zurückzugewinnen, sei es private Gespräche, Gruppen oder öffentliche Beiträge, ohne von einer einzigen Jurisdiktion oder einem Akteur abzuhängen, der gezwungen werden könnte, deine Daten herauszugeben.

Zwei Familien von Werkzeugen wurden behandelt: verschlüsselte Nachrichtenübermittlung mit Session und Matrix und dezentralisierte soziale Netzwerke mit Nostr und Mastodon. Dieser Artikel fasst das Wesentliche zusammen.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Anti-Zensur-Workshop #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Dezentralisiert oder föderiert

Bevor du ein Werkzeug wählst, musst du verstehen, wie sein Netzwerk organisiert ist, denn davon kommt seine Resistenz gegen Zensur.

In einem **dezentralisierten** Netzwerk, wie Session oder Nostr, hat kein Server eine besondere Rolle: Dein Konto existiert unabhängig von jedem von ihnen und überlebt, wenn einer schließt. Es gibt nichts zu verwalten, aber die Stärke des Ganzen hängt von der Vitalität des Netzwerks ab: Wenn niemand mehr übrig ist, um Knoten zu betreiben, stirbt es aus.

In einem **föderierten** Netzwerk, wie Matrix oder Mastodon, sprechen unabhängige Server miteinander. Dein Konto wird auf einem von ihnen erstellt und verschwindet mit ihm, wenn er ausfällt. Im Gegenzug kannst du deinen eigenen Server betreiben und die volle Kontrolle darüber behalten: Die Resilienz ruht dann auf der Person oder dem Kollektiv, das ihn administriert.

| Kriterium                | Dezentralisiert         | Föderiert                  |
| ------------------------ | --------------------- | -------------------------- |
| Abhängigkeit von einem Server   | Keine                  | An den gewählten Server gebunden  |
| Erste Schritte          | Nichts zu verwalten     | Ein Server zu administrieren     |
| Wenn ein Knoten/Server ausfällt   | Das Konto überlebt  | Das Konto kann verschwinden  |
| Self-Hosting             | Nicht notwendig         | Möglich und empfohlen   |

## Verschlüsselte Nachrichtenübermittlung

### Session

Session nimmt die Verschlüsselungsprinzipien von Signal auf, aber ohne seine Schwachstelle: Signal ist zentralisiert und wird von Amazon in den Vereinigten Staaten gehostet, wo der Cloud Act den Behörden erlaubt, Zugriff auf Daten zu verlangen. Session wendet stattdessen [[E2EE|Ende-zu-Ende-Verschlüsselung]] über ein weltweites Netzwerk von Knoten an, ohne zentralen Server, ohne एकलnen Domainnamen und ohne Jurisdiktion, von der es abhängt. Es für einen Zensor äußerst schwierig zu schließen.

Die Anmeldung erfordert weder eine Telefonnummer noch eine E-Mail-Adresse. Die App funktioniert auf Telefonen und Computern, unterstützt Audioanrufe und verschlüsselt Gruppen von bis zu 50 Personen. Das [Session-Tutorial](<%= tutorial_path("session-messaging") %>) detalliert seine Installation.

> [!NOTE]
> Die Stiftung, die Session wartet, hatte Finanzierungsschwierigkeiten, sikre aber genug, um further sechs bis zwölf Monate fortzufahren. Selbst wenn sie aufhörte, würde das Netzwerk weiterlaufen, solange Knoten aktiv bleiben, genau wie Bitcoin ohne Abhängigkeit von einer Organisation funktioniert.

### Matrix und Element

Matrix ist ein föderiertes, Ende-zu-Ende-verschlüsseltes Messaging-Protokoll, dessen bekanntester Client Element ist. Seine Hauptstärke ist die Gruppengröße: Ein gut dimensionierter Server kann Räume mit mehreren zig Tausend Personen hosten. Element ist im Web ohne Installation unter [app.element.io](https://app.element.io) verfügbar, als Desktop-App für Windows, macOS und Linux und mobil als Element X.

Um ein Konto zu erstellen, wählst du zuerst deinen **Homeserver**, dann einen Benutzernamen und ein starkes Passwort, bevor du deine E-Mail-Adresse bestätigst. Bei der Einstellung der Präferenzen ist es besser, die Datenfreigabe abzulehnen, um Metadaten zu begrenzen.

> [!IMPORTANT]
> Der Standardserver matrix.org hat seinen Sitz im Vereinigten Königreich: Wenn er einer gerichtlichen Anordnung nachkommen müsste, wären alle seine Benutzer betroffen. Bevorzuge einen unabhängigen Server, der von einem Kollektiv oder einem Verein betrieben wird, wie den [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org) der Community, oder betreibe deinen eigenen.

Einmal registriert, kannst du öffentlichen Räumen beitreten, deinen eigenen öffentlichen oder privaten Raum erstellen und deinen Profillink teilen, damit Menschen dich erreichen können. Matrix bittet dich auch, einen Wiederherstellungsschlüssel zu erstellen: Bewahre ihn gut auf, da er dir ermöglicht, deine Nachrichten auf einem neuen Gerät wiederherzustellen und eine kompromittierte Sitzung zu widerrufen, zum Beispiel auf einem gestohlenen Telefon.

Um deinen eigenen Server zu hosten, stellt die Community ein automatisches Installationsskript bereit: Du musst nur den Namen des Servers eingeben. Eine bescheidene Maschine mit etwa 100 GB Festplatte und 4 GB Speicher kann mehrere tausend Benutzer hosten, und ein einfaches Backup der Dateien reicht, um auf eine andere Maschine umzuziehen.

## Dezentralisierte soziale Netzwerke

### Nostr

[[Nostr]] ist ein dezentralisiertes Sozialnetzwerk-Protokoll. Es bietet die Verwendungen von Twitter, Profile, Reaktionen, Reposts und Kommentare, aber ohne zentralen Server: Einmal veröffentlicht und auf mehrere [[Relay|Relays]] kopiert, wird eine Nachricht praktisch unmöglich zu entfernen, sogar für ihren Autor. Das ist seine Hauptstärke gegen Zensur.

Wie bei E-Mail, wo Thunderbird und Outlook dasselbe Protokoll lesen, wird Nostr über Apps namens Clients verwendet:

| Plattform | Empfohlener Client                       | Hinweis                                                                    |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| Web      | [phoenix.social](https://phoenix.social) | Direkter Zugriff, kein Konto erforderlich                                      |
| iPhone   | Damus oder Primal                          | Primal = flüssiger, Damus = widerstandsfähiger                               |
| Android  | Amethyst oder Primal                       | Amethyst = langsamer, aber widerstandsfähig, Primal = flüssig, aber auf einen Cache angewiesen  |

Primal bietet die flüssigste alltägliche Erfahrung, beruht aber auf einem Cache-Server; Amethyst ist vorzuziehen, wenn Resilienz an erster Stelle kommt. Um zu beginnen, lies die [Präsentation des Nostr-Protokolls](<%= blog_path("nostr-protocol") %>) und folge dann dem Tutorial <%= article_link_to(Tutorial, "nostr-social-network") %>.

Nostr unterstützt auch _Zaps_, Bitcoin-Mikrozahlungen über das [[LN|Lightning Network]], um einen Autor oder ein Medium direkt zu unterstützen, ohne Bankkarte. Die Community bevorzugt Monero aus Datenschutzgründen, und Clients, die Monero-Zaps akzeptieren, sind in Entwicklung. Schließlich relay Bridges die Beiträge vieler Medien zu Nostr: Selbst wenn Twitter blockiert würde, könntest du weiterhin die Nachrichten verfolgen.

Um die Community zu finden, suche nach dem Hashtag [#KipInTouche](https://phoenix.social/t/Kipintouche) in deinem Client.

### Mastodon

Mastodon funktioniert nach dem gleichen föderierten Modell wie Matrix, mit einer Oberfläche nahe an der von Twitter. Du erstellst dein Konto auf [mastodon.social](https://mastodon.social) oder einem anderen Server und wählst dann eine App unter den vielen verfügbaren Clients auf Telefon, Computer oder Web.

Entgegen einem verbreiteten Glauben ist Mastodon kein regelloser Raum: Jeder Server hat seine Administratoren, Moderatoren und Verhaltenskodex und kann missbräuchliche Konten ausschließen. Gruppen können öffentlich, nur auf Einladung oder eingeschränkt sein.

> [!IMPORTANT]
> Wie bei Matrix ist die Wahl des Servers entscheidend: mastodon.social hängt von einer Jurisdiktion ab, und rechtlicher Druck auf ihn würde alle seine Benutzer betreffen. Das Ideal bleibt ein Server, der von deinem Kollektiv betrieben wird.

### SimpleX, als Bonus

SimpleX, eine fortgeschrittene Messaging-App, die dir ermöglicht, mehrere Identitäten zu verwalten, wurde am Ende des Workshops erwähnt. Die Community promotet es aus einem einfachen Grund nicht: Werkzeuge zu vervielfachen zerstreut die Benutzer und verhindert, dass jede Plattform eine kritische Masse erreicht.

## Zusammenfassung der Werkzeuge

| Werkzeug                  | Typ                                                      | Architektur                                        | Verwendung                           | Tutorial                                             |
| --------------------- | --------------------------------------------------------- | --------------------------------------------------- | ----------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-info">Dezentralisiert</span> | 1-zu-1 und Gruppen ≤ 50        | [Link](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-success">Föderiert</span>  | Große Gruppen, skalierbar        | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Soziales Netzwerk</span> | <span class="badge badge-info">Dezentralisiert</span> | Zensurresistente Beiträge    | [Link](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Soziales Netzwerk</span> | <span class="badge badge-success">Föderiert</span>  | Moderierte Twitter-Alternative | /                                                    |
| **SimpleX** _(Bonus)_ | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-info">Dezentralisiert</span> | Multiple Identitäten           | /                                                    |

## Wo man anfangen sollte

Das Einfachste ist, mit Session für alltägliche Gespräche zu beginnen, da es nichts zu verwalten gibt, und mit Nostr, um Nachrichten ohne Zensurangst zu verfolgen und zu veröffentlichen. Matrix ergibt vollen Sinn, wenn dein Kollektiv seinen eigenen Server betreiben kann, und Mastodon, wenn du eine öffentliche Präsenz mit Moderation möchtest.

Die Wahl des Telefons ist auch wichtig. Auf dem iPhone entscheidet Apple allein, welche Apps erlaubt sind, was es zu einer Sackgasse für jeden macht, der Resilienz sucht. Android ist offener, obwohl Google beginnt, die Installation von Apps außerhalb des Play Store einzuschränken; der Computer bleibt die freieste Plattform. Im gleichen Geist erwähnte der Workshop [OnlyOffice](https://www.onlyoffice.com), eine freie Alternative zu Microsoft Office, oder LibreOffice, mit einer stärker veralteten Oberfläche.

> [!IMPORTANT]
> Das Ziel ist nicht, all diese Werkzeuge gleichzeitig zu verwenden, sondern auf einige zu konvergieren. Wenn Peter auf Session ist, Paul auf SimpleX und James auf Matrix, findet niemand einander: Wählt zusammen.
