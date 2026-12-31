Ein großer Teil unserer Online-Kommunikation geht jetzt durch eine Handvoll Plattformen: soziale Netzwerke, Messaging-Apps, Veröffentlichungsräume. Sie setzen die Regeln, behalten unsere Daten und können ein Konto über Nacht schließen. [[Nostr]] geht von einer anderen Idee aus: statt einer weiteren Plattform ein offenes Protokoll, das dir ermöglicht, zu veröffentlichen und auszutauschen, ohne von einem Server oder einem Unternehmen abzuhängen. Dieser Artikel erklärt, wie es funktioniert, was es bringt und was ihm noch fehlt.

{{toc}}

## Ein Protokoll, keine App

Nostr steht für _Notes and Other Stuff Transmitted by Relays_. Es ist kein soziales Netzwerk, sondern ein Satz geteilter Regeln, die verschiedene Apps einander verstehen lassen, wie [[HTTP]] es für das Web oder [[SMTP]] für E-Mail tut. Du kannst von einer Android-App schreiben und von jemandem gelesen werden, der einen Web-Client verwendet, ohne dass einer von beiden das Ganze kontrolliert.

Diese Trennung zwischen Protokoll und Apps ist das Herz des Projekts. Deine Identität und dein Netzwerk sind nicht mehr an ein Werkzeug gebunden: Du kannst die App wechseln, ohne deine Follower oder deine Beiträge zu verlieren.

## Warum ein neues Protokoll

In einem traditionellen sozialen Netzwerk geht alles durch den Server eines einzigen Unternehmens. Es speichert die Daten, entscheidet durch seine Algorithmen, was jeder sieht, und kann seine Regeln jederzeit ändern, ein Konto einschränken oder ändern, wie Inhalte zirkulieren.

```mermaid
flowchart LR
    You["👤 Du"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Soziales Netzwerk"]
    direction TB

    P(("Zentraler Server"))

    DATA["💾 Daten"]
    ALGO["🤖 Algorithmen"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

Nostr ersetzt diesen einzigen Server durch viele unabhängige **[[Relay|Relays]]**. Jeder wählt seine App und die Relays, mit denen er sich verbindet; solange zwei Personen mindestens ein Relay teilen, können sie einander lesen.

```mermaid
flowchart TB
    You["👤 Du"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 Android-App <br> (Amethyst)"]
    AppAlice["🍎 iOS-App <br> (Damus)"]
    AppBob["🕸️ Web-App <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Nostr-Netzwerk"]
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

## Eine auf Kryptografie basierende Identität

Nostr fragt weder nach einer E-Mail-Adresse noch nach einem Passwort. Deine Identität ist ein Schlüsselpaar. Der [[nsec|private Schlüssel]] ist dein Geheimnis: Er bleibt auf deinem Gerät und wird verwendet, um alles zu signieren, was du veröffentlichst. Der [[npub|öffentliche Schlüssel]] ist deine Kennung: Du teilst ihn frei, damit andere dein Profil finden und überprüfen können, dass deine Nachrichten wirklich von dir stammen.

Wenn du veröffentlichst, signiert deine App die Nachricht mit deinem privaten Schlüssel und sendet sie dann an deine Relays. Sie kennen diesen Schlüssel niemals: Sie speichern und leiten nur Nachrichten weiter, die bereits signiert sind. Die App deines Lesers überprüft die Signatur mit deinem öffentlichen Schlüssel, was garantiert, dass niemand dich imitieren oder deinen Text unterwegs ändern konnte.

```mermaid
sequenceDiagram
    participant You as 👤 Du
    participant YourApp as 📱 Deine App
    participant Relay as 🌐 Relay
    participant AliceApp as 📱 Alices App
    participant Alice as 👩 Alice

    You->>YourApp: Eine Nachricht schreiben
    Note over YourApp: 🔐 Privater Schlüssel<br/>Nur auf deinem Gerät gespeichert
    YourApp->>YourApp: Die Nachricht signieren
    YourApp->>Relay: Die signierte Nachricht veröffentlichen
    Relay-->>AliceApp: Die Nachricht weiterleiten
    AliceApp-->>Alice: Die Nachricht anzeigen
```

## Events und Relays

Alles, was auf Nostr passiert, nimmt die Form eines **Events** an: ein Beitrag, eine Reaktion, ein Folgen, eine Profilaktualisierung. Jedes Event bringt einen Autor, einen Inhalt, ein Datum und eine Signatur zusammen, sodass es überprüfbar bleibt, wo immer es kopiert wird.

Relays sind die Server, die diese Events empfangen, behalten und weiterverteilen. Jeder kann einen betreiben, öffentlich, privat oder einer Community vorbehalten, und jeder Benutzer verlässt sich normalerweise auf mehrere gleichzeitig: Wenn einer schließt oder sie zensiert, bleiben ihre Nachrichten anderswo verfügbar.

## Was Nostr bringt

Der erste Vorteil ist Portabilität. Da deine Identität ein Schlüssel und kein Konto ist, folgt sie dir von einer App zur anderen, zusammen mit deinen Follows und deinem Verlauf.

Das Protokoll ist auch vollständig offen: Jeder kann eine App, ein Relay oder einen ergänzenden Dienst bauen, ohne um Erlaubnis zu fragen. Diese Freiheit hat bereits viel mehr hervorgebracht als soziale Netzwerke: Langform-Veröffentlichungswerkzeuge, Messaging-Apps, Marktplätze und sogar in Beiträge integrierte Bitcoin-Zahlungen. Schließlich macht das Fehlen eines zentralen Servers das Netzwerk als Ganzes schwer zu schließen oder zu zensieren.

## Aktuelle Grenzen

Diese Autonomie hat ihren Preis. Alles beruht auf dem privaten Schlüssel: Wenn du ihn verlierst, verlierst du deine Identität, und wenn jemand ihn stiehlt, kann er in deinem Namen posten, ohne Kundendienst, der ihn dir zurückgibt.

> [!WARNING]
> Teile niemals deinen privaten Schlüssel, der mit `nsec` beginnt, und sichere ihn offline. Kein Relay und keine App wird ihn für dich wiederherstellen können.

Die Erfahrung bleibt auch technischer als ein traditionelles soziales Netzwerk: Schlüssel zu verstehen und Relays zu wählen erfordert ein wenig Lernen. Was die Moderation betrifft, gibt es keine zentrale Autorität, die sich darum kümmert; Apps und Relays bieten ihre eigenen Filter, und jeder Benutzer wählt die, die ihm passen.

## Nostr unter offenen Technologien

Nostr gehört zu einer langen Tradition von Werkzeugen, die auf geteilten Standards statt auf einem Unternehmen aufgebaut sind:

| Technologie                  | Ansatz                                                |
| --------------------------- | ------------------------------------------------------ |
| E-Mail                       | Mehrere Anbieter, kompatibel mit einem gemeinsamen Protokoll     |
| Web                         | Unabhängige Websites, verknüpft durch offene Standards           |
| Nostr                       | Identitäten und Nachrichten, ausgetauscht über ein offenes Protokoll  |
| Traditionelle soziale Netzwerke | Eine Plattform kontrolliert normalerweise die Konten      |

Seine Zukunft wird von seiner Fähigkeit abhängen, für die breite Öffentlichkeit zugänglich zu werden, ohne auf das zu verzichten, was es stark macht: Offenheit, Portabilität und die dem Benutzer gelassene Kontrolle.

## Weiter gehen

Um dies in die Praxis umzusetzen, führt dich das Tutorial <%= article_link_to(Tutorial, "nostr-social-network") %> Schritt für Schritt: Erstelle deine Identität, sichere deinen privaten Schlüssel, wähle deine ersten Relays und veröffentliche eine erste Nachricht. Du kannst dann andere Apps ausprobieren und ein sich schnell bewegendes Ökosystem entdecken.

## Nützliche Links

- [Offizielle Nostr-Website](https://nostr.com/)
- [Nostr-Ressourcen](https://nostr.net/)
- [Protokollspezifikationen (NIPs)](https://github.com/nostr-protocol/nips)
- [Finde deine Twitter-Kontakte auf Nostr](https://nostr.directory/)
- Apps: [Primal](https://primal.net/) (Web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
