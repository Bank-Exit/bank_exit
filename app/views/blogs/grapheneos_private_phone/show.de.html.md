Dein Telefon weiß, wo du schläfst, wen du anrufst, was du kaufst und zu welcher Zeit du aufstehst. Auf einem normalen Android-Telefon geht ein großer Teil dieser Informationen an Google; auf einem iPhone entscheidet Apple allein, was du installieren darfst. [GrapheneOS](https://grapheneos.org) bietet einen dritten Weg: ein [[FOSS]]-Android, befreit von Google und für Sicherheit gehärtet, das von einem einfachen Webbrowser aus installiert wird. Dieser Artikel erklärt, was es ändert, auf welchen Telefonen es läuft, wie man es installiert und worauf man verzichten muss. Es vertieft den Telefon-Schritt, den fortgeschrittensten des Artikels <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## Dein Telefon weiß zu viel

Ein im Geschäft gekauftes Android-Telefon ist nicht nur ein Telefon: Es ist auch ein Sensor, der für Google arbeitet. Die Google-Dienste, vorinstalliert und unmöglich zu deinstallieren, haben privilegierten Zugriff auf das System. Sie senden regelmäßig deinen Standort, die Liste deiner Apps, deine Suchanfragen oder deine Kontakte, auch wenn du überhaupt keine Google-App verwendest. Der Telefonhersteller fügt oft seine eigenen Apps hinzu, die ebenfalls Daten sammeln.

GrapheneOS ersetzt all diese Software durch ein System, das keinen Google-Dienst enthält und nichts ohne deine Zustimmung sendet.

```mermaid
---
title: 📱 Normales Android
---
flowchart LR
    P["📱 Dein Telefon"]
    G["🏢 Vorinstallierte<br/>Google-Dienste"]
    D1["📍 Standort"]
    D2["📇 Kontakte"]
    D3["📦 Apps<br/>verwendet"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ Mit GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Dein Telefon", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 Isolierte Apps,<br/>einzeln erlaubt"]
    N["🌐 Nur das, was<br/>du erlaubst"]

    P --> A
    A --> N
```

## GrapheneOS in wenigen Worten

GrapheneOS ist ein Smartphone-Betriebssystem, aufgebaut aus der Open-Source-Version von Android, die von Google veröffentlicht wurde. Seine Entwickler entfernen alles, was zu Google gehört, und härten es dann: Sie beheben Schwachstellen, verstärken die Schutzmaßnahmen des Systems und fügen Datenschutz-Einstellungen hinzu, die Android nicht bietet.

Das Projekt wird von einer gemeinnützigen Stiftung mit Sitz in Kanada geleitet und durch Spenden finanziert. Sein Code ist öffentlich und Open Source: Jeder kann überprüfen, was es tut. Die Oberfläche bleibt die von Android: Du findest einen Startbildschirm, Benachrichtigungen und vertraute Einstellungen, und die meisten Apps funktionieren wie zuvor.

> [!NOTE]
> GrapheneOS ist kein Telefon, sondern Software, die das ursprüngliche System ersetzt. Es wird auf einem kompatiblen Telefon installiert, heute einem Google Pixel: eine Ironie, die zum Lächeln bringt, aber sobald GrapheneOS installiert ist, hat Google keinen Zugriff mehr auf das Gerät.

## Was GrapheneOS im Alltag ändert

### Privatsphäre unter deiner Kontrolle

GrapheneOS fügt Berechtigungen hinzu, die Android nicht bietet, um genau zu entscheiden, was jede App tun kann:

- **Netzwerk**: Du kannst einer App jeden Zugriff auf das Internet verweigern. Eine Tastatur, ein Taschenrechner oder eine Notiz-App braucht ihn nicht.
- **Sensoren**: Der Beschleunigungssensor oder der Kompass, oft ohne Nachfrage zugänglich, können blockiert werden.
- **Begrenzte Kontakte und Dateien**: Anstatt Zugriff auf dein gesamtes Adressbuch oder alle deine Fotos zu geben, wählst du einige Kontakte oder einige Ordner aus. Die App denkt, sie hätte Zugriff auf alles, sieht aber nur, was du ihr zu zeigen gewählt hast.

### Profile, um dein Leben zu compartimentieren

Ein GrapheneOS-Telefon kann mehrere **Profile** enthalten, wie mehrere Telefone in einem. Jedes Profil hat seine eigenen Apps, Dateien und Konten, ohne Zugriff auf die anderen. Du kannst zum Beispiel ein Hauptprofil ohne jegliche Google-App behalten und ein zweites Profil für die wenigen Apps, die sie brauchen.

```mermaid
---
title: Ein Telefon, zwei getrennte Profile
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Dein GrapheneOS-Telefon", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Haupt-<br/>profil"]
    SECOND["🧳 Zweites<br/>profil"]
    M1["💬 Signal"]
    M2["🪙 Monero<br/>wallet"]
    M3["🗺️ CoMaps"]
    S1["🧩 Sandboxed<br/>Google Play"]
    S2["🏦 Banking-<br/>app"]
    S3["🚆 Transport-<br/>app"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

Die beiden Profile teilen nichts: Eine App im zweiten Profil kann weder deine Nachrichten lesen noch deine Kontakte aus dem Hauptprofil kennen.

### Stärkere Sicherheit

GrapheneOS schützt das Telefon auch gegen Angriffe und physischen Zugriff:

- **Sicherheitsupdates** werden schnell veröffentlicht und installieren sich automatisch im Hintergrund;
- das Telefon **startet von selbst neu** nach 18 Stunden ohne Entsperrung, standardmäßig: Deine Daten kehren dann in ihren am besten geschützten Zustand zurück, was das Extrahieren von Daten aus einem gestohlenen oder beschlagnahmten Telefon viel schwieriger macht;
- der **USB-C-Anschluss** kann jede Datenverbindung verweigern, wenn der Bildschirm gesperrt ist;
- eine optionale **Duress-PIN** löscht das ganze Telefon, wenn sie anstelle des üblichen Codes eingegeben wird;
- auf dem Pixel 8 und später blockiert ein Hardware-Speicherschutz eine ganze Familie von Schwachstellen, die von Spyware verwendet werden.

## Was ist mit Apps?

Die Frage kommt immer auf: "Werden meine Apps funktionieren?" Die Antwort ist ja für die große Mehrheit, mit einigen Ausnahmen, die es wert sind, bekannt zu sein.

### Wo du deine Apps findest

- Der **GrapheneOS App Store** stellt einige essentielle Apps bereit, einschließlich sandboxed Google Play, unten beschrieben.
- [F-Droid](https://f-droid.org) bietet nur freie und Open-Source-Software, ohne Werbung oder Tracking.
- [Accrescent](https://accrescent.app), der von GrapheneOS empfohlene Store und in seinem eigenen verfügbar, überprüft die Signatur und Herkunft jeder App. Noch in Alpha, bietet er vorerst nur einen kleinen Katalog.
- [Zapstore](https://zapstore.dev) ist ein dezentralisierter Store, aufgebaut auf [[Nostr]]: Jede App wird von ihrem Entwickler mit ihrem Nostr-Schlüssel signiert.
- **Aurora Store** gibt Zugriff auf den Play-Store-Katalog ohne Google-Konto.

### Google Play, aber sandboxed

Einige Apps funktionieren nicht ohne die Google-Dienste, um zum Beispiel Benachrichtigungen zu empfangen. GrapheneOS lässt dich Google Play in einer [[Sandbox|Sandbox]] installieren, als **gewöhnliche App**, ohne jegliches Privileg: Es hat nur Zugriff auf das, was du erlaubst, wie jede andere App. In einem zweiten Profil installiert, sieht Google Play nicht einmal etwas von deinem Hauptprofil.

### Banking-Apps und kontaktloses Bezahlen

Das ist die Hauptgrenze, und sie betrifft direkt das Verlassen der Banken. Die meisten Banking-Apps funktionieren, aber einige überprüfen, ob das Telefon das von Google zertifizierte System ausführt, und weigern sich, auf GrapheneOS zu öffnen. Die Community pflegt eine aktuelle [Liste kompatibler Banking-Apps](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/): Überprüfe sie, bevor du beginnst.

Kontaktloses Bezahlen mit Google Wallet funktioniert nicht, weil Google es den Systemen vorbehält, die es zertifiziert. Eine Bankkarte, Bargeld oder eine Kryptowährungszahlung bleiben einfache Alternativen.

> [!TIP]
> Für deine Kryptowährungen ist GrapheneOS eine ausgezeichnete Wahl: Eine Wallet wie Cake Wallet installiert von Accrescent oder aus ihrem eigenen F-Droid-Repository, und du kannst ihr jede unnötige Berechtigung entziehen. Du kannst sie auch mit deinem eigenen [[Node|Knoten]] verbinden, wie im Tutorial <%= article_link_to(Tutorial, "monero-node-easymonerod") %> erklärt.

## Welches Telefon wählen

GrapheneOS läuft derzeit nur auf **Google Pixel**-Telefonen. Diese Wahl hat nichts Ideologisches: Sie sind die einzigen Telefone auf dem Markt, die das Installieren eines anderen Systems erlauben, während alle Hardware-Schutzmaßnahmen erhalten bleiben, insbesondere der gesperrte Bootloader und der Sicherheitschip.

GrapheneOS folgt dem Update-Zeitplan von Google. Es ist daher besser, ein aktuelles Modell zu wählen, das noch mehrere Jahre unterstützt wird:

| Modell              | Updates bis | Rat                                  |
| ------------------ | ------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Beendet         | Vermeiden, außer zum Testen               |
| Pixel 6a           | 2027          | Vermeiden, Support endet bald              |
| Pixel 7, 7 Pro, 7a | 2027 bis 2028  | Gebraucht in Ordnung, aber kürzerer Support   |
| Pixel 8, 8 Pro, 8a | 2030 bis 2031  | Guter Kompromiss, Speicherschutz      |
| Pixel 9, 9 Pro, 9a | 2031 bis 2032  | Empfohlen, das 9a für ein kleines Budget  |
| Pixel 10, 10 Pro   | 2032          | Empfohlen, der längste Support        |

Die "a"-Modelle sind die günstigsten, und ein gebrauchtes Pixel in gutem Zustand ist perfectly geeignet. Vermeide jedoch die von einigen Anbietern verkauften Telefone, besonders in den Vereinigten Staaten, deren Bootloader gesperrt ist und die Installation verhindert.

Das Pixel 10a wird auch unterstützt. Die Pixel-11-Modelle bereits, aber noch experimentell.

Die Wahl wird sich erweitern: Im März 2026 kündigte Motorola eine Partnerschaft mit GrapheneOS an. Die ersten kompatiblen Modelle werden 2027 erwartet, mit sieben Jahren Updates.

## Installation, Schritt für Schritt

GrapheneOS installiert von der offiziellen Website, mit einem **Web-Installer**, der in Chrome, Chromium, Edge oder Brave funktioniert, und einem USB-Kabel. Firefox funktioniert nicht, weil es nicht mit einem per USB angeschlossenen Gerät kommunizieren kann. Es gibt keine Befehlszeile einzugeben: Die Seite führt dich durch jeden Schritt.

> [!WARNING]
> Die Installation löscht allen Inhalt des Telefons. Sichere deine Fotos, Kontakte und Dateien, und vor allem die [[Seed|Seed-Phrase]] deiner Wallets, bevor du beginnst.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Telefon vorbereiten"]
    direction LR
        A["⚙️ OEM-Entsperrung<br/>aktivieren"]
        B["🔌 Telefon mit dem<br/>Computer verbinden"]
        C["🔓 Bootloader<br/>entsperren"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ GrapheneOS installieren"]
    direction LR
        D["💾 GrapheneOS<br/>vom Browser installieren"]
        E["🔒 Bootloader<br/>wieder sperren"]
        F["📱 Telefon<br/>einrichten"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

Der [[Bootloader|Bootloader]] ist das Programm, das das System startet, wenn das Telefon eingeschaltet wird. Ihn zu entsperren erlaubt, GrapheneOS zu installieren; **ihn danach wieder zu sperren ist wesentlich**: Es ist das, was bei jedem Start garantiert, dass das System nicht verändert wurde. Der [offizielle Leitfaden](https://grapheneos.org/install/web) detalliert jeden Schritt.

Einmal installiert, aktualisiert sich GrapheneOS selbst, wie ein gewöhnliches Telefon. Es bleibt nur, deine Apps zu installieren und ihre Berechtigungen einzustellen.

## Eine französische Angelegenheit

Im November 2025 stellten zwei Artikel der französischen Zeitung _Le Parisien_ GrapheneOS als ein von Drogenhändlern bevorzugtes Werkzeug dar, und ein Staatsanwalt schlug vor, dass das Projekt verfolgt werden könnte, wenn es nicht mit der Justiz kooperierte. Die Entwickler antworteten, indem sie alle ihre Server aus Frankreich entfernten.

Diese Episode erinnert an eine alte Debatte: Ein Werkzeug, das die Privatsphäre aller schützt, kann auch einigen wenigen helfen, dem Gesetz zu entkommen, wie Bargeld, Verschlüsselung oder das Briefgeheimnis. GrapheneOS bietet keinen privilegierten Zugriff für die Polizei oder irgendjemanden sonst, und genau das macht es für einen Journalisten, einen Aktivisten, ein Opfer von Belästigung oder einfach jemanden vertrauenswürdig, der sich weigert, verfolgt zu werden. GrapheneOS zu verwenden ist perfectly legal.

## Grenzen, die man kennen sollte

GrapheneOS schützt besser, aber es erfordert einige Kompromisse.

- **Nur Pixels.** Du musst ein Google-Telefon kaufen, während du auf die Motorola-Modelle wartest.
- **Einige Apps weigern sich zu funktionieren**, besonders Banking- oder Zahlungs-Apps, und kontaktloses Bezahlen mit Google Wallet ist unmöglich.
- **Du musst Entscheidungen treffen.** Berechtigungen und Profile sind mächtig, erfordern aber, darüber nachzudenken, was jede App tun können sollte.
- **Kein kommerzieller Support.** Hilfe kommt von der Dokumentation und dem Community-[Forum](https://discuss.grapheneos.org).

## Alternativen zu GrapheneOS

GrapheneOS ist nicht das einzige Android ohne Google. Die Alternativen sind einfacher oder laufen auf mehr Telefonen, schützen aber weniger gut gegen Angriffe. /e/OS und iodéOS werden aus LineageOS aufgebaut und ersetzen die Google-Dienste durch **microG**, eine freie Neufassung, die für die meisten Apps ausreicht, um ihre Benachrichtigungen zu empfangen oder einen Standort zu bekommen, ohne Google-Konto.

### /e/OS, das gebrauchsfertige Android

Erstellt vom Franzosen Gaël Duval, Gründer der Mandrake-Linux-Distribution, zielt [/e/OS](https://e.foundation) vor allem auf Einfachheit ab. Sein Unternehmen Murena verkauft Telefone mit vorinstalliertem System, einschließlich Fairphones, die Fairphone auch in seinem eigenen Store anbietet: Du schaltest es ein und verwendest es wie ein gewöhnliches Telefon. Murena bietet auch ein optionales Konto mit E-Mail, Kalender und Online-Speicher, um Gmail und Google Drive auf einmal zu ersetzen.

Seine **Advanced-Privacy**-Funktion blockiert Tracker in Apps, kann deine IP-Adresse durch [[Tor]] verbergen und Apps, die ohne Grund danach fragen, einen falschen Standort geben. Andererseits kann der Bootloader nur auf wenigen Modellen wieder gesperrt werden, mit den offiziellen Versionen des Systems.

### iodéOS, der eingebaute Tracker-Blocker

Entwickelt von iodé, einem französischen Unternehmen, ist [iodéOS](https://iode.tech) ähnlich zu /e/OS. Seine Stärke ist ein in das System integrierter **Werbe- und Tracker-Blocker**: Er funktioniert in allen Apps und zeigt App für App die Verbindungen, die er blockiert hat. Du merkst schnell, wie viel ein gewöhnliches Telefon im Hintergrund plaudert.

iodé verkauft auch Telefone mit vorinstalliertem System, neu oder generalüberholt, einschließlich Fairphones. Das Unternehmen sperrt den Bootloader wieder, whenever das Modell es erlaubt, was nicht bei allen der Fall ist.

### LineageOS, um die Lebensdauer eines alten Telefons zu verlängern

[LineageOS](https://lineageos.org) ist das Community-Projekt, auf dem die beiden vorherigen basieren, Nachfolger von CyanogenMod. Es läuft auf Hunderten von Modellen, einschließlich Telefonen, die ihr Hersteller schon lange nicht mehr aktualisiert: Es ist der beste Weg, einem Gerät, das in einer Schublade schläft, ein zweites Leben zu geben.

Es enthält standardmäßig keinen Google-Dienst und auch kein microG, und seine Installation beinhaltet Befehlszeilen. Vor allem bleibt der Bootloader auf den meisten Modellen entsperrt: LineageOS schützt deine Privatsphäre gut gegen Google, viel weniger gegen jemanden, der das Telefon in den Händen hätte.

### Wie man wählt

- Für den **besten Schutz**, auch im Falle von Diebstahl oder Beschlagnahmung, wähle GrapheneOS auf einem Pixel.
- Für ein **gebrauchsfertiges** Telefon, ohne etwas zu installieren, kaufe ein Gerät mit /e/OS oder iodéOS.
- Um ein **altes Telefon zu recyceln**, das kein Pixel ist, installiere LineageOS.

| System                               | Telefone                   | Stärken                                          |
| ------------------------------------ | ------------------------ | -------------------------------------------------- |
| [GrapheneOS](https://grapheneos.org) | Pixel, bald Motorola     | Das sicherste, fortgeschrittene Profile und Berechtigungen |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, andere | Vorinstalliert verkauft, französischer Herkunft                |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, andere | Französisch, eingebauter Tracker-Blocker                   |
| [LineageOS](https://lineageos.org)   | Viele Modelle         | Verlängert die Lebensdauer alter Telefone                     |

## Weiter gehen

GrapheneOS ist wahrscheinlich der effektivste Schritt, um deine Privatsphäre jeden Tag zu schützen: Das Telefon ist das Gerät, das am meisten über uns weiß, und es ist auch das, womit wir immer mehr bezahlen. Es ergänzt auf natürliche Weise den Ansatz, der im Artikel <%= article_link_to(Blog, "degafamisation") %> präsentiert wird.

Sobald dein Telefon eingerichtet ist, folge dem Tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>, um deine Moneros darauf diskret zu verwalten.

## Nützliche Links

- [Offizielle GrapheneOS-Website](https://grapheneos.org)
- [Web-Installationsleitfaden](https://grapheneos.org/install/web)
- [GrapheneOS-Funktionen](https://grapheneos.org/features)
- [Community-Forum](https://discuss.grapheneos.org)
- [Banking-App-Kompatibilität](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
