Esta formación de hora y media, grabada por el colectivo en enero de 2024, comienza con una evaluación económica y termina con acciones concretas. Explica por qué preparar soluciones de respaldo al sistema bancario, compara los medios de intercambio disponibles, luego muestra paso a paso cómo crear una wallet de Bitcoin y una wallet de Monero, financiarla, pagar con ellas y asegurarlas. Este resumen sigue sus pasos principales, en el orden del video.

> [!CAUTION]
> Esta formación presenta el análisis y las decisiones del colectivo. No constituye asesoría financiera ni de inversión.

<%= video_embed(
url: "https://www.youtube.com/embed/hESmJ9Amq7w",
title: "Taller de formación Bitcoin Monero - Colectivo Bank-Exit",
created_at: "2024-01-30"
) %>

{{toc}}

## El contexto económico

Los oradores comienzan con una evaluación que consideran preocupante: alta deuda pública, una industria debilitada que hace que el país dependa de otros, y un riesgo de inflación que erosionararía el poder adquisitivo. Agregan la posible fragilidad del sistema bancario.

El desarrollo de las [[CBDC|monedas digitales de banco central]], como el proyecto de euro digital, atrae gran parte de sus críticas. Una moneda completamente digital emitida por una institución central haría que cada pago fuera rastreable, eliminaría el anonimato que el efectivo aún permite y aumentaría la dependencia de los ciudadanos de las instituciones que la controlan.

## Qué hace un buen medio de intercambio

Para comparar las alternativas, el colectivo establece seis criterios. Un buen medio de intercambio no debería ser una nueva moneda oficial, sino permanecer descentralizado y controlado por sus usuarios, sin que nadie pueda censurarlo. También debería ser simple y rápido de usar todos los días, y capaz de funcionar a escala.

## Efectivo, metales preciosos y monedas locales

El efectivo sigue siendo la solución más simple: es anónimo y utilizable inmediatamente. Pero su uso disminuye año tras año, y no se puede usar para pagar a distancia.

El oro y la plata se han probado como reserva de valor durante siglos. Sin embargo, son imprácticos para las compras cotidianas, y tanto transportarlos como almacenarlos son un problema.

El trueque y las monedas locales crean lazos entre las personas de un área. Sin embargo, a menudo se gestionan de forma centralizada y les cuesta crecer más allá de la escala local.

## Bitcoin, una reserva de valor digital

Bitcoin cumple muchos de los criterios. Se basa en una [[Blockchain|cadena de bloques]] pública, que puede imaginarse como un gran libro de cuentas compartido entre miles de computadoras: cada transacción agrega una línea, copiada en todas partes. Ninguna autoridad central la controla, funciona de día y de noche, resiste la censura, y su código limita el número de bitcoins que existiran.

Su principal límite es su transparencia: todas las transacciones son públicamente visibles. El colectivo por lo tanto lo ve mainly como una reserva de valor, menos adecuada para los pagos privados cotidianos.

## Monero, la moneda de los pagos privados

Monero fue diseñado para la privacidad: el remitente, el destinatario y el monto de cada transacción están ocultos. En la visión del colectivo, esto lo convierte en el medio de intercambio más adecuado para los pagos cotidianos.

| Bitcoin                  | Monero                  |
| ------------------------ | ----------------------- |
| Más bien una reserva de valor  | Más bien un medio de comercio |
| Transacciones visibles     | Transacciones privadas    |
| Más conocido             | Más orientado a la privacidad   |

## Crea tus wallets

La formación usa dos aplicaciones. Para Bitcoin, [Relai](https://relai.app): la instalas, creas una wallet, eliges un código PIN diferente al de tu teléfono, luego haces una copia de seguridad de las palabras de recuperación. Para Monero, [Cake Wallet](https://cakewallet.com) sigue los mismos pasos, con una [[Seed|frase de recuperación]] de 25 palabras; el tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> las detalla.

Estas palabras de recuperación dan acceso a los fondos: nunca deben compartirse ni enviarse por correo electrónico, y se guardan fuera de línea, en papel o en una placa de metal grabada.

## Compra, recibe y envía

Bitcoin se puede comprar con tarjeta o transferencia bancaria. El consejo dado es comenzar con montos pequeños y hacer algunas pruebas antes de aumentarlos. Para Monero, la formación presenta un servicio intermediario como [DFX](https://dfx.swiss), que envía los fondos directamente a tu propia wallet: una vez que están allí, solo el poseedor de las palabras de recuperación las controla.

Recibir un pago funciona de la misma manera en ambas aplicaciones: toca **Recibir**, luego copia la dirección o muestra el código QR a la persona que paga. Para enviar, toca **Enviar**, escanea el código QR del destinatario o pega su dirección, elige el monto y confirma. Con Monero, el pago es rápido, barato y privado.

## Haz crecer una red de comercios

Tener criptomonedas solo tiene sentido si puedes usarlas. La formación por lo tanto invita a todos a desarrollar, a su alrededor, negocios que las acepten. El enfoque es simple: pregunta "¿Aceptan Bitcoin?". Ante una negativa tajante, no hay punto en insistir; ante la curiosidad, explica simplemente; y si el interés es real, muestra una aplicación.

Hasta que esta red crezca, servicios como [Bitrefill](https://www.bitrefill.com) te permiten comprar tarjetas de regalo de tiendas convencionales con tus criptomonedas, utilizables en línea.

## Buenas prácticas de seguridad

Tan pronto como los montos se vuelvan significativos, es mejor separar los usos: guarda una pequeña cantidad en tu teléfono cotidiano, como en una cartera, y el resto en un dispositivo separado. Las palabras de recuperación se guardan en papel o metal, en varias copias conservadas en lugares seguros, y evitas llevar todos tus ahorros contigo.

## En resumen

La estrategia presentada descansa en cinco pilares: mantener una reserva de efectivo, usar Bitcoin como reserva de valor digital, pagar en Monero para proteger tu privacidad, desarrollar el comercio local y poseer tus propias claves. El objetivo no es solo poseer criptomonedas, sino aprender a vivir con herramientas financieras más autónomas.
