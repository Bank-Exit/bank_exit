The Bank-Exit map needs an Internet connection, which is often missing when traveling, on a train or abroad. To keep the merchants at hand in all circumstances, you can export them to a [[GPX]] file and import them into [CoMaps](https://www.comaps.app), a free mapping app based on [[OSM|OpenStreetMap]] that works entirely offline. This tutorial details both steps.

{{toc}}

## Export the merchants from the map

On the [map](<%= maps_path %>), start by choosing the merchants to export with the search filters; without any filter, all merchants are exported. In this example, we export those accepting Monero in France.

Then open the menu by clicking the three vertical dots, and click **Download merchants**: your browser saves a `.gpx` file, usually in the **Downloads** folder.

![Export merchants as GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/00_export_merchants_as_gpx.png") %>)

## Import the file into CoMaps

Open the **CoMaps** app on your phone, after installing it from its [official website](https://www.comaps.app) if needed.

![CoMaps logo](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

From the map, tap the **star icon** in the bottom menu to open the **Bookmarks and tracks** screen.

![Empty map](<%= image_path("tutorials/import-merchants-in-comaps/en/01_empty_map.png") %>)

In the options menu, choose **Import bookmarks and tracks**, then select the `.gpx` file you just downloaded. The import starts right away; it may take a while if the file contains many merchants.

![Import GPX settings](<%= image_path("tutorials/import-merchants-in-comaps/en/02_settings_import_gpx.png") %>)

## Find the merchants on the map

Once the import is complete, the merchants appear on the CoMaps map. Tap a marker to display its details, or start a route to it, even without a network.

![Map with opened marker](<%= image_path("tutorials/import-merchants-in-comaps/en/04_maps_with_opened_marker.png") %>)

To hide them temporarily, go back to the **Bookmarks and tracks** screen and tap the small **eye icon** to the left of the imported file. Tap it again to show them.

![Imported GPX settings](<%= image_path("tutorials/import-merchants-in-comaps/en/03_settings_gpx_imported.png") %>)

> [!WARNING]
> The imported file does not update itself. To get the new merchants and the latest corrections, download a new file from the map and import it again into CoMaps, deleting the old one.

## Useful links

- [Official CoMaps website](https://www.comaps.app)
- [Community help on Telegram](https://t.me/SortieDeBanque)
- [Community help on Matrix](https://matrix.to/#/#bankexit:matrix.org)
