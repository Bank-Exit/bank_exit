Una asociación tiene que elegir su próximo proyecto, los propietarios de un edificio están dividido entre dos presupuestos, un equipo quiere fijar la fecha de su próxima reunión. La gente a menudo termina votando a mano alzada, delante de todos, o con una encuesta en línea sin saber qué registra. Con [Vox Populi](https://vote.libre-market.com), la herramienta de votación de Bank-Exit, puedes organizar una votación anónima en la que todos participan desde su teléfono, sin crear una cuenta. Este artículo cubre cómo funciona, qué garantiza y cuándo una urna de cartón sigue siendo la mejor opción.

<p class="text-center"><%= link_to "Abrir Vox Populi", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## En la sala o a distancia

En una reunión, el organizador proyecta la pregunta en una pantalla. Los participantes escanean un código QR, votan en su teléfono, y los resultados aparecen en vivo. No hay aplicación que instalar.

A distancia, un enlace es suficiente. Todos votan cuando pueden, hasta que se cierra la votación. Esto funciona bien para asuntos cotidianos, cuando reunir a todos sería demasiado.

Lo diseñamos para asociaciones, edificios en copropiedad, consejos locales, cooperativas, sindicatos y escuelas, pero nada te impide usarlo para elegir un restaurante.

<%= image_tag @record.figure, alt: "Una tableta muestra los resultados en vivo de una votación, junto a los teléfonos de dos participantes" %>

## Organizando una votación

Solo el organizador necesita una cuenta. Un apodo, una dirección de correo electrónico y una contraseña son suficientes. Escribe la pregunta, elige el método de votación, luego comparte el enlace o el código QR. Para controlar quién participa, puede repartir códigos de invitación que solo funcionan una vez.

Cuando la votación se cierra, Vox Populi produce un informe junto con su [[Hash|huella digital]]. Si alguien cambia el documento más tarde, la huella digital ya no coincide.

## Eligiendo la forma correcta de votar

Cómo se cuentan los votos a veces cambia el resultado. Vox Populi por lo tanto ofrece cuatro métodos:

- La **votación por mayoría** es la más conocida: una persona, una elección.
- La **votación por aprobación** te permite marcar cada opción que te convenga. Es útil para acordar una fecha.
- El **juicio mayoritario** significa dar una calificación a cada propuesta.
- La **votación por puntaje** significa dar puntos a cada propuesta.

Los últimos dos ayudan a encontrar la propuesta que más le convenga a la mayoría cuando las opiniones están divididas.

En todos los casos, los votos en blanco se cuentan por separado.

## Cómo se protege el anonimato

Una votación en línea tiene que resolver una contradicción: verificar que tienes derecho a votar, sin saber cómo votaste. Vox Populi usa firmas ciegas para hacer esto. Imagina un sobre forrado con papel carbónico: se sella sin abrirse, y el sello se imprime a través del papel en la boleta. El servidor valida tu boleta de la misma manera, sin poder vincularla a ti. La técnica sigue un estándar público, [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Tampoco registramos direcciones [[IP]], y el sitio no usa rastreadores.

## Código abierto

El [código fuente](https://gitlab.com/bank_exit/vox-populi) es público, bajo la licencia libre AGPL-3.0. Una organización que no quiere depender de nadie puede [[Self-hosting|instalar Vox Populi en su propio servidor]].

El servicio es gratuito y se financia con donaciones en criptomoneda. Sin embargo, el número de plazas disponibles es limitado.

## Lo que saber antes de usarlo

Vox Populi todavía es una versión de prueba. En una votación abierta a cualquiera con el enlace, nada garantiza aún que una persona vote solo una vez. Si esto te importa, usa los códigos de invitación. Un registro público de boletas, que permitiría a cualquiera recontar los votos, está planeado pero aún no disponible.

> [!WARNING]
> Para una decisión crucial, nosotros mismos recomendamos una urna física y un conteo a mano.

## Ir más lejos

La mejor manera de empezar es con una votación donde no haya nada en juego, como dónde tomar la próxima comida. Pronto verás si la herramienta se adapta a tu grupo, y tus comentarios nos ayudarán mientras el proyecto está en prueba.

## Enlaces útiles

- [Vox Populi](https://vote.libre-market.com)
- [Los principios del proyecto](https://vote.libre-market.com/principes)
- [¿Para quién es?](https://vote.libre-market.com/pour-qui)
- [Apoya el proyecto](https://vote.libre-market.com/soutenir)
- [Código fuente](https://gitlab.com/bank_exit/vox-populi)
