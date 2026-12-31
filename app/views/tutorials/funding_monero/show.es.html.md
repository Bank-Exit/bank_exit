Las plataformas de crowdfunding como Leetchi o GoFundMe pertenecen a empresas privadas. Pueden suspender una colecta que no les gusta, exigir documentos de respaldo o bloquear el acceso a los fondos, y ya lo han hecho por causas perfectamente legales. Una colecta en Monero evita este riesgo: las donaciones van directamente a tu wallet, sin ningún intermediario financiero capaz de retenerlas. Este tutorial te muestra cómo crear una con **Kuno**, una plataforma dedicada de código abierto.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "¡Crea una colecta IMPARABLE en 10 minutos con Monero y KUNO!",
created_at: "2024-08-07"
) %>

{{toc}}

## ¿Por qué una colecta en Monero?

Con una colecta en Monero, cada donación es una transacción enviada directamente a tu dirección. Una vez confirmada, no puede ser revertida ni bloqueada, y ninguna empresa guarda el dinero en tu nombre. Kuno solo presenta el proyecto y muestra las donaciones recibidas: si el sitio web se cayera, los fondos ya recaudados permanecerían en tu wallet, y tus partidarios podrían seguir enviando donaciones a la misma dirección.

Además de esta resistencia a la censura, Monero mantiene sus transacciones privadas. Los donantes permanecen anónimos, pero puedes probar los montos recibidos y sus fechas, lo que te permite rendir cuentas sin exponer a nadie.

## Descubre Kuno

[Kuno](https://kuno.anne.media) aloja todo tipo de colectas: documentales, proyectos artísticos, iniciativas ciudadanos, ayuda humanitaria, traducciones o proyectos comunitarios. Cada página presenta el proyecto y su organizador, el objetivo de financiación, la dirección de recepción de Monero con su código QR, y el historial de donaciones. Para contribuir, un donante solo tiene que escanear el código QR o copiar la dirección desde su propia wallet.

La primera colecta del colectivo, creada para apoyar a los agricultores, es un buen ejemplo. Recaudó más de 5.65 [[XMR]] de unos treinta contribuyentes, varios cientos de euros en ese momento. Su página detalla cómo se pretende usar los fondos, con fotos, y cualquiera puede seguir el historial de donaciones allí.

## Prepara tu wallet de Monero

Kuno necesita dos piezas de información de tu wallet: tu dirección primaria, para recibir las donaciones, y tu clave de vista privada, para mostrarlas. Si aún no tienes una wallet, primero sigue el tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>. Idealmente, crea una wallet dedicada a la colecta, separada de la que usas todos los días.

### Obtén tu dirección primaria

En Cake Wallet, toca **Recibir** en la pantalla principal y copia tu dirección. Asegúrate de que sea la dirección primaria, que comienza con `4`, y no una subdirección, que comienza con `8`: Kuno solo puede rastrear donaciones con la dirección primaria.

### Obtén tu clave de vista privada

La clave de vista privada te permite ver los pagos recibidos por una wallet, pero no gastarlos. Es lo que permite a Kuno detectar donaciones y calcular el monto recaudado, sin poder tocar jamais tus fondos.

Para mostrarla en Cake Wallet, abre la configuración, ve a **Seguridad y copia de seguridad**, elige **Mostrar semilla y claves** e ingresa tu código PIN. Desplázate hacia abajo hasta la línea `Secret view key` y copia solo esta clave.

> [!CAUTION]
> Nunca compartas tu [[Seed|frase de recuperación]] ni tu clave de gasto privada (`Secret spend key`), con Kuno ni con nadie más: dan acceso completo a tus fondos.

## Crea la colecta

Ve a [Kuno](https://kuno.anne.media) y haz clic en **Iniciar un Kuno**. Comienza con el título, luego la descripción, que te ganó la mayor parte de la confianza de los donantes. Explica quién eres, por qué lanzas esta colecta, cómo se usará el dinero y qué esperas lograr. También di cómo contactarte o verificar tu identidad, por ejemplo vinculando a tu sitio web o redes sociales si ya tienes una comunidad. Las imágenes, etiquetas y enlaces de contacto completan la página.

Luego establece el objetivo, en Monero. Un monto realista es mejor: una primera colecta que alcanza su objetivo tranquiliza a los contribuyentes y da impulso a las siguientes.

Finalmente, ingresa tu dirección de Monero, tu clave de vista privada y una contraseña. La dirección de correo electrónico es opcional, pero te permitirá editar la colecta más tarde y recibir una notificación por cada donación. Haz clic en **Iniciar**: tu colecta está en línea.

## Recibe y sigue las donaciones

Tu página ahora muestra el código QR, la dirección, el objetivo y el progreso de la colecta. Para donar, tus partidarios abren su wallet de Monero, escanean el código QR, eligen un monto y envían la transacción. Gracias a la clave de vista privada, cada donación aparece automáticamente en la colecta.

Kuno, sin embargo, solo ve los pagos entrantes: lo que gastas de esta wallet permanece privado. Si quieres informar sobre cómo se usan los fondos, publica actualizaciones sobre el proyecto en la descripción tú mismo.

## Buenas prácticas

Una colecta exitosa se basa en la confianza. Mantén tu frase de recuperación fuera de línea, usa una wallet dedicada a la colecta, explica claramente cómo se usarán los fondos y da a los contribuyentes formas de verificar quién eres. Recuperas el control de cómo se financian tus proyectos, sin ningún intermediario capaz de detenerlos.
