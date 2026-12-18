La carte de Sortie de Banque a besoin d'une connexion Internet, qui fait souvent défaut en voyage, dans le train ou à l'étranger. Pour garder les commerçants sous la main en toutes circonstances, vous pouvez les exporter dans un fichier [[GPX]] et les importer dans [CoMaps](https://www.comaps.app/fr), une application de cartographie libre, basée sur [[OSM|OpenStreetMap]], qui fonctionne entièrement hors ligne. Ce tutoriel détaille les deux étapes.

{{toc}}

## Exporter les commerçants depuis la carte

Sur la [carte](<%= maps_path %>), commencez par choisir les commerçants à exporter à l'aide des filtres de recherche ; sans filtre, tous les commerçants sont exportés. Dans cet exemple, on exporte ceux qui acceptent Monero en France.

Ouvrez ensuite le menu en cliquant sur les trois points verticaux, puis sur **Télécharger les commerçants** : votre navigateur enregistre un fichier `.gpx`, en général dans le dossier **Téléchargements**.

![Exporter les commerçants au format GPX](<%= image_path("tutorials/import-merchants-in-comaps/fr/00_export_merchants_as_gpx.png") %>)

## Importer le fichier dans CoMaps

Ouvrez l'application **CoMaps** sur votre téléphone, après l'avoir installée depuis son [site officiel](https://www.comaps.app/fr) si nécessaire.

![Logo de CoMaps](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

Depuis la carte, touchez l'**icône en forme d'étoile** dans le menu du bas pour ouvrir l'écran **Favoris et traces**.

![Carte vide](<%= image_path("tutorials/import-merchants-in-comaps/fr/01_empty_map.png") %>)

Dans le menu des options, choisissez **Importer des favoris et des traces**, puis sélectionnez le fichier `.gpx` que vous venez de télécharger. L'importation démarre aussitôt ; elle peut prendre un peu de temps si le fichier contient beaucoup de commerçants.

![Paramètres d'importation GPX](<%= image_path("tutorials/import-merchants-in-comaps/fr/02_settings_import_gpx.png") %>)

## Retrouver les commerçants sur la carte

Une fois l'importation terminée, les commerçants apparaissent sur la carte de CoMaps. Touchez un marqueur pour afficher ses informations, ou lancez un itinéraire vers lui, même sans réseau.

![Carte avec un marqueur ouvert](<%= image_path("tutorials/import-merchants-in-comaps/fr/04_maps_with_opened_marker.png") %>)

Pour les masquer temporairement, revenez sur l'écran **Favoris et traces** et touchez la petite **icône en forme d'œil** à gauche du fichier importé. Touchez-la de nouveau pour les réafficher.

![Paramètres du fichier GPX importé](<%= image_path("tutorials/import-merchants-in-comaps/fr/03_settings_gpx_imported.png") %>)

> [!WARNING]
> Le fichier importé ne se met pas à jour tout seul. Pour profiter des nouveaux commerçants et des dernières corrections, téléchargez un nouveau fichier depuis la carte et importez-le à nouveau dans CoMaps, en supprimant l'ancien.

## Liens utiles

- [Site officiel de CoMaps](https://www.comaps.app/fr)
- [Aide de la communauté sur Telegram](https://t.me/SortieDeBanque)
- [Aide de la communauté sur Matrix](https://matrix.to/#/#bankexit:matrix.org)
