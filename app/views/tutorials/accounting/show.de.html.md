Bitcoin oder Monero in deinem Unternehmen zu akzeptieren ist einfach geworden; diese Zahlungen in deinen Konten zu erfassen viel weniger. Zu welchem Wert sollte eine in [[XMR]] empfangene Zahlung erfasst werden? Was sollte deklariert werden, wenn sich der Preis bis zum Ende des Geschäftsjahres geändert hat? Um diese Fragen zu beantworten, stellt das Kollektiv eine kostenlose Open-Source-Tabelle bereit, die von einem Wirtschaftsprüfer und einem vereidigten Buchprüfer überprüft wurde und die die Zahlen berechnet, die du deinem Buchhalter geben musst.

> [!NOTE]
> Die Tabelle ist für französische Unternehmen konzipiert: SAS, SARL, Vereine, Kleinstunternehmen und Einzelunternehmen, und ist auf Französisch geschrieben. Sie erleichtert die Arbeit deines Buchhalters, ersetzt aber nicht seinen Rat.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## Die angewandten Buchhaltungsprinzipien

In Frankreich werden die von einem Unternehmen gehaltenen Kryptowährungen auf Konto 522, "digitale Token", erfasst. Jede empfangene Zahlung wird zu ihrem Wert in Euro am Tag ihres Empfangs eingetragen, und die Summe dieser Einträge bildet deinen Kryptowährungsumsatz.

Solange du deine Kryptowährungen behältst, wird kein Kapitalgewinn realisiert: Eine Preissteigerung hat keine Auswirkung auf dein steuerpflichtiges Einkommen. Ein Gewinn oder Verlust erscheint erst, wenn du sie verkaufst oder ausgibst. Standardmäßig berechnet die Tabelle ihn mit der gewichteten Durchschnittskostenmethode (CUMP auf Französisch), der einfachsten und vorsichtigtsten; die FIFO-Methode, "first in, first out", ist ebenfalls verfügbar.

Am Ende des Geschäftsjahres werden die Kryptowährungsbestände zum niedrigeren Wert ihrer Anschaffungskosten und ihres Marktwerts am 31. Dezember bewertet, im Einklang mit dem Vorsichtsprinzip.

## Fülle die Einstellungen aus

Der erste Tab, **01_Parametres**, beschreibt deine Situation: den Unternehmenstyp, das Steuerjahr, die Berechnungsmethode und die Monero- und Bitcoin-Preise am 31. Dezember, die du auf einer Website wie CoinGecko finden wirst. Wenn du bereits am 1. Januar Kryptowährungen hattest, gib auch diese Anfangsbestände ein.

![Einstellungen und Erklärungen](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_Der Einstellungs-Tab und die Erklärungen für den Buchhalter_

## Gib deine Transaktionen ein

Wenn du deine Zahlungen mit Bitrequest einnimmst, importiere einfach den CSV-Export der App in den **02_Bitrequest_import**-Tab. Für jede andere Wallet, wie Cake Wallet, kopiere deine Transaktionen Zeile für Zeile in den **03_Tout_autre_wallet**-Tab: die Richtung der Transaktion (empfangen oder gesendet), den Betrag, die Kryptowährung, ihren Wert in Euro am Transaktionsdatum und, wenn du möchtest, die Gebühren, den Kunden und eine Beschreibung.

Gib die Transaktionen in chronologischer Reihenfolge ein, von einer Wallet, die deinem Unternehmen gewidmet ist. Wenn diese manuelle Eingabe mühsam wird, ist das eher gute Nachrichten: Du hast genug Kunden, um zu Bitrequest und seinem Buchhaltungsexport zu wechseln.

![Manueller Transaktionsimport](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_Manuelle Eingabe der Transaktionen einer Cake-Wallet-Wallet_

## Sende die Ergebnisse an deinen Buchhalter

Der letzte Tab, **04_Resultats_Comptables**, füllt sich selbst aus. Er verfolgt die Bewegungen von Konto 522, die Gewinne und Verluste des Jahres und deine Kryptowährungsbestände. Er zeigt auch, ob dein Kryptowährungsumsatz die Umsatzsteuerbefreiungsschwelle überschreitet, die 2025 auf €85.800 festgelegt ist.

Drei Beträge sind alles, was dein Buchhalter für die Steuererklärung benötigt: der Kryptowährungsumsatz, die steuerpflichtigen Gewinne und der Wert der Schlussbestände in der Bilanz.

![Buchhaltungsergebnisse](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_Die Ergebnisse des Jahres, automatisch berechnet_

## Grenzen der aktuellen Version

Version 1.2 berechnet vollständig die Ergebnisse für Monero; vollständige Bitcoin-Unterstützung, einschließlich Anfangsbestände, wird hinzugefügt. Wenn du auf einen Fall stößt, den die Tabelle nicht abdeckt, oder wenn du sie verbessern möchtest, kontaktiere gerne das Kollektiv.

<%= render partial: "tutorials/accounting/accounting_download" %>
