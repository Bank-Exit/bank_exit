La mappa di Bank-Exit ha bisogno di una connessione Internet, che spesso manca quando viaggi, in treno o all'estero. Per avere i commercianti a portata di mano in ogni circumstance, puoi esportarli in un file [[GPX]] e importarli in [CoMaps](https://www.comaps.app), un'app di mappe gratuita basata su [[OSM|OpenStreetMap]] che funziona completamente offline. Questo tutorial dettaglia entrambi i passi.

{{toc}}

## Esporta i commercianti dalla mappa

Sulla [mappa](<%= maps_path %>), inizia scegliendo i commercianti da esportare con i filtri di ricerca; senza alcun filtro, vengono esportati tutti i commercianti. In questo esempio, esportiamo quelli che accettano Monero in Francia.

Poi apri il menu cliccando i tre punti verticali, e clicca **Scarica commercianti**: il tuo browser salva un file `.gpx`, generalmente nella cartella **Download**.

![Esporta commercianti come GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/00_export_merchants_as_gpx.png") %>)

## Importa il file in CoMaps

Apri l'app **CoMaps** sul tuo telefono, dopo averla installata dal suo [sito web ufficiale](https://www.comaps.app) se necessario.

![Logo CoMaps](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

Dalla mappa, tocca l'**icona a stella** nel menu in basso per aprire la schermata **Segnalibri e tracce**.

![Mappa vuota](<%= image_path("tutorials/import-merchants-in-comaps/en/01_empty_map.png") %>)

Nel menu delle opzioni, scegli **Importa segnalibri e tracce**, poi seleziona il file `.gpx` che hai appena scaricato. L'importazione inizia subito; può richiedere del tempo se il file contiene molti commercianti.

![Impostazioni importazione GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/02_settings_import_gpx.png") %>)

## Trova i commercianti sulla mappa

Una volta completata l'importazione, i commercianti appear sulla mappa di CoMaps. Tocca un marker per visualizzarne i dettagli, o avvia un percorso verso di esso, anche senza rete.

![Mappa con marker aperto](<%= image_path("tutorials/import-merchants-in-comaps/en/04_maps_with_opened_marker.png") %>)

Per nasconderli temporaneamente, torna alla schermata **Segnalibri e tracce** e tocca la piccola **icona a occhio** a sinistra del file importato. Toccala di nuovo per mostrarli.

![Impostazioni GPX importato](<%= image_path("tutorials/import-merchants-in-comaps/en/03_settings_gpx_imported.png") %>)

> [!WARNING]
> Il file importato non si aggiorna da solo. Per ottenere i nuovi commercianti e le ultime correzioni, scarica un nuovo file dalla mappa e importalo di nuovo in CoMaps, eliminando il vecchio.

## Link utili

- [Sito web ufficiale di CoMaps](https://www.comaps.app)
- [Aiuto della comunità su Telegram](https://t.me/SortieDeBanque)
- [Aiuto della comunità su Matrix](https://matrix.to/#/#bankexit:matrix.org)
