Cuando comienzas a ahorrar en Monero o Bitcoin, pronto terminas abriendo una hoja de cálculo o una aplicación para saber cuánto posees, cuánto pagaste por ello y cuánto vale hoy. CoinGecko y CoinMarketCap, por ejemplo, vinculan la lista de tus posesiones a una cuenta, vinculada a tu dirección de correo electrónico. [Open Crypto Portfolio](https://libremonero.com/portfolio), la aplicación de seguimiento de Bank-Exit, hace el mismo trabajo sin una cuenta, y sin que tus datos salgan de tu dispositivo. Este artículo explica qué puede hacer, cómo protege tu privacidad y cómo usarla bien.

<p class="text-center"><%= link_to "Lanzar Open Crypto Portfolio", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Una lista solo para tus ojos

Seguir tus ahorros parece inofensivo. Sin embargo, es uno de los documentos más sensibles que puedes guardar: dice exactamente qué posees. Vinculada a un nombre, una dirección de correo electrónico o un número de teléfono, esta lista se vuelve valiosa para un estafador, y una filtración de datos no se puede deshacer.

Open Crypto Portfolio resuelve el problema en la fuente: la lista nunca se envía. Tus transacciones, montos y notas se almacenan en tu navegador o en tu teléfono, y todos los cálculos suceden allí. La aplicación solo usa internet para solicitar información pública, como precios de mercado o noticias, sin revelar nada sobre lo que posees.

<%= image_tag @record.figure, alt: "Una tableta muestra el valor de los ahorros en Monero, Bitcoin, oro y plata, junto a un teléfono bloqueado con un código" %>

## Cómo se diferencia de CoinGecko o CoinMarketCap

CoinGecko y CoinMarketCap también ofrecen seguimiento gratuito. La diferencia radica en lo que aprenden sobre ti. Aquí está lo que dicen sus páginas oficiales y políticas de privacidad, a diciembre de 2026:

<div class="comparison-table">

|                    | Open Crypto Portfolio  | CoinGecko                | CoinMarketCap          |
| ------------------ | ---------------------- | ------------------------ | ---------------------- |
| Cuenta            | ✅ Ninguna                | ❌ Solicitada             | ❌ Requerida            |
| Tus posesiones      | ✅ En tu dispositivo      | ❌ Vinculadas a tu cuenta  | ❌ Vinculadas a tu cuenta |
| Dirección IP         | ✅ No se guarda            | ❌ Recopilada             | ❌ Recopilada           |
| Seguimiento           | ✅ Ninguno                | ❌ Medición de audiencia  | ❌ Cookies publicitarias |
| Varios dispositivos    | ⚠️ Copia de seguridad para importar    | ✅ Automático             | ✅ Automático           |
| Seguir una wallet | ⚠️ Manual o archivo CSV  | ✅ Disponible             | ✅ Por dirección pública   |

</div>

Las últimas dos filas muestran el otro lado de la balanza: estos servicios encuentran tu seguimiento en todos tus dispositivos, y pueden seguir una wallet sin que tengas que ingresarlo todo. A cambio, tu lista está vinculada a una cuenta, y CoinMarketCap establece que procesa la dirección pública y las transacciones de la wallet que le confías.

Tomamos la decisión opuesta. Open Crypto Portfolio pide un poco más de esfuerzo, pero no hay cuenta que hackear, y ningún archivo de clientes que pueda filtrarse.

## Un cuaderno, no una wallet

La palabra "[[Portfolio|portafolio]]" puede ser engañosa. Open Crypto Portfolio no es una [[Wallet|wallet]]: no guarda ninguna criptomoneda, y ni puede recibir ni enviar ninguna. Es un cuaderno donde escribes tus compras, ventas e intercambios, mientras tus fondos permanecen donde están. Si aún no tienes una wallet, comienza con el tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> La aplicación nunca necesita tu [[Seed|frase semilla]] ni tus claves privadas. Si alguien te las pide en su nombre, es una estafa.

## Siguiendo tus ahorros día a día

La pantalla de precios muestra Monero, Bitcoin, oro y plata, con gráficos que van desde una semana hasta el historial completo. Puedes agregar otras criptomonedas. Desde la primera transacción que registras, la aplicación calcula tu precio de compra promedio y tu ganancia o pérdida, y traza cómo evolucionan tus ahorros.

Nada te obliga a mezclarlo todo. Puedes mantener varios portafolios, por ejemplo uno para ahorros a largo plazo y otro para gastos cotidianos, y mover posesiones de uno a otro. Cada uno tiene un espacio para notas, útil para recordar, dos años después, por qué tomaste una decisión dada. Y si ya usaste CoinMarketCap, puedes importar tu historial en formato [[CSV]].

Las alertas pueden avisarte sobre un gran movimiento de precios. Su número está deliberadamente limitado cada semana: la aplicación favorece el largo plazo sobre los movimientos del día.

La aplicación también mira cómo se usan las criptomonedas en la vida real. Su pestaña "Noticias" sigue el crecimiento de su adopción por las tiendas, basada en datos de [[OSM|OpenStreetMap]], que también alimenta [nuestro mapa](<%= maps_path %>). Otra pestaña compara las formas de almacenar una frase semilla, desde el papel hasta las placas de metal.

## De dónde vienen los precios

Por defecto, la aplicación contacta a un solo servicio: la [[API]] de nuestro servicio <%= article_link_to(Project, "libremonero") %>, que no requiere ni cuenta ni clave y no guarda registro de direcciones [[IP]].

Existen otras fuentes, como CoinGecko, para las monedas que LibreMonero no ofrece o cuando deja de responder. Nunca se usan sin tu consentimiento, porque estos servicios ven tu dirección IP y las monedas que pides.

En el primer inicio, la aplicación pregunta cómo quieres conectarte, y no envía nada antes de que respondas. El modo automático, el que recomendamos, pasa por [[Tor]] cuando es posible, y se conecta normalmente de lo contrario. El modo directo no intenta Tor. El modo "Solo Tor" es el más estricto: si Tor no está disponible, no se muestra ningún precio, en lugar de revelar tu dirección.

## Instalando la app

En una computadora, no hay nada que instalar: abre la [app web](https://libremonero.com/portfolio/web/) en tu navegador habitual o en Tor Browser. Algunos navegadores también ofrecen instalarla o agregarla a la pantalla de inicio. Luego se inicia como software ordinaria, y se abre incluso sin conexión.

En Android, una aplicación dedicada agrega notificaciones en segundo plano. Recomendamos instalarla desde la [página oficial](https://libremonero.com/portfolio) con Obtainium, que se encarga de las actualizaciones, pero también puedes descargar el archivo [[APK]] directamente. La app prescinde de los servicios de Google, por lo que funciona en los teléfonos descritos en el artículo <%= article_link_to(Blog, "grapheneos-private-phone") %>.

Finalmente, los más autosuficientes pueden [[Self-hosting|alojar la versión web ellos mismos]]: cabe en una simple carpeta de archivos, sin base de datos.

## Empezando con buen pie

Antes de ingresar tu primera transacción, establece un código de bloqueo y activa el cifrado en la configuración. Ambos son opcionales, pero sin ellos, cualquiera que use tu dispositivo puede abrir la aplicación y leer tus montos. Remembera bien este código: nadie puede restablecerlo por ti, y sin él, tus datos cifrados se pierden.

Luego ingresa tus compras, con la fecha, la cantidad y el precio pagado por cada una. Si tienes muchas, comienza con las más grandes, y completa el resto con el tiempo.

Termina con una copia de seguridad cifrada, exportada desde la configuración y almacenada en algún lugar distinto del mismo dispositivo.

> [!TIP]
> Haz una nueva copia de seguridad después de cada lote de transacciones. Como nada se almacena en línea, un teléfono perdido o un navegador cuyos datos se borran se lleva todo tu historial con él.

## Software que puedes verificar

Prometer respetar la privacidad no cuesta nada; aún tiene que ser verificable. El [código fuente](https://gitlab.com/bank_exit/open_crypto_portfolio) de Open Crypto Portfolio es público, bajo la licencia de código abierto AGPL-3.0, y cada versión se publica con su [[Hash|hash]]. Solo compáralo con el hash del archivo que descargaste para saber si ha sido modificado. La sección de ayuda de la aplicación también muestra este hash, pero es mejor calcularlo tú mismo: una copia modificada podría mostrar cualquier cosa.

La aplicación es gratuita, sin anuncios ni compras dentro de la aplicación, y vive de donaciones en Monero. El servicio de precios se financia con los comercios que usan LibreMonero para aceptar pagos.

## Lo que tienes que aceptar a cambio

Esta discreción toma un poco más de trabajo. La aplicación no se conecta ni a tus wallets ni a los exchanges: aparte de la importación CSV, eres tú quien debe registrar cada operación. Tampoco sincroniza tus dispositivos entre sí. Para encontrar tu seguimiento en tu teléfono, tienes que exportar una copia de seguridad desde la computadora, luego importarla.

Ese es el precio de una herramienta que no sabe nada sobre ti.

## Ir más lejos

La forma más fácil es probarla: [abre la app](https://libremonero.com/portfolio/web/), agrega una transacción y ve si la herramienta te conviene. Las ideas, informes de errores y contribuciones son bienvenidos en GitLab.

Y si quieres aplicar la misma lógica al resto de tu vida digital, el artículo <%= article_link_to(Blog, "degafamisation") %> revisa las alternativas a los servicios de los gigantes de la web.

## Enlaces útiles

- [Página oficial de Open Crypto Portfolio](https://libremonero.com/portfolio)
- [App web](https://libremonero.com/portfolio/web/)
- [Código fuente](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [Lista de los servidores contactados por la app](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md) (en francés)
- Seguimiento y cuentas: [Ayuda de CoinGecko](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [Guía de CoinMarketCap](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Políticas de privacidad comparadas: [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
