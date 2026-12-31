Eine Zahlung in Monero zu empfangen ist einfach. Zu wissen, welcher der zwanzig Kunden von heute gerade bezahlt hat, ist viel weniger, weil Monero nicht zeigt, wer das Geld sendet. [LibreMonero](https://libremonero.com), der Zahlungserkennungsdienst von Bank-Exit, kümmert sich darum für Online-Shops: Er erkennt jede Zahlung, ordnet sie der richtigen Bestellung zu und sagt es deiner Website, ohne jemals die Gelder zu berühren. Dieser Artikel erklärt, wie es funktioniert, was du uns anvertraust und wie viel es kostet.

<p class="text-center"><%= link_to "LibreMonero entdecken", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Eine Adresse pro Bestellung

Eine Monero-Wallet kann so viele Empfangsadressen erstellen, wie du möchtest. Sie werden Subadressen genannt: Sie sind alle unterschiedlich, aber das Geld landet am gleichen Ort.

LibreMonero weist jeder Bestellung eine zu. Wenn Alice und Bruno zur gleichen Zeit den gleichen Artikel kaufen, sieht jeder eine andere Adresse an der Kasse. Wenn eine Zahlung Alices Adresse erreicht, gibt es keinen Zweifel: Ihre Bestellung ist diejenige, die bezahlt wurde.

<%= image_tag @record.figure, alt: "Ein Tablet listet drei Bestellungen, jede mit ihrer eigenen Adresse und ihrem Zahlungsstatus" %>

## Es sieht die Zahlungen, kann sie aber nicht ausgeben

Eine Monero-[[Wallet|Wallet]] hat zwei Schlüssel. Der View-Key zeigt die eingehenden Beträge. Der Spend-Key sendet sie aus. LibreMonero fragt nur nach dem ersten und speichert ihn verschlüsselt.

Deine Kunden zahlen daher direkt in deine Wallet. LibreMonero hält das Geld niemals und kann es weder blockieren noch bewegen.

> [!WARNING]
> LibreMonero braucht deinen Spend-Key oder deine [[Seed|Wiederherstellungsphrase]] nicht. Gib sie niemandem, nicht einmal jemandem, der vorgibt, unser technischer Support zu sein.

## Der Weg einer Zahlung

Dein Kunde bestätigt seinen Warenkorb und erhält die Adresse und den zu sendenden Betrag. Er hat eine Stunde zum Bezahlen. Sobald die Transaktion innerhalb von Sekunden erkannt wird, wird die Bestellung als "erkannt" markiert.

Das Netzwerk bestätigt dann die Zahlung. LibreMonero behandelt sie nach zehn Bestätigungen oder etwa zwanzig Minuten als endgültig. Für einen Kaffee kann die Erkennung ausreichen. Für einen Computer warte auf die Bestätigung, bevor du versendest.

Wenn der Kunde nicht genug gesendet hat, wird die Bestellung als unterbezahlt markiert und vierundzwanzig Stunden lang überwacht, was ihm Zeit gibt, die Differenz zu senden.

## Es auf deiner Website installieren

Rechne mit etwa zehn Minuten für die Einrichtung, ohne Server zu verwalten. Du erstellst ein Konto, für das ein Spitzname ausreicht, gibst dann die Adresse und den View-Key deiner Wallet ein. Ein Dashboard zeigt dann die empfangenen Zahlungen.

Die einfachste Option ist, einen Zahlungsbutton zu deiner Seite hinzuzufügen. Entwickler haben auch eine [[API]] und Webhooks, die automatisch an deine Website gesendete Nachrichten sind, wenn eine Zahlung ihren Status ändert. Alles ist in der [Dokumentation](https://libremonero.com/docs) beschrieben, und eine [Demo](https://libremonero.com/demo) lässt dich das Ergebnis sehen, bevor du dich anmeldest.

BTCPay Server, die andere bekannte kostenlose Lösung, erfordert, dass du deinen eigenen Server installierst und wartest. Es macht dich unabhängiger, aber nimmt mehr Arbeit in Anspruch.

## Preise

LibreMonero nimmt keine Provision auf deine Verkäufe. Du zahlst je nach der Anzahl der zu erkennenden Zahlungen. Das sind unsere Pläne im Dezember 2026:

|                   | Kostenlos            | Pro                         |
| ----------------- | --------------- | --------------------------- |
| Preis             | $0              | $10 pro Monat oder $80 pro Jahr |
| Erkannte Zahlungen | 100 pro Monat   | 100.000 pro Monat           |
| Erkennungszeit    | 5 bis 10 Sekunden | 3 Sekunden                   |

Der kostenlose Plan erlaubt additionally 50 %, wenn du darüber hinausgehst. Darüber hinaus können deine Kunden immer noch zahlen und das Geld kommt in deiner Wallet an, aber die automatische Erkennung stoppt bis zum Ersten des folgenden Monats. Ein individueller Plan ist für größere Volumen verfügbar.

## Was wir über dich wissen

Wir fragen nicht nach [[KYC|Identitätsüberprüfung]] und behalten keine [[IP]]-Adressen. Der Dienst kann auch über [[Tor]] erreicht werden.

Du solltest dir dennoch bewusst sein, was der View-Key erlaubt. Wer ihn hält, kennt die Beträge, die du empfängst, und wann. Um zu begrenzen, was du uns übergibst, erstelle eine Wallet, die für deinen Laden reserviert ist, getrennt von deinen Ersparnissen.

## Wer es verwendet

Unser Marktplatz, <%= link_to "Freedom Grocers", project_path("grocery") %>, nimmt seine Zahlungen mit LibreMonero. Monero Feeder verwendet es auch. Unsere App <%= article_link_to(Project, "open-crypto-portfolio") %> verlässt sich auf seinen kostenlosen Preisdienst, um zu zeigen, was deine Ersparnisse wert sind.

## Was noch nicht bereit ist

Wir arbeiten an einem Terminal für physische Läden und an Erweiterungen für Website-Builder. Wir werden auch eine Open-Source-Community-Edition veröffentlichen. Bis dahin musst du uns vertrauen, wie die View-Keys gespeichert werden.

Wenn du Zahlungen über den Tresen annimmst, stellt das Tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> Lösungen vor, die du heute verwenden kannst.

## Nützliche Links

- [LibreMonero](https://libremonero.com)
- [Demo](https://libremonero.com/demo)
- [Dokumentation](https://libremonero.com/docs)
- [Preise](https://libremonero.com/pricing)
- [Hilfe](https://libremonero.com/help)
