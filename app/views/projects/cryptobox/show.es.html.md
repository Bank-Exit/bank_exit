Para recibir una donación o un pago en criptomoneda, todo lo que necesitas es una dirección. Aún tienes que mostrarla: casi cien caracteres pegados al final de una página no inspiran confianza, y nadie los escribirá a mano. [CryptoBox](https://monero-map.org/crypto_box), nuestra herramienta gratuita, convierte esa dirección en un banner limpio con un código QR, para pegar en el escaparate de una tienda o colocar en un sitio web. Este artículo muestra cómo crear el tuyo y usarlo.

<p class="text-center"><%= link_to "Crear mi banner", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Sticker o banner de donación

CryptoBox hace dos tipos de visuales. El primero es un sticker para comercios, para poner en la puerta o junto a la caja, para que los clientes sepan que pueden pagar de esta manera. El segundo es un banner de donación, para una asociación, un creador o un proyecto de software libre.

En ambos casos, eliges entre Monero, Bitcoin y [[G1|June]]. Cada banner cubre una sola moneda. Si aceptas varias, crea una para cada una.

[![Tres stickers de CryptoBox para Monero, Bitcoin y June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Creando el tuyo

Selecciona la moneda, luego pega tu dirección de recepción. La encontrarás en tu [[Wallet|wallet]], en la pantalla usada para recibir un pago. Si aún no tienes una, comienza con el tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Luego puedes agregar un nombre o apodo, junto con una dirección de sitio web o un correo electrónico de contacto. El banner aparece con su código QR, y puedes imprimirlo o guardarlo como imagen.

> [!TIP]
> Antes de imprimir, escanea el código con otro teléfono y envíate una cantidad tiny. Un error en la dirección es fácil de corregir en pantalla, mucho menos en cincuenta stickers.

## Mostrándolo en un sitio web

Para un sitio web, CryptoBox proporciona código HTML para copiar y pegar, junto con la imagen. Una versión más simple contiene solo la imagen y la dirección. Una vez en su lugar, el banner ya no depende de CryptoBox: si la herramienta desapareciera, la tuya seguiría funcionando.

El dinero va directamente a tu wallet. CryptoBox no recaude nada y no toma ninguna tarifa, ya que todo lo que hace es maquetar tu dirección.

## Una dirección que todos pueden ver

Cualquiera puede leer una dirección mostrada en público, y las tres monedas no se comportan de la misma manera. Con Bitcoin y June, las transacciones se pueden rastrear: quien conozca la dirección puede buscar los montos recibidos. Con Monero, esa información permanece ilegible. Si prefieres no revelar tu total de donaciones, elige Monero.

## Usando la herramienta sin conexión

El [código fuente](https://github.com/Bank-Exit/Crypto_Box_sticker) es público, bajo la licencia libre AGPL-3.0. Puedes descargar el archivo, descomprimirlo y abrir el archivo `index.html` en tu navegador: CryptoBox entonces funciona desde tu propia computadora.

## Lo que no hace

CryptoBox muestra una dirección, nada más. No calcula un monto, no te dice cuándo llega un pago y no puede decir qué cliente pagó. Para una tienda en línea, ese seguimiento es el trabajo de <%= article_link_to(Project, "libremonero") %>. Para una tienda física, el tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presenta las herramientas para aceptar pagos.

Por ahora, la interfaz solo está disponible en francés. Planeamos traducirla al inglés.

## Enlaces útiles

- [CryptoBox](https://monero-map.org/crypto_box)
- [Código fuente](https://github.com/Bank-Exit/Crypto_Box_sticker)
