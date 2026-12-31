Bitcoins oder Moneros auf deinem Telefon zu haben ist das eine. Zu wissen, wo man sie ausgibt, ist ein anderes. Die Bank-Exit-Karte listet Unternehmen auf der ganzen Welt auf, die [[BTC|Bitcoin]], [[XMR|Monero]] oder [[G1|June]] akzeptieren: Restaurants, Unterkünfte, Handwerker, Gesundheitsfachkräfte und viele mehr. Dieser Artikel erklärt, wie man eine Adresse findet, woher die Informationen kommen und wie man ein Unternehmen hinzufügt.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![Die Händlerkarte](/pwa/screenshot-wide-en.jpg)](<%= maps_path %>)

## Ein Unternehmen finden

Wenn du weißt, wonach du suchst, gib einen Namen, eine Adresse oder ein Stichwort in das Suchfeld ein. Andernfalls beginne mit den Filtern: Wähle ein Land, einen Unternehmenstyp und die Währung, mit der du zahlen möchtest. Die Karte deckt Bitcoin, Monero und June ab, sowie Gold und Silber.

Andere Optionen grenzen die Liste ein. Du kannst nur die Unternehmen behalten, die jetzt geöffnet sind, diejenigen, die liefern, die kürzlich hinzugefügt wurden oder die keine [[KYC|Identitätsüberprüfung]] verlangen. Eine andere Option lässt die Unternehmen aus, die Bitcoin nur über das [[LN|Lightning]]-Netzwerk annehmen.

Ein Klick auf ein Unternehmen öffnet seine Seite, mit den Währungen, die es akzeptiert, und allem anderen, was über es bekannt ist, wie seiner Adresse oder Öffnungszeiten. Wenn du lieber keine Karte verwenden möchtest, können die gleichen Ergebnisse als Raster oder Tabelle angezeigt werden.

> [!TIP]
> Ruf vor einer langen Reise an. Ein Wechsel des Inhabers oder der Gewohnheiten wird nicht immer sofort gemeldet.

## Nimm die Karte mit dir

Wenn du reist, neigt das Netzwerk dazu, im schlechtesten Moment auszufallen. Du kannst die angezeigten Unternehmen in eine [[GPX]]-Datei exportieren und sie dann in einer Karten-App öffnen, die offline funktioniert. Das Tutorial <%= article_link_to(Tutorial, "import-merchants-in-comaps") %> behandelt jeden Schritt.

Die Karte kann auch auf einer anderen Website angezeigt werden, wie der eines lokalen Vereins, und auf ein Land oder eine Währung beschränkt werden. Siehe das Tutorial <%= article_link_to(Tutorial, "documentation-embed-map") %>.

## Woher die Informationen kommen

Die Karte basiert auf [[OSM|OpenStreetMap]], einer kostenlosen Karte der Welt, zu der jeder etwas hinzufügen kann, ein wenig wie Wikipedia. Wir führen daher keine private Liste von Händlern: Wir lesen die öffentlichen Daten von OpenStreetMap viermal am Tag, um die Karte zu aktualisieren.

Dies hat einen angenehmen Nebeneffekt. Ein Unternehmen, das für unsere Karte hinzugefügt wird, kommt jeder App zugute, die OpenStreetMap verwendet, und eine anderswo vorgenommene Korrektur erreicht uns schließlich.

## Ein Unternehmen hinzufügen

Hat dein Bäcker gerade eine erste Zahlung in Monero angenommen? Das Formular <%= link_to "Einen Händler vorschlagen", new_merchant_proposal_path %> lässt dich dies melden, auch wenn du nichts über OpenStreetMap weißt. Jeder Vorschlag wird überprüft, bevor er hinzugefügt wird. Sobald das Unternehmen in OpenStreetMap ist, erscheint es bei der nächsten Aktualisierung auf der Karte.

OpenStreetMap akzeptiert nur reale Orte. Ein Unternehmen, das ausschließlich online existiert, kann dort nicht gelistet werden: Es gehört in unser Verzeichnis statt auf die Karte.

## Wenn du ein Unternehmen führst

Auf der Karte zu sein bedeutet, von Kunden gefunden zu werden, die genau nach dieser Zahlungsweise suchen. Du musst zuerst in der Lage sein, Zahlungen anzunehmen: Das Tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> geht die Schritte einzeln durch, von der Wallet bis zu den Konten. Schlage dann dein Unternehmen mit dem gleichen Formular wie alle anderen vor.

Denke daran, es den Kunden zu sagen, die bereits durch deine Tür kommen. Mit <%= link_to "CryptoBox", project_path("cryptobox") %> kannst du einen Aufkleber für dein Schaufenster oder deine Kasse drucken.

## Was man im Hinterkopf behalten sollte

Die Karte ist nur so gut wie ihre Beiträge. Einige Regionen sind gut abgedeckt, andere fast leer, und ein Eintrag kann veraltet sein. Wenn du einen Fehler entdeckst, melde ihn von der Seite des Unternehmens aus: Du wirst der nächsten Person eine verschwendete Reise ersparen.

## Nützliche Links

- [Die Händlerkarte](<%= maps_path %>)
- [Einen Händler vorschlagen](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
