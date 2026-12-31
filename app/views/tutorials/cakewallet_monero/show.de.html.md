Deine Kryptowährungen auf einer Börse zu lassen bedeutet, sie einem Dritten zu übergeben, der dein Konto einfrieren, insolvent gehen oder deine Daten weitergeben kann. Dieses Tutorial zeigt dir, wie du die Kontrolle mit **Cake Wallet** zurückgewinst, einer kostenlosen und Open-Source-[[Wallet|Non-Custodial-Wallet]]: Du erstellst deine eigene Monero-Wallet, sicherst deine [[Seed|Wiederherstellungsphrase]] und lernst dann, deine [[XMR]] zu empfangen, zu senden, zu kaufen und auszugeben.

> [!IMPORTANT]
> Dieses Tutorial folgt dem Video "Ohne Bank leben" des Kollektivs. Rechne mit etwa einer Viertelstunde, indem du die Schritte auf deinem Telefon folgst.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: '15-Minuten-Tutorial "Ohne Bank leben" - Cake Wallet und Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## Warum eine Non-Custodial-Wallet?

Eine Non-Custodial-Wallet ist eine Wallet, deren private Schlüssel allein von dir gehalten werden. Niemand sonst kann deine Gelder einfrieren oder dich auffordern, eine Zahlung zu rechtfertigen: Die App signiert einfach auf deinem Telefon die Transaktionen, die du zu senden entscheidest. Das ist der ganze Sinn des Spruchs "not your keys, not your coins".

Diese Freiheit hat ihren Preis: Die Sicherheit deiner Gelder liegt bei dir. Es gibt keinen Kundendienst, um ein Passwort zurückzusetzen, deshalb ist das Sichern deiner Wiederherstellungsphrase, unten beschrieben, der wichtigste Schritt dieses Tutorials.

Vier Apps werden im Video verwendet:

| App         | Zweck                                             |
| ----------- | --------------------------------------------------- |
| Cake Wallet | Monero- und Bitcoin-Wallet                           |
| Relai       | Bitcoin zu einer Non-Custodial-Wallet kaufen            |
| BTC Map     | Karte von Unternehmen, die Bitcoin akzeptieren                 |
| Bitrefill   | Geschenkkarten von Mainstream-Geschäften, mit Krypto bezahlt |

## Installiere Cake Wallet

Lade die App von der offiziellen Website [cakewallet.com](https://cakewallet.com) herunter, die zu den verschiedenen Installationsquellen verlinkt. Unter Android kannst du zwischen Google Play, F-Droid und der direkt heruntergeladenen APK-Datei wählen: Die letzten beiden ersparen dir die Abhängigkeit vom App Store von Google. Cake Wallet ist auch auf iPhone und Desktop verfügbar.

> [!WARNING]
> Installiere Cake Wallet nur von den Links auf seiner offiziellen Website. Gefälschte Wallet-Apps erscheinen regelmäßig in App Stores, um die Gelder ihrer Benutzer zu stehlen.

## Erstelle deine Monero-Wallet

Wenn du die App öffnest, akzeptiere die Nutzungsbedingungen, wähle **Eine neue Wallet erstellen** und lege dann einen PIN-Code fest. Dieser Code schützt nur den Zugang zur App auf deinem Telefon: Er kann die Wallet nicht wiederherstellen. Wähle einen, der sich vom Entsperrcode deines Telefons unterscheidet, damit jemand, der dich bei der Eingabe gesehen hat, auch deine Wallet nicht öffnen kann.

Cake Wallet unterstützt mehrere Kryptowährungen. Wähle **Monero (XMR)**, benenne deine Wallet und wähle dann das Format der Wiederherstellungsphrase. Das Video verwendet das **Legacy-25-Wörter**-Format, das unter Monero-Wallets am weitesten verbreitet ist.

## Sichere deine Wiederherstellungsphrase

Cake Wallet zeigt dann deine 25-Wörter-Wiederherstellungsphrase an. Diese Wörter sind deine Wallet: Sie lassen dich sie auf einem neuen Telefon nach einem Verlust, Diebstahl oder einer Panne wiederherstellen. Umgekehrt kann jeder, der sie kennt, deine Gelder leeren, ohne jemals dein Telefon zu berühren.

Kopiere sie von Hand auf Papier, in der richtigen Reihenfolge, und überprüfe jedes Wort. Für große Beträge hält eine gravierte Metallplatte Feuer und Wasser besser stand, und mehrere Kopien an verschiedenen Orten aufbewahrt schützen dich vor einer Katastrophe.

> [!CAUTION]
> Mache niemals ein Foto oder einen Screenshot deiner Wiederherstellungsphrase, speichere sie niemals in einer Cloud oder einer Notiz-App und gib sie niemals jemandem, nicht einmal jemandem, der vorgibt, Cake-Wallet-Support zu sein.

## Zeige Beträge in Euro an

Standardmäßig kann Cake Wallet den Wert deines Guthabens in Dollar anzeigen. Um zu Euro zu wechseln, öffne die Einstellungen, gehe zu **Anzeige** und wähle **EUR** als Währung.

## Empfange Monero

Um eine Zahlung zu empfangen, tippe auf **Empfangen**: Die App zeigt deine Monero-Adresse als Text und als QR-Code. Beide stellen dieselbe Adresse dar; gib eine der beiden an die Person, die dir zahlt, indem du die Adresse kopierst oder sie den QR-Code scannen lässt.

Die Zahlung erscheint shortly nachdem sie gesendet wurde in der App, muss aber noch vom Monero-Netzwerk bestätigt werden. Das entsprechende Guthaben bleibt etwa zwanzig Minuten lang nicht verfügbar, während die Transaktion in mehrere Blöcke aufgenommen wird.

## Sende Monero

Um zu zahlen, tippe auf **Senden**, gib dann die Adresse des Empfängers ein oder, besser, scanne seinen QR-Code: Eine Monero-Adresse ist fast hundert Zeichen lang, und ein Tippfehler ist leicht gemacht. Gib dann den Betrag ein, füge eine Notiz hinzu, wenn du möchtest, und bestätige.

Die Transaktionsgebühren von Monero sind niedrig, normalerweise ein paar Cent. Cake Wallet lässt dich die Priorität der Transaktion und damit ihre Gebühren erhöhen, wenn du es eilig hast.

> [!TIP]
> Überprüfe vor dem Senden einer Zahlung, ob die App mit dem Netzwerk synchronisiert ist. Eine Wallet, die nicht auf dem neuesten Stand ist, kann ein falsches Guthaben anzeigen oder die Transaktion nicht senden.

## Kaufe Monero mit Euro

Cake Wallet lässt dich Monero kaufen, ohne die App zu verlassen. Tippe auf **Kaufen**, wähle einen der angebotenen Anbieter und den gewünschten Betrag und tätige dann die angeforderte Banküberweisung. Deine Monero-Adresse wird automatisch ausgefüllt: Die XMR kommen direkt in deiner Wallet an.

Diese Anbieter berechnen normalerweise zwischen 1 und 3 % Gebühren und können je nach Betrag eine Identitätsüberprüfung ([[KYC]]) erfordern. Wenn du sie lieber vermeiden möchtest, stellt das Tutorial <%= article_link_to(Tutorial, "monero-nokyc") %> eine andere Methode vor.

## Gib deine Monero aus

Der einfachste Weg, deine XMR auszugeben, ist, einen Händler zu bezahlen, der sie direkt akzeptiert. Die [Bank-Exit-Karte](<%= maps_path %>) listet die Unternehmen auf, die Monero oder Bitcoin akzeptieren, in deiner Nähe sowie online.

Wenn noch kein Unternehmen in Reichweite ist, verkaufen Dienste wie Bitrefill Geschenkkarten und Aufladungen für viele Mainstream-Geschäfte, zahlbar in Kryptowährungen.

## Security-Best-Practices

Sobald deine Wallet eingerichtet ist, reichen ein paar Gewohnheiten, um sie sicher zu halten: Bewahre deine Wiederherstellungsphrase offline auf, überprüfe die Adresse des Empfängers vor jeder Zahlung und aktualisiere die App regelmäßig. Bewahre auf deinem Telefon nur das auf, was du dir leisten könntest zu verlieren, wie das Bargeld in einem Portemonnaie, und verwende niemals eine Wallet, deren Schlüssel du nicht hältst.

Du hast jetzt eine persönliche Monero-Wallet, mit der du XMR empfangen, senden, kaufen und ausgeben kannst, ohne von einem Vermittler abzuhängen. Finanzielle Souveränität beginnt dort: mit der Kontrolle über deine eigenen Schlüssel.
