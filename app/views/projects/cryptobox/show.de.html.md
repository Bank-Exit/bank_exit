Um eine Spende oder eine Zahlung in Kryptowährung zu empfangen, brauchst du nur eine Adresse. Du musst sie noch zeigen: Fast hundert Zeichen, die unten auf einer Seite eingefügt sind, inspirieren kein Vertrauen, und niemand wird sie von Hand abtippen. [CryptoBox](https://monero-map.org/crypto_box), unser kostenloses Werkzeug, verwandelt diese Adresse in ein sauberes Banner mit einem QR-Code, zum Aufkleben auf ein Schaufenster oder Platzieren auf einer Website. Dieser Artikel zeigt, wie du deins erstellst und verwendest.

<p class="text-center"><%= link_to "Mein Banner erstellen", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Aufkleber oder Spendenbanner

CryptoBox macht zwei Arten von Visuals. Das erste ist ein Aufkleber für Händler, um an die Tür oder neben die Kasse zu kleben, damit Kunden wissen, dass sie so zahlen können. Das zweite ist ein Spendenbanner, für einen Verein, einen Creator oder ein Free-Software-Projekt.

In beiden Fällen wählst du zwischen Monero, Bitcoin und [[G1|June]]. Jedes Banner deckt eine einzelne Währung ab. Wenn du mehrere akzeptierst, erstelle eines für jede.

[![Drei CryptoBox-Aufkleber für Monero, Bitcoin und June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Deins erstellen

Wähle die Währung und füge dann deine Empfangsadresse ein. Du findest sie in deiner [[Wallet|Wallet]] auf dem Bildschirm, der zum Empfangen einer Zahlung verwendet wird. Wenn du noch keine hast, beginne mit dem Tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Du kannst dann einen Namen oder Spitznamen hinzufügen, zusammen mit einer Website-Adresse oder einer Kontakt-E-Mail. Das Banner erscheint mit seinem QR-Code, und du kannst es drucken oder als Bild speichern.

> [!TIP]
> Scanne vor dem Drucken den Code mit einem anderen Telefon und sende dir selbst einen winzigen Betrag. Ein Fehler in der Adresse ist auf dem Bildschirm leicht zu beheben, viel weniger auf fünfzig Aufklebern.

## Auf einer Website anzeigen

Für eine Website stellt CryptoBox HTML-Code zum Kopieren und Einfügen bereit, zusammen mit dem Bild. Eine einfachere Version enthält nur das Bild und die Adresse. Einmal platziert, hängt das Banner nicht mehr von CryptoBox ab: Wenn das Werkzeug verschwände, würde deins weiter funktionieren.

Das Geld geht direkt an deine Wallet. CryptoBox sammelt nichts und nimmt keine Gebühr, da es nur deine Adresse layoutet.

## Eine Adresse, die jeder sehen kann

Jeder kann eine öffentlich angezeigte Adresse lesen, und die drei Währungen verhalten sich nicht gleich. Mit Bitcoin und June können Transaktionen nachverfolgt werden: Wer die Adresse kennt, kann die erhaltenen Beträge nachschlagen. Mit Monero bleibt diese Information unlesbar. Wenn du deine Spendensumme lieber nicht offenlegen möchtest, wähle Monero.

## Das Werkzeug offline verwenden

Der [Quellcode](https://github.com/Bank-Exit/Crypto_Box_sticker) ist öffentlich, unter der freien AGPL-3.0-Lizenz. Du kannst das Archiv herunterladen, entpacken und die `index.html`-Datei in deinem Browser öffnen: CryptoBox läuft dann von deinem eigenen Computer.

## Was es nicht tut

CryptoBox zeigt eine Adresse, nichts weiter. Es berechnet keinen Betrag, sagt dir nicht, wann eine Zahlung ankommt, und kann nicht sagen, welcher Kunde gezahlt hat. Für einen Online-Shop ist diese Verfolgung die Aufgabe von <%= article_link_to(Project, "libremonero") %>. Für einen physischen Laden stellt das Tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> die Werkzeuge zum Annehmen von Zahlungen vor.

Vorerst ist die Oberfläche nur auf Französisch verfügbar. Wir planen, sie ins Englische zu übersetzen.

## Nützliche Links

- [CryptoBox](https://monero-map.org/crypto_box)
- [Quellcode](https://github.com/Bank-Exit/Crypto_Box_sticker)
