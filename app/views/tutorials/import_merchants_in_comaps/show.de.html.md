Die Bank-Exit-Karte benötigt eine Internetverbindung, die auf Reisen, im Zug oder im Ausland oft fehlt. Um die Händler in allen Umständen griffbereit zu haben, kannst du sie in eine [[GPX]]-Datei exportieren und in [CoMaps](https://www.comaps.app) importieren, eine kostenlose Karten-App basierend auf [[OSM|OpenStreetMap]], die vollständig offline funktioniert. Dieses Tutorial beschreibt beide Schritte im Detail.

{{toc}}

## Exportiere die Händler von der Karte

Auf der [Karte](<%= maps_path %>), beginne damit, die zu exportierenden Händler mit den Suchfiltern auszuwählen; ohne Filter werden alle Händler exportiert. In diesem Beispiel exportieren wir diejenigen, die Monero in Frankreich akzeptieren.

Öffne dann das Menü, indem du auf die drei vertikalen Punkte klickst, und klicke auf **Händler herunterladen**: Dein Browser speichert eine `.gpx`-Datei, normalerweise im **Downloads**-Ordner.

![Händler als GPX exportieren](<%= image_path("tutorials/import-merchants-in-comaps/en/00_export_merchants_as_gpx.png") %>)

## Importiere die Datei in CoMaps

Öffne die **CoMaps**-App auf deinem Telefon, nachdem du sie bei Bedarf von ihrer [offiziellen Website](https://www.comaps.app) installiert hast.

![CoMaps-Logo](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

Tippe von der Karte aus auf das **Stern-Symbol** im unteren Menü, um den Bildschirm **Lesezeichen und Tracks** zu öffnen.

![Leere Karte](<%= image_path("tutorials/import-merchants-in-comaps/en/01_empty_map.png") %>)

Wähle im Optionsmenü **Lesezeichen und Tracks importieren** und wähle dann die eben heruntergeladene `.gpx`-Datei. Der Import startet sofort; er kann eine Weile dauern, wenn die Datei viele Händler enthält.

![GPX-Import-Einstellungen](<%= image_path("tutorials/import-merchants-in-comaps/en/02_settings_import_gpx.png") %>)

## Finde die Händler auf der Karte

Sobald der Import abgeschlossen ist, erscheinen die Händler auf der CoMaps-Karte. Tippe auf eine Markierung, um ihre Details anzuzeigen, oder starte eine Route zu ihr, auch ohne Netzwerk.

![Karte mit geöffneter Markierung](<%= image_path("tutorials/import-merchants-in-comaps/en/04_maps_with_opened_marker.png") %>)

Um sie vorübergehend auszublenden, gehe zurück zum Bildschirm **Lesezeichen und Tracks** und tippe auf das kleine **Augen-Symbol** links von der importierten Datei. Tippe erneut darauf, um sie anzuzeigen.

![Importierte GPX-Einstellungen](<%= image_path("tutorials/import-merchants-in-comaps/en/03_settings_gpx_imported.png") %>)

> [!WARNING]
> Die importierte Datei aktualisiert sich nicht selbst. Um die neuen Händler und die neuesten Korrekturen zu erhalten, lade eine neue Datei von der Karte herunter und importiere sie erneut in CoMaps, wobei du die alte löschst.

## Nützliche Links

- [Offizielle CoMaps-Website](https://www.comaps.app)
- [Community-Hilfe auf Telegram](https://t.me/SortieDeBanque)
- [Community-Hilfe auf Matrix](https://matrix.to/#/#bankexit:matrix.org)
