Dar un poco de Monero, Bitcoin o June a alguien que no tiene wallet pronto se convierte en una lección de informática. Nuestro [generador de cheques](https://monero-map.org/cheque) sortea el problema: imprimes un cheque de papel, lo deslizas en un sobre, y la persona lo cobra cuando esté lista, escaneando un código QR. Este artículo explica cómo preparar uno, cómo cobrarlo y qué precauciones tomar.

<p class="text-center"><%= link_to "Crear un cheque", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Una wallet impresa en papel

La palabra "cheque" describe bien el objeto, pero no cómo funciona. Un cheque bancario es una promesa: el banco tomará el dinero de tu cuenta más tarde. Aquí, el dinero ya está allí. Cada cheque es una [[Wallet|wallet]] completamente nueva (Monero, Bitcoin o June), a la que envías el monto antes de regalarlo.

El código QR impreso a la derecha contiene la [[Seed|frase de recuperación]] de esta wallet. Las palabras también están escritas underneath, por si el código se vuelve ilegible. A la izquierda están el monto, la fecha de creación y una línea "usado el" para completar. El texto del cheque está en francés.

<figure>
  <%= image_tag @record.figure, alt: "Tres cheques de papel en una mesa: Monero, Bitcoin y June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Ilustración con códigos de prueba.
  </figcaption>
</figure>

## Preparando un cheque

En la página del generador, elige un diseño: Francia, Suiza, Armenia, Estados Unidos y México cada uno tiene el suyo, y Francia tiene varias versiones regionales. Luego elige la moneda (Monero, Bitcoin o June) e ingresa el monto, en esa moneda o en euros. La conversión usa el tipo de cambio actual.

Haz clic en "Générer les chèques", luego envía el monto desde tu propia wallet. Para practicar sin gastar nada, puedes crear cheques de prueba vacíos. Solo queda imprimir la página en una hoja A4 ordinaria y recortarla.

Este video, en francés, muestra todo el proceso:

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "CHEQUE CRIPTO MONERO - Acelerando la adopción, tangible y sin teléfono #MoneroCheque",
created_at: "2024-10-26"
) %>

## Cobrándolo

La persona que recibe el cheque instala una wallet para la moneda del cheque en su teléfono, luego restaura la wallet del cheque usando el código QR o las palabras impresas. El monto aparece una vez que la wallet se ha sincronizado.

Asesórale que mueva los fondos de inmediato a una wallet que ella misma haya creado. Mientras el dinero permanezca en la wallet del cheque, cualquiera que haya visto las palabras puede gastarlo. Para crear la suya propia: <%= article_link_to(Tutorial, "cakewallet-monero") %> (para Monero) y <%= article_link_to(Tutorial, "crash-course") %> (para Bitcoin).

> [!WARNING]
> Cuida un cheque como lo harías con un billete: quien lo tenga, o le haya tomado una foto, puede cobrarlo. Nunca lo publiques en línea ni lo envíes a través de una aplicación de mensajería.

## Cuándo usarlo

El cheque se adapta a montos pequeños y primeras veces: un cumpleaños, un taller de introducción, un agradecimiento a un voluntario. Hay algo que sostener, y la parte técnica puede esperar hasta mañana.

Para un pago cotidiano entre dos personas que ya tienen wallets, no agrega nada. Una transferencia directa es más rápida y segura.

## De dónde viene la idea

No inventamos el principio. Lo tomamos prestado de los G-chèques, los cheques de papel con códigos QR hechos por la comunidad de [[G1|June]], y lo adaptamos a Monero y Bitcoin.

Tampoco crea dinero ni billetes. El cheque simplemente lleva dinero que ya existe.

## Enlaces útiles

- [El generador de cheques](https://monero-map.org/cheque)
- [El video de demostración](https://www.youtube.com/watch?v=mK3AaPkwxSk)
