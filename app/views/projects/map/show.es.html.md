Tener bitcoins o moneros en el teléfono está bien. Saber dónde gastarlos está mejor. El mapa de Salida del Banco reúne comercios de todo el mundo que aceptan [[BTC|Bitcoin]], [[XMR|Monero]] o la [[G1|June]]: restaurantes, alojamientos, artesanos, profesionales de la salud y muchos más. Este artículo explica cómo encontrar una dirección, de dónde sale la información y cómo añadir un comercio.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![El mapa de comercios](/pwa/screenshot-wide-es.jpg)](<%= maps_path %>)

## Encontrar un comercio

Si ya sabes lo que buscas, escribe un nombre, una dirección o una palabra clave en el buscador. Si no, empieza por los filtros: elige un país, un tipo de actividad y la moneda con la que quieres pagar. El mapa incluye Bitcoin, Monero y la June, y también el oro y la plata.

Otras opciones permiten afinar la lista. Puedes ver solo los comercios que están abiertos en este momento, los que entregan a domicilio, los añadidos recientemente o los que no piden [[KYC|verificación de identidad]]. Otra opción descarta los comercios que solo aceptan Bitcoin por la red [[LN|Lightning]].

Al hacer clic en un comercio se abre su ficha, con las monedas que acepta y los datos conocidos, como la dirección o el horario. Si prefieres no usar el mapa, los mismos resultados se pueden ver en forma de cuadrícula o de tabla.

> [!TIP]
> Llama antes de hacer un viaje largo. Un cambio de dueño o de costumbres no siempre se comunica enseguida.

## Llevarse el mapa de viaje

Cuando viajamos, la conexión suele fallar en el peor momento. Puedes exportar los comercios que aparecen en pantalla a un archivo [[GPX]] y abrirlo en una aplicación de mapas que funcione sin conexión. Los pasos están en el tutorial para <%= link_to "importar los comercios en CoMaps", tutorial_path("import-merchants-in-comaps") %>.

El mapa también se puede mostrar en otro sitio web, por ejemplo el de una asociación, limitado a un país o a una moneda. Lo explica el tutorial <%= article_link_to(Tutorial, "documentation-embed-map") %>.

## De dónde sale la información

El mapa se basa en [[OSM|OpenStreetMap]], un mapa libre del mundo que cualquiera puede completar, un poco como Wikipedia. No tenemos, por tanto, un fichero privado de comerciantes: leemos los datos públicos de OpenStreetMap cuatro veces al día para actualizar el mapa.

Esto tiene una consecuencia muy útil. Un comercio añadido para nuestro mapa beneficia a todas las aplicaciones que usan OpenStreetMap, y una corrección hecha en otro lugar acaba llegando al nuestro.

## Añadir un comercio

¿Tu panadero acaba de aceptar su primer pago en Monero? El formulario <%= link_to "Sugerir un comerciante", new_merchant_proposal_path %> permite comunicarlo sin saber nada de OpenStreetMap. Cada propuesta se revisa antes de añadirla. Cuando el comercio ya está en OpenStreetMap, aparece en el mapa con la siguiente actualización.

OpenStreetMap solo admite lugares reales. Una actividad que existe únicamente en internet no puede figurar en él: su sitio es nuestro directorio, no el mapa.

## Si tienes un comercio

Estar en el mapa permite que te encuentren clientes que buscan precisamente un lugar donde pagar así. Primero hay que poder cobrar: el tutorial para <%= link_to "aceptar Monero y Bitcoin en tu negocio", tutorial_path("cryptopayment-for-business") %> repasa los pasos uno a uno, desde la billetera hasta la contabilidad. Después, propón tu comercio con el mismo formulario que los demás.

Avisa también a los clientes que ya entran por tu puerta. Con <%= link_to "CryptoBox", project_path("cryptobox") %> puedes imprimir una pegatina para el escaparate o la caja.

## Lo que conviene tener en cuenta

El mapa vale lo que valen las contribuciones. Algunas regiones están bien cubiertas y otras casi vacías, y una ficha puede haberse quedado antigua. Si ves un error, comunícalo desde la ficha del comercio: le ahorrarás un viaje inútil a la siguiente persona.

## Enlaces útiles

- [El mapa de comercios](<%= maps_path %>)
- [Sugerir un comerciante](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
