La mapa de Bank-Exit necesita una conexión a Internet, que a menudo falta cuando viajas, en un tren o en el extranjero. Para tener los comercios a mano en todas las circunstancias, puedes exportarlos a un archivo [[GPX]] e importalos en [CoMaps](https://www.comaps.app), una aplicación de mapas libre basada en [[OSM|OpenStreetMap]] que funciona completamente sin conexión. Este tutorial detalla ambos pasos.

{{toc}}

## Exportar los comercios del mapa

En el [mapa](<%= maps_path %>), comienza eligiendo los comercios a exportar con los filtros de búsqueda; sin ningún filtro, se exportan todos los comercios. En este ejemplo, exportamos los que aceptan Monero en Francia.

Luego abre el menú haciendo clic en los tres puntos verticales, y haz clic en **Descargar comercios**: tu navegador guarda un archivo `.gpx`, generalmente en la carpeta **Descargas**.

![Exportar comercios como GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/00_export_merchants_as_gpx.png") %>)

## Importar el archivo en CoMaps

Abre la aplicación **CoMaps** en tu teléfono, después de instalarla desde su [sitio web oficial](https://www.comaps.app) si es necesario.

![Logo de CoMaps](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

Desde el mapa, toca el **icono de estrella** en el menú inferior para abrir la pantalla **Marcadores y pistas**.

![Mapa vacío](<%= image_path("tutorials/import-merchants-in-comaps/en/01_empty_map.png") %>)

En el menú de opciones, elige **Importar marcadores y pistas**, luego selecciona el archivo `.gpx` que acabas de descargar. La importación comienza de inmediato; puede tardar un tiempo si el archivo contiene muchos comercios.

![Configuración de importación GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/02_settings_import_gpx.png") %>)

## Encontrar los comercios en el mapa

Una vez que la importación esté completa, los comercios aparecen en el mapa de CoMaps. Toca un marcador para mostrar sus detalles, o inicia una ruta hacia él, incluso sin red.

![Mapa con marcador abierto](<%= image_path("tutorials/import-merchants-in-comaps/en/04_maps_with_opened_marker.png") %>)

Para ocultarlos temporalmente, vuelve a la pantalla **Marcadores y pistas** y toca el pequeño **icono de ojo** a la izquierda del archivo importado. Tócalo nuevamente para mostrarlos.

![Configuración de GPX importado](<%= image_path("tutorials/import-merchants-in-comaps/en/03_settings_gpx_imported.png") %>)

> [!WARNING]
> El archivo importado no se actualiza solo. Para obtener los nuevos comercios y las últimas correcciones, descarga un nuevo archivo del mapa e impórtalo nuevamente en CoMaps, eliminando el antiguo.

## Enlaces útiles

- [Sitio web oficial de CoMaps](https://www.comaps.app)
- [Ayuda de la comunidad en Telegram](https://t.me/SortieDeBanque)
- [Ayuda de la comunidad en Matrix](https://matrix.to/#/#bankexit:matrix.org)
