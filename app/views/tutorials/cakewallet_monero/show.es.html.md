Dejar tus criptomonedas en un exchange significa entregárselas a un tercero, que puede congelar tu cuenta, quebrar o transmitir tus datos. Este tutorial te muestra cómo recuperar el control con **Cake Wallet**, una [[Wallet|wallet no custodial]] libre y de código abierto: creas tu propia wallet de Monero, haces una copia de seguridad de tu [[Seed|frase de recuperación]], luego aprendes a recibir, enviar, comprar y gastar tus [[XMR]].

> [!IMPORTANT]
> Este tutorial sigue el video "Vivir sin banco" del colectivo. Reserva unos quince minutos, siguiendo los pasos en tu teléfono.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: 'Tutorial de 15 minutos "Vivir sin banco" - Cake Wallet y Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## ¿Por qué una wallet no custodial?

Una wallet no custodial es una wallet cuyas claves privadas sont mantenidas solo por ti. Nadie más puede congelar tus fondos ni pedirte que justifiques un pago: la aplicación simplemente firma, en tu teléfono, las transacciones que decides enviar. Ese es todo el punto del dicho "no tus claves, no tus monedas".

Esta libertad tiene un precio: la seguridad de tus fondos descansa en ti. No hay servicio de atención al cliente para restablecer una contraseña, por lo que hacer una copia de seguridad de tu frase de recuperación, descrita a continuación, es el paso más importante de este tutorial.

Se usan cuatro aplicaciones en el video:

| App         | Propósito                                             |
| ----------- | --------------------------------------------------- |
| Cake Wallet | Wallet de Monero y Bitcoin                           |
| Relai       | Compra de Bitcoin a una wallet no custodial            |
| BTC Map     | Mapa de negocios que aceptan Bitcoin                 |
| Bitrefill   | Tarjetas de regalo de tiendas convencionales, pagadas con crypto |

## Instala Cake Wallet

Descarga la aplicación desde el sitio web oficial, [cakewallet.com](https://cakewallet.com), que enlaza a las diversas fuentes de instalación. En Android, puedes elegir entre Google Play, F-Droid y el archivo APK descargado directamente: los últimos dos te evitan depender de la tienda de aplicaciones de Google. Cake Wallet también está disponible en iPhone y en escritorio.

> [!WARNING]
> Solo instala Cake Wallet desde los enlaces de su sitio web oficial. Las aplicaciones de wallet falsas aparecen regularmente en las tiendas de aplicaciones para robar los fondos de sus usuarios.

## Crea tu wallet de Monero

Cuando abres la aplicación, acepta los términos de uso, elige **Crear una nueva wallet**, luego establece un código PIN. Este código solo protege el acceso a la aplicación en tu teléfono: no puede restaurar la wallet. Elige uno que difiera del código de desbloqueo de tu teléfono, para que alguien que te vio escribirlo no pueda abrir tu wallet también.

Cake Wallet admite varias criptomonedas. Selecciona **Monero (XMR)**, nombra tu wallet, luego elige el formato de la frase de recuperación. El video usa el formato **Legacy de 25 palabras**, el más extendido entre las wallets de Monero.

## Haz una copia de seguridad de tu frase de recuperación

Cake Wallet luego muestra tu frase de recuperación de 25 palabras. Estas palabras son tu wallet: te permiten restaurarla en un nuevo teléfono después de una pérdida, un robo o una avería. Por el contrario, cualquiera que las conozca puede vaciar tus fondos sin tocar jamais tu teléfono.

Cópialas a mano, en papel, en orden, y verifica cada palabra. Para montos grandes, una placa de metal grabada resiste mejor el fuego y el agua, y varias copias guardadas en lugares diferentes te protegen de un desastre.

> [!CAUTION]
> Nunca tomes una foto ni una captura de pantalla de tu frase de recuperación, nunca la almacenes en una nube o una aplicación de notas, y nunca se la des a nadie, ni siquiera a alguien que afirme ser el soporte de Cake Wallet.

## Muestra los montos en euros

Por defecto, Cake Wallet puede mostrar el valor de tu saldo en dólares. Para cambiar a euros, abre la configuración, ve a **Pantalla** y selecciona **EUR** como moneda.

## Recibe Monero

Para recibir un pago, toca **Recibir**: la aplicación muestra tu dirección de Monero como texto y como código QR. Ambos representan la misma dirección; da cualquiera de las dos a la persona que te está pagando, copiando la dirección o dejándola escanear el código QR.

El pago aparece en la aplicación shortly después de ser enviado, pero aún tiene que ser confirmado por la red de Monero. El saldo correspondiente permanece no disponible durante unos veinte minutos, mientras la transacción se incluye en varios bloques.

## Envía Monero

Para pagar, toca **Enviar**, luego ingresa la dirección del destinatario o, mejor, escanea su código QR: una dirección de Monero tiene casi cien caracteres, y un error de tipeo se comete fácilmente. Luego ingresa el monto, agrega una nota si lo deseas, y confirma.

Las tarifas de transacción de Monero son bajas, generalmente unos centavos. Cake Wallet te permite aumentar la prioridad de la transacción, y por lo tanto sus tarifas, si tienes prisa.

> [!TIP]
> Antes de enviar un pago, verifica que la aplicación esté sincronizada con la red. Una wallet que no está actualizada puede mostrar un saldo incorrecto o fallar al enviar la transacción.

## Compra Monero con euros

Cake Wallet te permite comprar Monero sin salir de la aplicación. Toca **Comprar**, elige uno de los proveedores ofrecidos y el monto que quieres, luego haz la transferencia bancaria solicitada. Tu dirección de Monero se completa automáticamente: los XMR llegan directamente a tu wallet.

Estos proveedores generalmente cobran entre 1 y 3% en tarifas, y pueden requerir verificación de identidad ([[KYC]]) dependiendo del monto. Si prefieres evitarla, el tutorial <%= article_link_to(Tutorial, "monero-nokyc") %> presenta otro método.

## Gasta tus Monero

La forma más simple de gastar tus XMR es pagar a un comercio que los acepte directamente. El [mapa de Bank-Exit](<%= maps_path %>) lista los negocios que aceptan Monero o Bitcoin, cerca de ti así como en línea.

Si ningún negocio está a tu alcance todavía, servicios como Bitrefill venden tarjetas de regalo y recargas para muchas tiendas convencionales, pagaderas en criptomonedas.

## Buenas prácticas de seguridad

Una vez que tu wallet esté configurada, algunas costumbres son suficientes para mantenerla segura: guarda tu frase de recuperación fuera de línea, verifica la dirección del destinatario antes de cada pago, y actualiza la aplicación regularmente. Conserva en tu teléfono solo lo que podrías permitirte perder, como el efectivo en un monedero, y nunca uses una wallet cuyas claves no posees.

Ahora tienes una wallet personal de Monero, con la que puedes recibir, enviar, comprar y gastar XMR sin depender de ningún intermediario. La soberanía financiera comienza ahí: con el control de tus propias claves.
