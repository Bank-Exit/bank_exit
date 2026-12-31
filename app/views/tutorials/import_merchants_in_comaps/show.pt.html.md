O mapa Bank-Exit precisa de uma ligação à Internet, que muitas vezes falta quando viaja, no comboio ou no estrangeiro. Para ter os comerciantes à mão em todas as circunstâncias, pode exportá-los para um ficheiro [[GPX]] e importá-los no [CoMaps](https://www.comaps.app), uma app de mapas gratuita baseada em [[OSM|OpenStreetMap]] que funciona completamente offline. Este tutorial detalha ambos os passos.

{{toc}}

## Exporte os comerciantes do mapa

No [mapa](<%= maps_path %>), comece por escolher os comerciantes a exportar com os filtros de pesquisa; sem qualquer filtro, todos os comerciantes são exportados. Neste exemplo, exportamos os que aceitam Monero em França.

Depois abra o menu clicando nos três pontos verticais, e clique em **Descarregar comerciantes**: o seu browser guarda um ficheiro `.gpx`, geralmente na pasta **Descargas**.

![Exportar comerciantes como GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/00_export_merchants_as_gpx.png") %>)

## Importe o ficheiro no CoMaps

Abra a app **CoMaps** no seu telemóvel, depois de a instalar a partir do seu [site oficial](https://www.comaps.app) se necessário.

![Logotipo CoMaps](<%= image_path("tutorials/import-merchants-in-comaps/logo_comaps.webp") %>)

A partir do mapa, toque no **ícone de estrela** no menu inferior para abrir o ecrã **Marcadores e trilhas**.

![Mapa vazio](<%= image_path("tutorials/import-merchants-in-comaps/en/01_empty_map.png") %>)

No menu de opções, escolha **Importar marcadores e trilhas**, depois selecione o ficheiro `.gpx` que acabou de descarregar. A importação começa imediatamente; pode demorar se o ficheiro contiver muitos comerciantes.

![Definições de importação GPX](<%= image_path("tutorials/import-merchants-in-comaps/en/02_settings_import_gpx.png") %>)

## Encontre os comerciantes no mapa

Uma vez a importação concluída, os comerciantes aparecem no mapa do CoMaps. Toque num marcador para mostrar os seus detalhes, ou inicie uma rota para ele, mesmo sem rede.

![Mapa com marcador aberto](<%= image_path("tutorials/import-merchants-in-comaps/en/04_maps_with_opened_marker.png") %>)

Para os esconder temporariamente, volte ao ecrã **Marcadores e trilhas** e toque no pequeno **ícone de olho** à esquerda do ficheiro importado. Toque novamente para os mostrar.

![Definições de GPX importado](<%= image_path("tutorials/import-merchants-in-comaps/en/03_settings_gpx_imported.png") %>)

> [!WARNING]
> O ficheiro importado não se atualiza sozinho. Para obter os novos comerciantes e as últimas correções, descarregue um novo ficheiro do mapa e importe-o novamente no CoMaps, eliminando o antigo.

## Links úteis

- [Site oficial do CoMaps](https://www.comaps.app)
- [Ajuda da comunidade no Telegram](https://t.me/SortieDeBanque)
- [Ajuda da comunidade no Matrix](https://matrix.to/#/#bankexit:matrix.org)
