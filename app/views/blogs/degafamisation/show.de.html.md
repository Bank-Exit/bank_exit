Unsere E-Mails, Fotos, Dokumente, Reisen und Gespräche gehen mostly durch eine Handvoll amerikanischer Unternehmen, die [[GAFAM]]. Ihre Dienste sind bequem und oft kostenlos, aber dieser Komfort hat einen Preis: Unsere Daten speisen ihr Geschäftsmodell, unsere Gewohnheiten hängen von ihren Bedingungen ab, und ein Konto kann über Nacht geschlossen werden, ohne Rechtsmittel. Das Kollektiv ermutigt die Menschen, die Banken zu verlassen, um die Kontrolle über ihr Geld zurückzugewinnen; die gleiche Logik gilt für das digitale Leben. De-GAFAMisierung bedeutet, diese Dienste einen nach dem anderen durch Alternativen zu ersetzen, die deine Privatsphäre respektieren und dich an die Kontrolle deiner Werkzeuge lassen.

{{toc}}

## Warum die Kontrolle zurückgewinnen

Das erste Problem ist die **Privatsphäre**. Ein kostenloser Dienst verdient sein Geld normalerweise, indem er die Daten seiner Benutzer ausbeutet: E-Mail-Inhalt analysiert, Browserverlauf, Standort, Adressbuch. Diese Informationen werden verwendet, um Werbung zu targetieren, aber sie können auch an die Behörden übergeben werden. In den Vereinigten Staaten erlaubt der Cloud Act der Regierung, von einem amerikanischen Unternehmen die Daten zu verlangen, die es hostet, sogar auf Servern in Europa.

Das zweite ist die **Abhängigkeit**. Wenn alle deine Dateien, deine Kontakte und dein Zugriff auf andere Dienste von einem einzigen Konto abhängen, reicht seine Suspendierung, um dich von einem großen Teil deines Lebens abzuschneiden. Nutzungsbedingungen können sich ändern, ein Dienst kann kostenpflichtig werden oder verschwinden, und du hast kein Mitspracherecht.

Das dritte ist kollektiv: **Souveränität**. Ein Land, ein Unternehmen oder ein Verein, dessen Werkzeuge von einigen wenigen ausländischen Firmen abhängen, kontrolliert weder die Verfügbarkeit dieser Werkzeuge noch das Schicksal seiner Daten. [[FOSS|Freie Software]] und unabhängige Hosting-Anbieter zu wählen hilft, eine vielfältigere und widerstandsfähigere digitale Welt aufzubauen.

## Freie Software, Open Source, kostenlos: Was sie unterscheidet

Diese Wörter tauchen constantly auf, wenn man nach einer Alternative sucht, und sie werden oft verwechselt. Auf Englisch ist "free" allein mehrdeutig: Es kann Freiheit oder Preis bedeuten.

**Freie Software** garantiert ihren Benutzern vier Freiheiten: Sie für jeden Zweck zu verwenden, ihren Code zu studieren, ihn zu ändern und weiterzuverbreiten, auch um Geld damit zu verdienen. Diese Freiheiten verhindern, dass ein Herausgeber dich einsperrt: Wenn das Projekt den Kurs ändert, können andere seinen Code übernehmen und weiterführen. Firefox, LibreOffice oder Signal sind freie Software.

**Open Source** bezieht sich in der Praxis auf die gleiche Software, unter den gleichen Lizenzen. Der Begriff hebt eine offene Entwicklungsmethode hervor, wo "freie Software" die Freiheit der Benutzer betont. Doch er wird oft missbraucht: Code, der lediglich veröffentlicht wird, ist nicht Open Source, wenn seine Lizenz die Wiederverwendung verbietet.

**Kostenlos** spricht nur über den Preis. Chrome, Gmail oder WhatsApp kosten nichts, sind aber geschlossen: Es gibt keine Möglichkeit zu überprüfen, was sie mit deinen Daten tun, was genau damit bezahlst du sie. Umgekehrt kann freie Software kostenpflichtig sein oder einen kostenpflichtigen Plan anbieten, wie Bitwarden oder Proton.

**Nicht-kommerziell** beschreibt eine Lizenz, die den Code lesbar und änderbar macht, aber die kommerzielle Nutzung ohne Zustimmung des Herausgebers verbietet. Die Software ist dann weder freie Software noch Open Source, da eine der Freiheiten fehlt: Das ist der Fall von [Anytype](https://anytype.io), einer verschlüsselten App für persönliche Notizen und Datenbanken.

| Typ | <div class="text-center">Für jeden Zweck verwenden</div> | <div class="text-center">Code studieren</div> | <div class="text-center">Ändern</div> | <div class="text-center">Weiterverbreiten</div> | Preis | Beispiele |
| --- | --- | --- | --- | --- | --- | --- |
| Freie Software | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | Kostenlos oder kostenpflichtig | Firefox, LibreOffice, Signal |
| Open Source | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | Kostenlos oder kostenpflichtig | Brave, Bitwarden, Proton Mail |
| Nicht-kommerziell | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Nein,</span> keine kommerzielle Nutzung</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja,</span> ohne Gewinn</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Ja,</span> ohne Gewinn</div> | Kostenlos oder kostenpflichtig | Anytype |
| Proprietär kostenlos | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Nein,</span> zu den Bedingungen des Herausgebers</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Nein</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Nein</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Nein</span></div> | Kostenlos | Chrome, WhatsApp, Gmail |

## Die Alternativen, von der einfachsten bis zur fortgeschrittensten

Es ist nicht nötig, alles an einem Wochenende zu ändern: Ein zu abrupter Übergang ist schnell entmutigend. Die Alternativen unten sind von der einfachsten bis zur fortgeschrittensten geordnet, und für jede Verwendung kommt die zugänglichste zuerst. Die ersten Schritte dauern ein paar Minuten, ohne etwas zu verlieren; die letzten nehmen etwas Zeit und technische Fähigkeit in Anspruch.

| Schwierigkeit                                                 | GAFAM-Dienst                  | Alternativen                                 |
| ---------------------------------------------------------- | ------------------------------ | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Einfach</span>   | Google Search                  | DuckDuckGo, Startpage, SearXNG               |
| <span class="badge badge-soft badge-success">Einfach</span>   | Chrome, Edge, Safari           | Brave, Firefox, LibreWolf, Tor Browser       |
| <span class="badge badge-soft badge-success">Einfach</span>   | Google Translate               | Firefox-Übersetzung, LibreTranslate          |
| <span class="badge badge-soft badge-success">Einfach</span>   | WhatsApp, Messenger            | Signal, Session, Matrix                      |
| <span class="badge badge-soft badge-success">Einfach</span>   | Facebook, X, Instagram         | Mastodon, Nostr                              |
| <span class="badge badge-soft badge-success">Einfach</span>   | Google Maps, YouTube           | CoMaps, OsmAnd, NewPipe, FreeTube            |
| <span class="badge badge-soft badge-warning">Mittel</span> | Gmail, Outlook                 | Proton Mail, Tuta                            |
| <span class="badge badge-soft badge-warning">Mittel</span> | Eine E-Mail-Adresse überall   | Proton- oder Tuta-Aliase, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Mittel</span> | Der Manager von Google oder Apple    | Bitwarden, KeePassXC                         |
| <span class="badge badge-soft badge-warning">Mittel</span> | Google Drive, OneDrive, iCloud | Proton Drive, Nextcloud                      |
| <span class="badge badge-soft badge-warning">Mittel</span> | Google Docs, Microsoft 365     | CryptPad, OnlyOffice, LibreOffice            |
| <span class="badge badge-soft badge-warning">Mittel</span> | ChatGPT, Gemini, Copilot       | LM Studio, Ollama, mit Mistral oder Qwen      |
| <span class="badge badge-soft badge-error">Fortgeschritten</span> | Googles Android, iOS          | /e/OS, GrapheneOS, LineageOS                 |
| <span class="badge badge-soft badge-error">Fortgeschritten</span> | Windows, macOS                 | Linux Mint, Ubuntu, Fedora, Omarchy          |
| <span class="badge badge-soft badge-error">Fortgeschritten</span> | GAFAM-Cloud                    | Nextcloud, Immich, Vaultwarden               |

### Die Suchmaschine

<span class="badge badge-soft badge-success">Einfach</span>

Das ist die einfachste Änderung: eine Einstellung in deinem Browser. Google zeichnet jede deiner Suchanfragen auf und verwendet sie, um dich zu profilieren. [DuckDuckGo](https://duckduckgo.com) behält deinen Verlauf nicht und funktioniert genau wie Google. [Startpage](https://www.startpage.com) zeigt Google-Ergebnisse, ohne deine Identität weiterzugeben, und Brave Search beruht auf seinem eigenen Index. Die Neugierigeren können SearXNG ausprobieren, eine freie Metasuchmaschine, die du sogar selbst hosten kannst.

### Der Webbrowser

<span class="badge badge-soft badge-success">Einfach</span>

Der Browser sieht alles, was du online tust: die besuchten Websites, die ausgefüllten Formulare, die eingegebenen Passwörter. Doch Chrome wird vom weltweit größten Werbeunternehmen gebaut und Edge von Microsoft; beide sind an das Konto ihres Herausgebers gebunden.

Das Einfachste ist [Brave](https://brave.com): Aufgebaut auf der freien Basis von Chrome, behält es sein Aussehen und importiert deine Lesezeichen, blockiert aber Werbung und Tracker out of the box. Du kannst seine Kryptowährungs- und KI-Funktionen deaktivieren, wenn du sie nicht verwendest. [Firefox](https://www.mozilla.org/firefox/) ist der Hauptfreie Browser, der nicht auf Googles Engine beruht; er braucht ein wenig Einrichtung, wie das Einschalten des erweiterten Tracking-Schutzes und das Hinzufügen der uBlock-Origin-Erweiterung. [LibreWolf](https://librewolf.net) ist eine Version davon, bereits für die Privatsphäre eingerichtet. Schließlich leitet der [[Tor]]-Browser deine Verbindung durch mehrere Relays, um deine IP-Adresse zu verbergen; langsamer, ist er am besten für Verwendungen aufgehoben, die Anonymität erfordern.

Firefox und LibreWolf übersetzen Seiten auch direkt auf deinem Computer, ohne sie an einen Server zu senden. Für einen Text ersetzt [LibreTranslate](https://libretranslate.com) Google Translate: Dieser Freie-Software-Übersetzer kann online verwendet oder selbst gehostet werden.

### Gespräche und soziale Netzwerke

<span class="badge badge-soft badge-success">Einfach</span>

WhatsApp verschlüsselt den Inhalt der Nachrichten, aber Meta sammelt die Metadaten: Wer mit wem, wann und wie oft spricht. Signal ist die einfachste Alternative zu übernehmen: Es funktioniert wie WhatsApp, mit deiner Telefonnummer. [Session](<%= tutorial_path("session-messaging") %>) geht weiter, indem es nicht einmal nach einer Nummer fragt, und Matrix passt zu großen Gruppen oder einem Kollektiv, das seinen eigenen Server möchte. Alle drei sind [[E2EE|Ende-zu-Ende-verschlüsselt]].

Eine Messaging-App ist nur nützlich, wenn deine Freunde und Familie sie verwenden: Schlage ihnen vor, die gleiche App zu installieren, und hilf ihnen, den Schritt zu machen.

Um zu veröffentlichen und Nachrichten zu folgen, sieht Mastodon aus wie X und funktioniert mit einem einfachen Konto. [[Nostr]] erfordert, einen privaten Schlüssel zu verwalten, aber keine Plattform kann dein Konto dort löschen. Der Artikel über den [#KipInTouche-Workshop](<%= blog_path("workshop-kipintouche") %>) vergleicht diese Werkzeuge im Detail.

### Karten und Video

<span class="badge badge-soft badge-success">Einfach</span>

Es braucht nur, eine App zu installieren. Die freien Karten von [[OSM|OpenStreetMap]] sind oft detaillierter als die von Google, besonders für Wege und lokale Geschäfte. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), sehr einfach, und OsmAnd, vollständiger, verwenden sie offline, ohne dich im Namen eines Dritten zu orten.

Um YouTube ohne Konto oder Tracking zu schauen, agieren NewPipe auf Android und FreeTube auf dem Computer als Clients. PeerTube, eine föderierte Video-Plattform, die jeder hosten kann, lässt dich auch deine eigenen Videos veröffentlichen.

### E-Mail

<span class="badge badge-soft badge-warning">Mittel</span>

Deine E-Mail-Adresse zu ändern, erfordert ein wenig mehr Organisation, da sie es ist, die dir ermöglicht, die Passwörter fast aller deiner Konten wiederherzustellen. [Proton Mail](https://proton.me/mail), mit Sitz in der Schweiz, und [Tuta](https://tuta.com), mit Sitz in Deutschland, verschlüsseln deine Nachrichten und lesen ihren Inhalt nicht. Beide bieten auch einen verschlüsselten Kalender und Kontakte, die Google Calendar ersetzen.

Um ohne Verlust zu wechseln, behalte deine alte Adresse eine Weile und leite sie an die neue weiter, während du deine Konten aktualisierst und deine Kontakte informierst.

Nutze die Gelegenheit, aufhören, dieselbe Adresse allen zu geben. Überall verwendet, ermöglicht sie, deine Konten von einem Dienst zum anderen abzugleichen, und das geringste Datenleck übergibt sie an Spammer. Ein Alias ist eine Ersatzadresse, die Nachrichten an dein echtes Postfach weiterleitet: Du erstellst eines pro Website und deaktivierst es, wenn es Spam zu empfangen beginnt, ohne den Rest zu berühren. Das Einfachste ist, die in Proton oder Tuta integrierten Aliase zu verwenden; dedizierte Dienste wie [SimpleLogin](https://simplelogin.io), Teil von Proton, oder [addy.io](https://addy.io), das Open Source ist, generieren sie mit einem Klick aus dem Browser.

### Passwörter

<span class="badge badge-soft badge-warning">Mittel</span>

Deine Passwörter dem Browser von Google oder dem Schlüsselbund von Apple anzuvertrauen, vertieft deine Abhängigkeit von ihrem Konto. [Bitwarden](https://bitwarden.com), freie Software, synchronisiert deine Passwörter über alle deine Geräte und importiert die von Chrome mit ein paar Klicks. [KeePassXC](https://keepassxc.org) speichert alles in einer verschlüsselten Datei, die du selbst behältst; du bist es, der synchronisiert und Backups macht.

### Speicher und Dokumente

<span class="badge badge-soft badge-warning">Mittel</span>

Deine Dateien zu verschieben nimmt Zeit in Anspruch, besonders wenn es viele sind. Proton Drive ist die einfachste Option, Ende-zu-Ende-verschlüsselt, im gleichen Konto wie Proton Mail. [Nextcloud](https://nextcloud.com) ersetzt Google Drive, aber auch den Kalender, Kontakte und die Fotogalerie: Öffne ein Konto bei einem vertrauenswürdigen Hoster oder installiere es auf deinem eigenen Server, wenn du mit der technischen Seite vertraut bist.

Für Dokumente lässt [CryptPad](https://cryptpad.org) mehrere Personen verschlüsselte Texte und Tabellen online schreiben, ohne etwas zu installieren, ganz wie Google Docs. Auf dem Computer ersetzen [OnlyOffice](https://www.onlyoffice.com), nahe an Microsoft Office, und [LibreOffice](https://www.libreoffice.org) es ohne Abonnement.

### Künstliche Intelligenz

<span class="badge badge-soft badge-warning">Mittel</span>

Jede Frage an ChatGPT, Gemini oder Copilot geht an die Server ihres Herausgebers, zusammen mit dem, was sie über deine Gesundheit, deine Arbeit oder deine Pläne verrät. Der einzige Weg, diese Austausche für dich zu behalten, ist, das Modell auf deiner eigenen Maschine auszuführen: Nichts verlässt dein Zuhause, und der Assistent funktioniert sogar offline.

Das Einfachste ist, [LM Studio](https://lmstudio.ai) zu installieren, das ein Modell herunterlädt und es wie ChatGPT verwendet, ohne Konto und ohne Befehlszeile. Sogenannte offene Modelle veröffentlichen ihre Gewichte, oft unter einer freien Lizenz, aber selten die Daten, die zu ihrem Training verwendet wurden: die von Mistral, einem französischen Unternehmen, oder Qwen, von Alibaba, fähiger, aber diskret bei für Peking sensiblen Themen. Rechne mit einem aktuellen Computer mit mindestens 16 GB Speicher; eine gute Grafikkarte macht die Antworten viel schneller, und kleine Modelle bleiben weniger relevant als die großen Online-Dienste.

Um von allen deinen Geräten darauf zuzugreifen, führt [Ollama](https://ollama.com) das Modell auf einem Server aus, zu Hause oder auf einem [[VPS]], und [Open WebUI](https://openwebui.com) gibt ihm eine Web-Oberfläche im Stil von ChatGPT. Ohne Grafikkarte kann ein VPS jedoch nur kleine Modelle handhaben, und diejenigen, die eine haben, sind teuer zu mieten.

### Das Telefon

<span class="badge badge-soft badge-error">Fortgeschritten</span>

Das Smartphone ist das Gerät, das am meisten über uns weiß. Ein Standard-Android-Telefon sendet constantly Daten an Google, und ein iPhone macht dich vollständig abhängig von Apples Entscheidungen, da allein es entscheidet, welche Apps erlaubt sind. Das System eines Telefons zu ändern ist ein technischerer Schritt: Es löscht seinen Inhalt, und es wird am besten auf einem Gerät mit Backup oder sogar einem Ersatzgerät gemacht.

Das Einfachste ist, ein Telefon zu kaufen, das mit [/e/OS](https://e.foundation) verkauft wird, einem Android französischer Herkunft, befreit von Google-Diensten. [GrapheneOS](https://grapheneos.org), sicherer, installiert von einem einfachen Webbrowser, aber mainly auf Pixel-Telefonen, was somewhat ironisch ist: Einmal installiert, hat Google keinen Zugriff mehr darauf. Der Artikel <%= article_link_to(Blog, "grapheneos-private-phone") %> detalliert seine Schutzmaßnahmen, die Wahl des Telefons und seine Installation. [LineageOS](https://lineageos.org) läuft auf vielen Modellen, aber seine Installation nimmt mehr Schritte in Anspruch.

Apps werden dann von Aurora Store installiert, das Zugriff auf den Play-Store-Katalog ohne Google-Konto gibt, oder von [F-Droid](https://f-droid.org), das nur freie Software anbietet.

### Der Computer

<span class="badge badge-soft badge-error">Fortgeschritten</span>

Windows und macOS können Linux weichen. [Linux Mint](https://linuxmint.com), dessen Oberfläche an Windows erinnert, ist die einladendste Distribution für Anfänger; Ubuntu und Fedora sind andere gängige Wahlmöglichkeiten. Du kannst Linux Mint zuerst von einem USB-Stick ausprobieren, ohne etwas zu installieren. Für diejenigen, die mit der Tastatur vertraut sind, bietet [Omarchy](https://omarchy.org) einen modernen, vollständig konfigurierten Desktop, angetrieben von Shortcuts statt der Maus. Linux gibt auch Computern ein zweites Leben, die Windows für zu alt hält.

### Der Heimserver

<span class="badge badge-soft badge-error">Fortgeschritten</span>

Als letzter Schritt kannst du deine eigenen Dienste hosten: Deine Dateien, deine Fotos oder dein KI-Assistent bleiben dann physisch zu Hause. Auf einem kleinen dedizierten Computer, wie einem Mini-PC, kannst du Apps wie Nextcloud für Dateien, Immich für Fotos, Vaultwarden für Passwörter, Ollama und Open WebUI für KI oder einen Bitcoin-[[Node|Knoten]] installieren.

Ein Heimserver bleibt die ganze Zeit an und hängt von deiner Verbindung ab: Plane ein Backup deiner Daten auf einem anderen Medium.

## Gute digitale Hygiene annehmen

Werkzeuge zu ändern reicht nicht, wenn du weiterhin deine Daten überall verstreust. Ein paar Gewohnheiten, gültig whatever Software du verwendest, reduzieren greatly die Spuren, die du hinterlässt: ein E-Mail-Alias pro Website erstellen, die Konten schließen, die du nicht mehr verwendest, Dienste vermeiden, die ein Ausweisdokument erfordern, Pakete an einen Abholpunkt liefern lassen oder den Apps den Zugriff auf das Mikrofon, die Kamera und deinen Standort entziehen.

Der Artikel <%= article_link_to(Blog, "digital-hygiene") %> detalliert diese Gewohnheiten und zeigt, wo man anfangen sollte.

## Die Grenzen, die man kennen sollte

De-GAFAMisierung erfordert Anstrengung. Einige Alternativen sind weniger poliert als die Dienste der GAFAM, und Self-Hosting bedeutet, deinen Server zu warten, Backups zu machen und Updates anzuwenden. Über einen gemeinnützigen Hoster oder einen kostenpflichtigen, aber respektvollen Dienst zu gehen ist oft ein guter Kompromiss. Die Kosten sind tatsächlich ein gutes Zeichen: Ein Dienst, für den du bezahlst, hat weniger Gründe, dich zu verkaufen.

Das Ziel ist nicht Reinheit, sondern Autonomie: Jeder ersetzte Dienst reduziert deine Exposition und deine Abhängigkeit. Ein Google-Konto für eine bestimmte Verwendung zu behalten, während du den Rest zurückgewonnen hast, ist viel besser, als nichts zu ändern.

## Weiter gehen

Die GAFAM zu verlassen und die Banken zu verlassen sind Teil derselben Bewegung: die Kontrolle über die Werkzeuge zurückzugewinnen, von denen wir jeden Tag abhängen. Um weiterzumachen, erfahre, wie du [privat mit Session kommunizierst](<%= tutorial_path("session-messaging") %>), [auf Nostr einsteigst](<%= tutorial_path("nostr-social-network") %>) oder [eine Monero-Wallet verwendest](<%= tutorial_path("cakewallet-monero") %>).

## Nützliche Links

- [Dégooglisons Internet, von Framasoft](https://degooglisons-internet.org) (auf Französisch)
- [Privacy Guides, ein Vergleich von privatsphäre-respektierenden Werkzeugen](https://www.privacyguides.org/en/)
- [AlternativeTo, um eine Alternative zu einer Software zu finden](https://alternativeto.net)
