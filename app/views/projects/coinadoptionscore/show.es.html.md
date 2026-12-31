Los rankings habituales ordenan las criptomonedas por su valor en los mercados. Te dicen cuánto dinero se invierte en ellas, pero nada sobre cómo se usan: ¿cuántos negocios las aceptan realmente? Esa es la pregunta que responde [CoinAdoptionScore](https://coinadoptionscore.com), el indicador creado por Bank-Exit. Compara el número de negocios que aceptan una moneda con el valor que el mercado le da. Este artículo explica cómo se calcula el puntaje, cómo leerlo y dónde están sus límites.

<p class="text-center"><%= link_to "Ver el ranking", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## El precio no cuenta toda la historia

La capitalización de mercado de una criptomoneda es su precio multiplicado por el número de unidades en circulación. Muestra lo que los compradores están dispuestos a pagar, no lo que hacen con sus monedas. Una moneda puede valer miles de millones y no ser aceptada en ninguna parte.

Los negocios nos dicen algo más. Un dueño de restaurante que pone Monero en el escaparate ha configurado una wallet y acepta que le paguen de esa manera. Esto se puede contar, y eso es lo que hace CoinAdoptionScore.

## Cómo se calcula el puntaje

La fórmula cabe en una línea: el número de negocios, dividido por la capitalización de mercado en miles de millones de dólares. Toma una moneda aceptada por 500 negocios y valuada en 10 mil millones de dólares. Su puntaje es 50, lo que significa 50 negocios por cada mil millones.

Cuanto más alto el puntaje, más se usa la moneda en relación con su precio. Una moneda pequeña que es popular entre los comercios puede por lo tanto clasificar por delante de un gigante.

Los negocios se cuentan usando [[OSM|OpenStreetMap]], el mapa libre sobre el que también se construye [nuestro propio mapa](<%= maps_path %>). Los [[ATM|cajeros automáticos]] se dejan fuera, porque se usan para comprar o vender criptomoneda, no para pagar una compra. Las capitalizaciones de mercado vienen de CoinMarketCap.

<%= image_tag @record.figure, alt: "Ejemplo de cálculo: 500 negocios divididos por 10 mil millones de dólares dan un puntaje de 50" %>

## Lo que muestra la tabla

Seguimos alrededor de quince criptomonedas. Junto al puntaje, la tabla da el número de negocios, cómo ha cambiado en tres meses y la capitalización de mercado. Un gráfico traza su progreso a lo largo del tiempo.

Otras columnas califican la privacidad y la soberanía de cada moneda. Aquellas que protegen la privacidad por defecto se distinguen de aquellas donde tienes que activar una opción.

Todos los datos se pueden descargar en formatos [[CSV]] y [[JSON]], para que puedas rehacer los cálculos tú mismo o dibujar tus propios gráficos.

## Por qué solo estas monedas

Hay miles de criptomonedas, y hemos hecho una selección. Mantenemos proyectos con código de código abierto y un lanzamiento justo, cuya red se basa al menos parcialmente en [[PoW|prueba de trabajo]]. Esta es una elección deliberada, y explica por qué faltan algunos nombres familiares.

## Leyendo el puntaje con cuidado

El resultado depende de dos números que ambos se mueven. Si el precio de una moneda se reduce a la mitad, su puntaje se duplica sin que un solo negocio adicional la acepte. Así que siempre mira el número de negocios y cómo está cambiando, no solo el ranking.

Los datos también pueden faltar. En diciembre de 2026, por ejemplo, la capitalización de mercado de varias monedas, incluyendo Bitcoin, no estaba disponible, y su puntaje se mostraba como cero, aunque Bitcoin tenía más de 30.000 negocios. Un cero no siempre significa que nadie use la moneda.

Finalmente, el puntaje depende de los negocios listados en OpenStreetMap. Aquellos que nadie ha reportado no cuentan, y el puntaje no dice nada sobre cuántos pagos se realmente hacen.

> [!WARNING]
> Un buen puntaje no significa que una moneda vaya a ganar valor. Mide el uso, y no es consejo de compra.

## Mejorando la medición

Si un negocio cerca de ti acepta Bitcoin o Monero y no está en el mapa, puedes reportarlo con el formulario <%= link_to "Sugerir un comercio", new_merchant_proposal_path %>. Una vez agregado a OpenStreetMap, también puede contarse.

Nuestra app <%= article_link_to(Project, "open-crypto-portfolio") %> también sigue esta adopción: su pestaña "Noticias" muestra cómo está creciendo el número de negocios, basado en datos de OpenStreetMap.

## Enlaces útiles

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
