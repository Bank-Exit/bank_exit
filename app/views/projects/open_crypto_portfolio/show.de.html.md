Wenn du beginnst, in Monero oder Bitcoin zu sparen, endest du soon damit, eine Tabelle oder eine App zu öffnen, um zu wissen, wie viel du besitzt, wofür du bezahlt hast und was es heute wert ist. CoinGecko und CoinMarketCap zum Beispiel binden die Liste deiner Bestände an ein Konto, das mit deiner E-Mail-Adresse verknüpft ist. [Open Crypto Portfolio](https://libremonero.com/portfolio), die Tracking-App von Bank-Exit, macht die gleiche Arbeit ohne Konto und ohne dass deine Daten dein Gerät verlassen. Dieser Artikel erklärt, was es kann, wie es deine Privatsphäre schützt und wie man es gut verwendet.

<p class="text-center"><%= link_to "Open Crypto Portfolio starten", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Eine Liste nur für deine Augen

Deine Ersparnisse zu verfolgen scheint harmlos. Doch es ist eines der sensibelsten Dokumente, die du aufbewahren kannst: Es sagt genau, was du besitzt. Verknüpft mit einem Namen, einer E-Mail-Adresse oder einer Telefonnummer wird diese Liste für einen Betrüger wertvoll, und ein Datenleck kann nicht rückgängig gemacht werden.

Open Crypto Portfolio löst das Problem an der Quelle: Die Liste wird niemals gesendet. Deine Transaktionen, Beträge und Notizen werden in deinem Browser oder auf deinem Telefon gespeichert, und alle Berechnungen finden dort statt. Die App verwendet das Internet nur, um öffentliche Informationen anzufordern, wie Marktpreise oder Nachrichten, ohne etwas über das zu verraten, was du besitzt.

<%= image_tag @record.figure, alt: "Ein Tablet zeigt den Wert der Ersparnisse in Monero, Bitcoin, Gold und Silber, neben einem mit einem Code gesperrten Telefon" %>

## Wie es sich von CoinGecko oder CoinMarketCap unterscheidet

CoinGecko und CoinMarketCap bieten auch kostenloses Tracking an. Der Unterschied liegt darin, was sie über dich lernen. Hier ist, was ihre offiziellen Seiten und Datenschutzrichtlinien sagen, Stand Dezember 2026:

<div class="comparison-table">

|                    | Open Crypto Portfolio  | CoinGecko                | CoinMarketCap          |
| ------------------ | ---------------------- | ------------------------ | ---------------------- |
| Konto            | ✅ Keines                | ❌ Angefordert             | ❌ Erforderlich            |
| Deine Bestände      | ✅ Auf deinem Gerät      | ❌ An dein Konto gebunden  | ❌ An dein Konto gebunden |
| IP-Adresse         | ✅ Nicht behalten            | ❌ Gesammelt             | ❌ Gesammelt           |
| Tracking           | ✅ Keines                | ❌ Zielgruppenmessung  | ❌ Werbe-Cookies |
| Mehrere Geräte    | ⚠️ Backup zu importieren    | ✅ Automatisch             | ✅ Automatisch           |
| Einer Wallet folgen | ⚠️ Manuell oder CSV-Datei  | ✅ Verfügbar             | ✅ Über öffentliche Adresse   |

</div>

Die letzten beiden Zeilen zeigen die andere Seite der Waage: Diese Dienste finden dein Tracking auf allen deinen Geräten und können einer Wallet folgen, ohne dass du alles eingeben musst. Im Gegenzug ist deine Liste an ein Konto gebunden, und CoinMarketCap stellt fest, dass es die öffentliche Adresse und die Transaktionen der Wallet verarbeitet, die du ihm anvertraust.

Wir haben die entgegengesetzte Wahl getroffen. Open Crypto Portfolio verlangt ein wenig mehr Aufwand, aber es gibt kein Konto zu hacken und keine Kundendatei, die leaken könnte.

## Ein Notizbuch, keine Wallet

Das Wort "[[Portfolio|Portfolio]]" kann irreführend sein. Open Crypto Portfolio ist keine [[Wallet|Wallet]]: Es hält keine Kryptowährung und kann weder welche empfangen noch senden. Es ist ein Notizbuch, in das du deine Käufe, Verkäufe und Swaps schreibst, während deine Gelder dort bleiben, wo sie sind. Wenn du noch keine Wallet hast, beginne mit dem Tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> Die App braucht niemals deine [[Seed|Seed-Phrase]] oder deine privaten Schlüssel. Wenn jemand in ihrem Namen danach fragt, ist es ein Betrug.

## Deine Ersparnisse täglich verfolgen

Der Preisbildschirm zeigt Monero, Bitcoin, Gold und Silber, mit Diagrammen von einer Woche bis zum vollständigen Verlauf. Du kannst andere Kryptowährungen hinzufügen. Ab der ersten Transaktion, die du aufzeichnest, berechnet die App deinen durchschnittlichen Kaufpreis und deinen Gewinn oder Verlust und verfolgt, wie sich deine Ersparnisse entwickeln.

Nichts zwingt dich, alles zusammenzumischen. Du kannst mehrere Portfolios behalten, zum Beispiel eines für langfristige Ersparnisse und ein anderes für tägliche Ausgaben, und Bestände von einem zum anderen verschieben. Jedes hat einen Platz für Notizen, praktisch, um sich zwei Jahre später zu erinnern, warum du eine bestimmte Wahl getroffen hast. Und wenn du bereits CoinMarketCap verwendet hast, kannst du deinen Verlauf im [[CSV]]-Format importieren.

Alerts können dich über eine große Preisbewegung informieren. Ihre Anzahl ist absichtlich jede Woche begrenzt: Die App favorisiert den langfristigen Horizont gegenüber den Bewegungen des Tages.

Die App schaut auch, wie Kryptowährungen im realen Leben verwendet werden. Ihr "News"-Tab verfolgt das Wachstum ihrer Adoption durch Läden, basierend auf Daten von [[OSM|OpenStreetMap]], das auch [unsere Karte](<%= maps_path %>) antreibt. Ein anderer Tab vergleicht die Möglichkeiten, eine Seed-Phrase zu speichern, von Papier bis zu Metallplatten.

## Woher die Preise kommen

Standardmäßig kontaktiert die App einen einzigen Dienst: die [[API]] unseres <%= article_link_to(Project, "libremonero") %>-Dienstes, der weder ein Konto noch einen Schlüssel benötigt und keine Aufzeichnungen über [[IP]]-Adressen behält.

Andere Quellen existieren, wie CoinGecko, für die Coins, die LibreMonero nicht anbietet, oder wenn es nicht mehr antwortet. Sie werden niemals ohne deine Zustimmung verwendet, weil diese Dienste deine IP-Adresse und die Coins sehen, die du anfragst.

Beim ersten Start fragt die App, wie du dich verbinden möchtest, und sendet nichts, bevor du antwortest. Der automatische Modus, den wir empfehlen, geht durch [[Tor]], wenn möglich, und verbindet sich ansonsten normal. Der direkte Modus versucht Tor nicht. Der "Nur Tor"-Modus ist der strengste: Wenn Tor nicht verfügbar ist, wird kein Preis angezeigt, anstatt deine Adresse zu enthüllen.

## Die App installieren

Auf einem Computer gibt es nichts zu installieren: Öffne die [Web-App](https://libremonero.com/portfolio/web/) in deinem üblichen Browser oder in Tor Browser. Einige Browser bieten auch an, sie zu installieren oder zum Startbildschirm hinzuzufügen. Sie startet dann wie gewöhnliche Software und öffnet sich auch ohne Verbindung.

Auf Android fügt eine dedizierte App Hintergrundbenachrichtigungen hinzu. Wir empfehlen, sie von der [offiziellen Seite](https://libremonero.com/portfolio) mit Obtainium zu installieren, das sich um Updates kümmert, aber du kannst auch die [[APK]]-Datei direkt herunterladen. Die App kommt ohne Google-Dienste aus, sodass sie auf den Telefonen funktioniert, die im Artikel <%= article_link_to(Blog, "grapheneos-private-phone") %> beschrieben sind.

Schließlich können die Selbstständigsten die Web-Version [[Self-hosting|selbst hosten]]: Sie passt in einen einfachen Ordner mit Dateien, ohne Datenbank.

## Gut starten

Bevor du deine erste Transaktion eingibst, lege einen Sperrcode fest und schalte die Verschlüsselung in den Einstellungen ein. Beides ist optional, aber ohne sie kann jeder, der dein Gerät verwendet, die App öffnen und deine Beträge lesen. Merke dir diesen Code gut: Niemand kann ihn für dich zurücksetzen, und ohne ihn sind deine verschlüsselten Daten verloren.

Gib dann deine Käufe ein, mit dem Datum, der Menge und dem für jeden gezahlten Preis. Wenn du viele hast, beginne mit den größten und fülle den Rest im Laufe der Zeit aus.

Beende mit einem verschlüsselten Backup, das aus den Einstellungen exportiert und irgendwo anders als auf demselben Gerät gespeichert wird.

> [!TIP]
> Mache nach jedem Transaktionsstapel ein neues Backup. Da nichts online gespeichert wird, nimmt ein verlorenes Telefon oder ein Browser, dessen Daten gelöscht werden, deinen ganzen Verlauf mit sich.

## Software, die du überprüfen kannst

Zu versprechen, die Privatsphäre zu respektieren, kostet nichts; es muss noch überprüfbar sein. Der [Quellcode](https://gitlab.com/bank_exit/open_crypto_portfolio) von Open Crypto Portfolio ist öffentlich, unter der Open-Source-AGPL-3.0-Lizenz, und jede Version wird mit ihrem [[Hash|Hash]] veröffentlicht. Vergleiche ihn einfach mit dem Hash der Datei, die du heruntergeladen hast, um zu wissen, ob sie geändert wurde. Der Hilfebereich der App zeigt diesen Hash auch an, aber es ist besser, ihn selbst zu berechnen: Eine geänderte Kopie könnte alles anzeigen.

Die App ist kostenlos, ohne Werbung oder In-App-Käufe, und lebt von Spenden in Monero. Der Preisdienst wird von den Händlern finanziert, die LibreMonero verwenden, um Zahlungen anzunehmen.

## Was du im Gegenzug akzeptieren musst

Diese Diskretion nimmt ein wenig mehr Arbeit in Anspruch. Die App verbindet sich weder mit deinen Wallets noch mit Börsen: Abgesehen vom CSV-Import liegt es an dir, jede Operation aufzuzeichnen. Sie synchronisiert deine Geräte auch nicht miteinander. Um dein Tracking auf deinem Telefon zu finden, musst du ein Backup vom Computer exportieren und dann importieren.

Das ist der Preis eines Werkzeugs, das nichts über dich weiß.

## Weiter gehen

Der einfachste Weg ist, es auszuprobieren: [Öffne die App](https://libremonero.com/portfolio/web/), füge eine Transaktion hinzu und sieh, ob das Werkzeug dir passt. Ideen, Fehlerberichte und Beiträge sind auf GitLab willkommen.

Und wenn du die gleiche Logik auf den Rest deines digitalen Lebens anwenden möchtest, überprüft der Artikel <%= article_link_to(Blog, "degafamisation") %> die Alternativen zu den Diensten der Web-Giganten.

## Nützliche Links

- [Offizielle Seite von Open Crypto Portfolio](https://libremonero.com/portfolio)
- [Web-App](https://libremonero.com/portfolio/web/)
- [Quellcode](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [Liste der von der App kontaktierten Server](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md) (auf Französisch)
- Tracking und Konten: [CoinGecko-Hilfe](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [CoinMarketCap-Leitfaden](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Datenschutzrichtlinien verglichen: [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
