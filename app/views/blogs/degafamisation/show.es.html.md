Nuestros correos electrónicos, fotos, documentos, viajes y conversaciones pasan mostly por un puñado de empresas estadounidenses, los [[GAFAM]]. Sus servicios son convenientes y a menudo gratuitos, pero esta comodidad tiene un precio: nuestros datos alimentan su modelo de negocio, nuestros hábitos dependen de sus términos, y una cuenta puede cerrarse de la noche a la mañana, sin recurso. El colectivo anima a las personas a salir de los bancos para recuperar el control de su dinero; la misma lógica se aplica a la vida digital. DesGAFAMizar significa reemplazar estos servicios, uno por uno, con alternativas que respetan tu privacidad y te dejan a cargo de tus herramientas.

{{toc}}

## Por qué recuperar el control

El primer problema es la **privacidad**. Un servicio gratuito generalmente gana su dinero explotando los datos de sus usuarios: contenido de correo electrónico analizado, historial de navegación, ubicación, libreta de direcciones. Esta información se usa para dirigir publicidad, pero también puede entregarse a las autoridades. En Estados Unidos, el Cloud Act permite al gobierno exigir a una empresa estadounidense los datos que aloja, incluso en servidores ubicados en Europa.

El segundo es la **dependencia**. Cuando todos tus archivos, tus contactos y tu acceso a otros servicios dependen de una sola cuenta, su suspensión es suficiente para cortarte de una gran parte de tu vida. Los términos de uso pueden cambiar, un servicio puede volverse de pago o desaparecer, y no tienes voz en ello.

El tercero es colectivo: **soberanía**. Un país, una empresa o una asociación cuyas herramientas dependen de unas pocas firmas extranjeras no controla ni la disponibilidad de esas herramientas ni el destino de sus datos. Elegir [[FOSS|software libre]] y proveedores de alojamiento independientes ayuda a construir un mundo digital más diverso y resiliente.

## Software libre, código abierto, gratuito: qué los diferencia

Estas palabras aparecen constantemente al buscar una alternativa, y a menudo se confunden. En inglés, "free" solo es ambiguo: puede significar libertad o precio.

El **software libre** garantiza cuatro libertades a sus usuarios: usarlo para cualquier propósito, estudiar su código, modificarlo y redistribuirlo, incluso para ganar dinero con ello. Estas libertades impiden que un editor te encierre: si el proyecto cambia de rumbo, otros pueden tomar su código y continuarlo. Firefox, LibreOffice o Signal son software libre.

El **código abierto** se refiere en la práctica al mismo software, bajo las mismas licencias. El término destaca un método de desarrollo abierto, donde "software libre" pone el énfasis en la libertad de los usuarios. Sin embargo, a menudo se usa mal: el código que simplemente se publica no es de código abierto si su licencia prohíbe reutilizarlo.

**Gratuito** solo habla del precio. Chrome, Gmail o WhatsApp no cuestan nada pero son cerrados: no hay forma de verificar lo que hacen con tus datos, que es precisamente cómo pagas por ellos. Por el contrario, el software libre puede ser de pago u ofrecer un plan de pago, como Bitwarden o Proton.

**No comercial** describe una licencia que hace que el código sea legible y modificable, pero prohíbe el uso comercial sin el consentimiento del editor. El software entonces no es ni software libre ni de código abierto, ya que falta una de las libertades: este es el caso de [Anytype](https://anytype.io), una aplicación cifrada para notas personales y bases de datos.

| Tipo | <div class="text-center">Usar para cualquier propósito</div> | <div class="text-center">Estudiar el código</div> | <div class="text-center">Modificar</div> | <div class="text-center">Redistribuir</div> | Precio | Ejemplos |
| --- | --- | --- | --- | --- | --- | --- |
| Software libre | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | Gratis o de pago | Firefox, LibreOffice, Signal |
| Código abierto | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | Gratis o de pago | Brave, Bitwarden, Proton Mail |
| No comercial | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> sin uso comercial</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí,</span> sin fines de lucro</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sí,</span> sin fines de lucro</div> | Gratis o de pago | Anytype |
| Propietario gratuito | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> en los términos del editor</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | Gratis | Chrome, WhatsApp, Gmail |

## Las alternativas, de la más simple a la más avanzada

No hay necesidad de cambiarlo todo en un fin de semana: una transición demasiado abrupta se desanima rápidamente. Las alternativas a continuación están clasificadas de la más simple a la más avanzada, y para cada uso, la más accesible viene primero. Los primeros pasos toman unos minutos, sin perder nada; los últimos toman algo de tiempo y habilidad técnica.

| Dificultad                                                 | Servicio GAFAM                  | Alternativas                                 |
| ---------------------------------------------------------- | ------------------------------ | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Search                  | DuckDuckGo, Startpage, SearXNG               |
| <span class="badge badge-soft badge-success">Fácil</span>   | Chrome, Edge, Safari           | Brave, Firefox, LibreWolf, Tor Browser       |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Translate               | Traducción de Firefox, LibreTranslate          |
| <span class="badge badge-soft badge-success">Fácil</span>   | WhatsApp, Messenger            | Signal, Session, Matrix                      |
| <span class="badge badge-soft badge-success">Fácil</span>   | Facebook, X, Instagram         | Mastodon, Nostr                              |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Maps, YouTube           | CoMaps, OsmAnd, NewPipe, FreeTube            |
| <span class="badge badge-soft badge-warning">Medio</span> | Gmail, Outlook                 | Proton Mail, Tuta                            |
| <span class="badge badge-soft badge-warning">Medio</span> | Una dirección de correo en todas partes   | Alias de Proton o Tuta, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Medio</span> | El gestor de Google o Apple    | Bitwarden, KeePassXC                         |
| <span class="badge badge-soft badge-warning">Medio</span> | Google Drive, OneDrive, iCloud | Proton Drive, Nextcloud                      |
| <span class="badge badge-soft badge-warning">Medio</span> | Google Docs, Microsoft 365     | CryptPad, OnlyOffice, LibreOffice            |
| <span class="badge badge-soft badge-warning">Medio</span> | ChatGPT, Gemini, Copilot       | LM Studio, Ollama, con Mistral o Qwen      |
| <span class="badge badge-soft badge-error">Avanzado</span> | El Android de Google, iOS          | /e/OS, GrapheneOS, LineageOS                 |
| <span class="badge badge-soft badge-error">Avanzado</span> | Windows, macOS                 | Linux Mint, Ubuntu, Fedora, Omarchy          |
| <span class="badge badge-soft badge-error">Avanzado</span> | La nube de los GAFAM                    | Nextcloud, Immich, Vaultwarden               |

### El motor de búsqueda

<span class="badge badge-soft badge-success">Fácil</span>

Este es el cambio más simple: una configuración en tu navegador. Google registra cada una de tus búsquedas y las usa para perfilarte. [DuckDuckGo](https://duckduckgo.com) no guarda tu historial y funciona igual que Google. [Startpage](https://www.startpage.com) muestra resultados de Google sin transmitir tu identidad, y Brave Search se basa en su propio índice. Los más curiosos pueden probar SearXNG, un metabuscador libre que incluso puedes alojar tú mismo.

### El navegador web

<span class="badge badge-soft badge-success">Fácil</span>

El navegador ve todo lo que haces en línea: los sitios web visitados, los formularios completados, las contraseñas escritas. Sin embargo, Chrome está construido por la mayor empresa de publicidad del mundo, y Edge por Microsoft; ambos están vinculados a la cuenta de su editor.

Lo más simple es [Brave](https://brave.com): construido sobre la base libre de Chrome, mantiene su apariencia e importa tus marcadores, pero bloquea anuncios y rastreadores de fábrica. Puedes desactivar sus funciones de criptomoneda e inteligencia artificial si no las usas. [Firefox](https://www.mozilla.org/firefox/) es el principal navegador libre que no depende del motor de Google; necesita un poco de configuración, como activar la protección mejorada contra seguimiento y agregar la extensión uBlock Origin. [LibreWolf](https://librewolf.net) es una versión de él ya configurada para la privacidad. Finalmente, el navegador [[Tor]] enruta tu conexión a través de varios relés para ocultar tu dirección IP; más lento, es mejor reservarlo para usos que requieren anonimato.

Firefox y LibreWolf también traducen páginas directamente en tu computadora, sin enviarlas a un servidor. Para un texto, [LibreTranslate](https://libretranslate.com) reemplaza a Google Translate: este traductor de software libre puede usarse en línea o autoalojarse.

### Conversaciones y redes sociales

<span class="badge badge-soft badge-success">Fácil</span>

WhatsApp cifra el contenido de los mensajes, pero Meta recopila los metadatos: quién habla con quién, cuándo y con qué frecuencia. Signal es la alternativa más fácil de adoptar: funciona como WhatsApp, con tu número de teléfono. [Session](<%= tutorial_path("session-messaging") %>) va más allá al ni siquiera pedir un número, y Matrix se adapta a grandes grupos, o a un colectivo que quiere su propio servidor. Los tres son [[E2EE|cifrado de extremo a extremo]].

Una aplicación de mensajería solo es útil si tus amigos y familia la usan: sugiéreles que instalen la misma aplicación y ayúdales a dar el paso.

Para publicar y seguir noticias, Mastodon se parece a X y funciona con una cuenta simple. [[Nostr]] requiere gestionar una clave privada, pero ninguna plataforma puede eliminar tu cuenta allí. El artículo sobre el [taller #KipInTouche](<%= blog_path("workshop-kipintouche") %>) compara estas herramientas en detalle.

### Mapas y video

<span class="badge badge-soft badge-success">Fácil</span>

Solo hay que instalar una aplicación. Los mapas libres de [[OSM|OpenStreetMap]] a menudo son más detallados que los de Google, especialmente para caminos y tiendas locales. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), muy simple, y OsmAnd, más completo, los usan sin conexión, sin ubicarte en nombre de un tercero.

Para ver YouTube sin cuenta ni seguimiento, NewPipe en Android y FreeTube en la computadora actúan como clientes. PeerTube, una plataforma de video federada que cualquiera puede alojar, también te permite publicar tus propios videos.

### Correo electrónico

<span class="badge badge-soft badge-warning">Medio</span>

Cambiar tu dirección de correo electrónico requiere un poco más de organización, ya que es lo que te permite recuperar las contraseñas de casi todas tus cuentas. [Proton Mail](https://proton.me/mail), con sede en Suiza, y [Tuta](https://tuta.com), con sede en Alemania, cifran tus mensajes y no leen su contenido. Ambos también ofrecen un calendario y contactos cifrados, que reemplazan a Google Calendar.

Para cambiar sin perder nada, conserva tu antigua dirección por un tiempo y reenvíala a la nueva, mientras actualizas tus cuentas y avisas a tus contactos.

Aprovecha la oportunidad para dejar de dar la misma dirección a todos. Usada en todas partes, permite que tus cuentas se crucen de un servicio a otro, y la más mínima filtración de datos se la entrega a los spammers. Un alias es una dirección sustituta que reenvía mensajes a tu bandeja de entrada real: creas uno por sitio web, y lo desactivas si comienza a recibir spam, sin tocar el resto. Lo más simple es usar los alias integrados en Proton o Tuta; servicios dedicados como [SimpleLogin](https://simplelogin.io), parte de Proton, o [addy.io](https://addy.io), que es de código abierto, los generan con un clic desde el navegador.

### Contraseñas

<span class="badge badge-soft badge-warning">Medio</span>

Confiar tus contraseñas al navegador de Google o al llavero de Apple profundiza tu dependencia de su cuenta. [Bitwarden](https://bitwarden.com), software libre, sincroniza tus contraseñas en todos tus dispositivos e importa las de Chrome con unos clics. [KeePassXC](https://keepassxc.org) almacena todo en un archivo cifrado que tú conservas; eres tú quien lo sincroniza y hace copias de seguridad.

### Almacenamiento y documentos

<span class="badge badge-soft badge-warning">Medio</span>

Mover tus archivos toma tiempo, especialmente si son muchos. Proton Drive es la opción más simple, cifrada de extremo a extremo, en la misma cuenta que Proton Mail. [Nextcloud](https://nextcloud.com) reemplaza a Google Drive, pero también al calendario, contactos y galería de fotos: abre una cuenta con un anfitrión de confianza o instálalo en tu propio servidor si te sientes cómodo con la parte técnica.

Para documentos, [CryptPad](https://cryptpad.org) permite que varias personas escriban textos y hojas de cálculo cifrados en línea, sin nada que instalar, muy al estilo de Google Docs. En la computadora, [OnlyOffice](https://www.onlyoffice.com), cercano a Microsoft Office, y [LibreOffice](https://www.libreoffice.org) lo reemplazan sin suscripción.

### Inteligencia artificial

<span class="badge badge-soft badge-warning">Medio</span>

Cada pregunta hecha a ChatGPT, Gemini o Copilot va a los servidores de su editor, junto con lo que revela sobre tu salud, tu trabajo o tus planes. La única forma de mantener estos intercambios para ti es ejecutar el modelo en tu propia máquina: nada sale de tu casa, e incluso el asistente funciona sin conexión.

Lo más simple es instalar [LM Studio](https://lmstudio.ai), que descarga un modelo y lo usa como ChatGPT, sin cuenta y sin línea de comandos. Los llamados modelos abiertos publican sus pesos, a menudo bajo una licencia libre, pero rara vez los datos utilizados para entrenarlos: los de Mistral, una empresa francesa, o Qwen, de Alibaba, más capaces pero discretos en temas sensibles para Beijing. Cuenta con una computadora reciente con al menos 16 GB de memoria; una buena tarjeta gráfica hace que las respuestas sean mucho más rápidas, y los modelos pequeños siguen siendo menos relevantes que los grandes servicios en línea.

Para acceder desde todos tus dispositivos, [Ollama](https://ollama.com) ejecuta el modelo en un servidor, en casa o en un [[VPS]], y [Open WebUI](https://openwebui.com) le da una interfaz web al estilo de ChatGPT. Sin tarjeta gráfica, sin embargo, un VPS solo puede manejar modelos pequeños, y los que la tienen son caros de alquilar.

### El teléfono

<span class="badge badge-soft badge-error">Avanzado</span>

El teléfono inteligente es el dispositivo que más sabe de nosotros. Un teléfono Android estándar envía constantemente datos a Google, y un iPhone te hace completamente dependiente de las decisiones de Apple, ya que solo él decide qué aplicaciones están permitidas. Cambiar el sistema de un teléfono es un paso más técnico: borra su contenido, y es mejor hacerlo en un dispositivo con copia de seguridad, o incluso de repuesto.

Lo más simple es comprar un teléfono vendido con [/e/OS](https://e.foundation), un Android de origen francés despojado de servicios de Google. [GrapheneOS](https://grapheneos.org), más seguro, se instala desde un simple navegador web, pero principalmente en teléfonos Pixel, lo que es algo irónico: una vez instalado, Google ya no tiene acceso a él. El artículo <%= article_link_to(Blog, "grapheneos-private-phone") %> detalla sus protecciones, la elección del teléfono y su instalación. [LineageOS](https://lineageos.org) funciona en muchos modelos, pero su instalación toma más pasos.

Las aplicaciones luego se instalan desde Aurora Store, que da acceso al catálogo de Play Store sin una cuenta de Google, o desde [F-Droid](https://f-droid.org), que solo ofrece software libre.

### La computadora

<span class="badge badge-soft badge-error">Avanzado</span>

Windows y macOS pueden dar paso a Linux. [Linux Mint](https://linuxmint.com), cuya interfaz recuerda a Windows, es la distribución más acogedora para principiantes; Ubuntu y Fedora son otras opciones comunes. Primero puedes probar Linux Mint desde una memoria USB, sin instalar nada. Para quienes se sienten cómodos con el teclado, [Omarchy](https://omarchy.org) ofrece un escritorio moderno, completamente configurado, impulsado por atajos en lugar del ratón. Linux también da una segunda vida a las computadoras que Windows considera demasiado viejas.

### El servidor doméstico

<span class="badge badge-soft badge-error">Avanzado</span>

Como último paso, puedes alojar tus propios servicios: tus archivos, tus fotos o tu asistente de IA entonces permanecen físicamente en casa. En una pequeña computadora dedicada, como un mini PC, puedes instalar aplicaciones como Nextcloud para archivos, Immich para fotos, Vaultwarden para contraseñas, Ollama y Open WebUI para IA, o un nodo [[Node|Bitcoin]].

Un servidor doméstico permanece encendido todo el tiempo y depende de tu conexión: planifica una copia de seguridad de tus datos en otro medio.

## Adoptar buena higiene digital

Cambiar de herramientas no es suficiente si sigues esparciendo tus datos por todas partes. Algunas costumbres, válidas cualquier sea el software que uses, reducen greatly los rastros que dejas: crear un alias de correo electrónico por sitio web, cerrar las cuentas que ya no usas, evitar servicios que requieren un documento de identidad, hacer que los paquetes se entreguen en un punto de recogida, o cortar el acceso de las aplicaciones al micrófono, la cámara y tu ubicación.

El artículo <%= article_link_to(Blog, "digital-hygiene") %> detalla estas costumbres y muestra por dónde empezar.

## Los límites a conocer

DesGAFAMizar requiere esfuerzo. Algunas alternativas están menos pulidas que los servicios de los GAFAM, y el autoalojamiento significa mantener tu servidor, hacer copias de seguridad y aplicar actualizaciones. Pasar por un anfitrión sin fines de lucro o un servicio de pago pero respetuoso es a menudo un buen compromiso. El costo es de hecho una buena señal: un servicio por el que pagas tiene menos razones para venderte.

El objetivo no es la pureza, sino la autonomía: cada servicio reemplazado reduce tu exposición y tu dependencia. Mantener una cuenta de Google para un uso específico, mientras has recuperado el control del resto, es mucho mejor que no cambiar nada.

## Ir más lejos

Salir de los GAFAM y salir de los bancos son parte del mismo movimiento: recuperar el control de las herramientas de las que dependemos todos los días. Para continuar, averigua cómo [comunicarte en privado con Session](<%= tutorial_path("session-messaging") %>), [empezar en Nostr](<%= tutorial_path("nostr-social-network") %>) o [usar una wallet de Monero](<%= tutorial_path("cakewallet-monero") %>).

## Enlaces útiles

- [Dégooglisons Internet, por Framasoft](https://degooglisons-internet.org) (en francés)
- [Privacy Guides, una comparación de herramientas que respetan la privacidad](https://www.privacyguides.org/en/)
- [AlternativeTo, para encontrar una alternativa a un software](https://alternativeto.net)
