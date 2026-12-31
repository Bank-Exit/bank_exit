Die üblichen Rankings sortieren Kryptowährungen nach ihrem Wert auf den Märkten. Sie sagen dir, wie viel Geld in sie investiert ist, aber nichts darüber, wie sie verwendet werden: Wie viele Unternehmen akzeptieren sie wirklich? Das ist die Frage, die [CoinAdoptionScore](https://coinadoptionscore.com) beantwortet, der von Bank-Exit erstellte Indikator. Er vergleicht die Anzahl der Unternehmen, die eine Währung akzeptieren, mit dem Wert, den der Markt ihr gibt. Dieser Artikel erklärt, wie der Score berechnet wird, wie man ihn liest und wo seine Grenzen liegen.

<p class="text-center"><%= link_to "Das Ranking sehen", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Der Preis erzählt nicht die ganze Geschichte

Die Marktkapitalisierung einer Kryptowährung ist ihr Preis multipliziert mit der Anzahl der im Umlauf befindlichen Einheiten. Sie zeigt, was Käufer zu zahlen bereit sind, nicht, was sie mit ihren Coins tun. Eine Währung kann Milliarden wert sein und nirgendwo akzeptiert werden.

Unternehmen sagen uns etwas anderes. Ein Restaurantbesitzer, der Monero ins Schaufenster stellt, hat eine Wallet eingerichtet und stimmt zu, auf diese Weise bezahlt zu werden. Das kann gezählt werden, und das ist, was CoinAdoptionScore tut.

## Wie der Score berechnet wird

Die Formel passt auf eine Zeile: die Anzahl der Unternehmen, geteilt durch die Marktkapitalisierung in Milliarden Dollar. Nimm eine Währung, die von 500 Unternehmen akzeptiert wird und 10 Milliarden Dollar wert ist. Ihr Score ist 50, was 50 Unternehmen pro Milliarde bedeutet.

Je höher der Score, desto mehr wird die Währung im Verhältnis zu ihrem Preis verwendet. Eine kleine Währung, die bei Händlern beliebt ist, kann daher vor einem Riesen rangieren.

Unternehmen werden mit [[OSM|OpenStreetMap]] gezählt, der kostenlosen Karte, auf der auch [unsere eigene Karte](<%= maps_path %>) aufgebaut ist. [[ATM|Geldautomaten]] werden ausgelassen, weil sie zum Kaufen oder Verkaufen von Kryptowährung verwendet werden, nicht zum Bezahlen eines Einkaufs. Marktkapitalisierungen kommen von CoinMarketCap.

<%= image_tag @record.figure, alt: "Beispielberechnung: 500 Unternehmen geteilt durch 10 Milliarden Dollar ergeben einen Score von 50" %>

## Was die Tabelle zeigt

Wir verfolgen etwa fünfzehn Kryptowährungen. Neben dem Score gibt die Tabelle die Anzahl der Unternehmen, wie sie sich über drei Monate verändert hat und die Marktkapitalisierung an. Ein Diagramm verfolgt ihren Fortschritt im Zeitverlauf.

Andere Spalten bewerten die Privatsphäre und Souveränität jeder Währung. Diejenigen, die die Privatsphäre standardmäßig schützen, werden von denen unterschieden, bei denen man eine Option einschalten muss.

Alle Daten können in [[CSV]]- und [[JSON]]-Formaten heruntergeladen werden, sodass du die Berechnungen selbst wiederholen oder deine eigenen Diagramme zeichnen kannst.

## Warum nur diese Währungen

Es gibt Tausende von Kryptowährungen, und wir haben eine Auswahl getroffen. Wir behalten Projekte mit Open-Source-Code und einem fairen Start, deren Netzwerk mindestens teilweise auf [[PoW|Proof of Work]] beruht. Dies ist eine bewusste Wahl, und sie erklärt, warum einige bekannte Namen fehlen.

## Den Score mit Vorsicht lesen

Das Ergebnis hängt von zwei Zahlen ab, die sich beide bewegen. Wenn sich der Preis einer Währung halbiert, verdoppelt sich ihr Score, ohne dass ein einziges zusätzliches Unternehmen sie akzeptiert. Schaue also immer auf die Anzahl der Unternehmen und wie sie sich verändert, nicht nur auf das Ranking.

Daten können auch fehlen. Im Dezember 2026 war zum Beispiel die Marktkapitalisierung mehrerer Währungen, einschließlich Bitcoin, nicht verfügbar, und ihr Score wurde als Null angezeigt, obwohl Bitcoin mehr als 30.000 Unternehmen hatte. Eine Null bedeutet nicht immer, dass niemand die Währung verwendet.

Schließlich hängt der Score von den in OpenStreetMap gelisteten Unternehmen ab. Diejenigen, die niemand gemeldet hat, zählen nicht, und der Score sagt nichts darüber aus, wie viele Zahlungen tatsächlich getätigt werden.

> [!WARNING]
> Ein guter Score bedeutet nicht, dass eine Währung an Wert gewinnen wird. Er misst die Verwendung und ist keine Kaufempfehlung.

## Die Messung verbessern

Wenn ein Unternehmen in deiner Nähe Bitcoin oder Monero akzeptiert und nicht auf der Karte ist, kannst du es mit dem Formular <%= link_to "Einen Händler vorschlagen", new_merchant_proposal_path %> melden. Sobald es zu OpenStreetMap hinzugefügt wurde, kann es auch gezählt werden.

Unsere App <%= article_link_to(Project, "open-crypto-portfolio") %> verfolgt diese Adoption ebenfalls: Ihr "News"-Tab zeigt, wie die Anzahl der Unternehmen wächst, basierend auf OpenStreetMap-Daten.

## Nützliche Links

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
