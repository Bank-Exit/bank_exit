Los proyectos europeos de "Control de Chat" que permitirían a las instituciones leer mensajes privados, los controles de identidad anunciados en Francia para abrir una cuenta en redes sociales, la creciente presión sobre las plataformas: nuestras comunicaciones están cada vez más expuestas. En julio de 2026, el taller #KipInTouche presentó herramientas libres para recuperar el control de ellas, ya sean conversaciones privadas, grupos o publicaciones públicas, sin depender de una sola jurisdicción o actor que pueda ser obligado a entregar tus datos.

Se cubrieron dos familias de herramientas: mensajería cifrada, con Session y Matrix, y redes sociales descentralizadas, con Nostr y Mastodon. Este artículo resume lo esencial.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Taller Anti-censura #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Descentralizado o federado

Antes de elegir una herramienta, necesitas entender cómo se organiza su red, porque de ahí viene su resistencia a la censura.

En una red **descentralizada**, como Session o Nostr, ningún servidor tiene un rol especial: tu cuenta existe independientemente de cada uno de ellos y sobrevive si uno se cierra. No hay nada que administrar, pero la fuerza del conjunto depende de la vitalidad de la red: si no queda nadie para ejecutar nodos, se extingue.

En una red **federada**, como Matrix o Mastodon, servidores independientes hablan entre sí. Tu cuenta se crea en uno de ellos y desaparece con él si se cae. A cambio, puedes ejecutar tu propio servidor y mantener el control total sobre él: la resiliencia entonces descansa en la persona o colectivo que lo administra.

| Criterio                | Descentralizado         | Federado                  |
| ------------------------ | --------------------- | -------------------------- |
| Dependencia de un servidor   | Ninguna                  | Vinculada al servidor elegido  |
| Primeros pasos          | Nada que gestionar     | Un servidor que administrar     |
| Si un nodo/servidor falla   | La cuenta sobrevive  | La cuenta puede desaparecer  |
| Autoalojamiento             | No necesario         | Posible y recomendado   |

## Mensajería cifrada

### Session

Session retoma los principios de cifrado de Signal, pero sin su punto débil: Signal es centralizado y está alojado por Amazon en Estados Unidos, donde el Cloud Act permite a las autoridades exigir acceso a los datos. Session en cambio aplica [[E2EE|cifrado de extremo a extremo]] sobre una red mundial de nodos, sin servidor central, sin nombre de dominio único y sin jurisdicción de la que dependa. Cerrarlo sería extremadamente difícil para un censor.

Registrarse no requiere ni número de teléfono ni dirección de correo electrónico. La aplicación funciona en teléfonos y computadoras, admite llamadas de audio y cifra grupos de hasta 50 personas. El [tutorial de Session](<%= tutorial_path("session-messaging") %>) detalla su instalación.

> [!NOTE]
> La fundación que mantiene Session ha tenido dificultades de financiación, pero aseguró lo suficiente para continuar durante otros seis a doce meses. Incluso si se detuviera, la red seguiría funcionando mientras queden nodos activos, al igual que Bitcoin funciona sin depender de una organización.

### Matrix y Element

Matrix es un protocolo de mensajería federado y cifrado de extremo a extremo, cuyo cliente más conocido es Element. Su principal fortaleza es el tamaño de los grupos: un servidor bien dimensionado puede albergar salas de varias decenas de miles de personas. Element está disponible en la web sin instalación en [app.element.io](https://app.element.io), como aplicación de escritorio para Windows, macOS y Linux, y en móvil como Element X.

Para crear una cuenta, primero eliges tu **homeserver**, luego un nombre de usuario y una contraseña fuerte, antes de confirmar tu dirección de correo electrónico. Al configurar las preferencias, es mejor rechazar el intercambio de datos para limitar los metadatos.

> [!IMPORTANT]
> El servidor predeterminado, matrix.org, está basado en el Reino Unido: si tuviera que cumplir una orden judicial, todos sus usuarios se verían afectados. Prefiere un servidor independiente gestionado por un colectivo o una asociación, como el [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org) de la comunidad, o ejecuta el tuyo propio.

Una vez registrado, puedes unirte a salas públicas, crear tu propio espacio público o privado, y compartir tu enlace de perfil para que las personas puedan contactarte. Matrix también te pide que crees una clave de recuperación: guárdala bien, ya que te permite recuperar tus mensajes en un nuevo dispositivo y revocar una sesión comprometida, por ejemplo en un teléfono robado.

Para alojar tu propio servidor, la comunidad proporciona un script de instalación automática: solo necesitas ingresar el nombre del servidor. Una máquina modesta, con unos 100 GB de disco y 4 GB de memoria, puede albergar varios miles de usuarios, y una simple copia de seguridad de los archivos es suficiente para mudarse a otra máquina.

## Redes sociales descentralizadas

### Nostr

[[Nostr]] es un protocolo de red social descentralizado. Ofrece los usos de Twitter, perfiles, reacciones, reposts y comentarios, pero sin servidor central: una vez publicado y copiado a varios [[Relay|relés]], un mensaje se vuelve prácticamente imposible de eliminar, incluso para su autor. Esta es su principal fortaleza contra la censura.

Al igual que con el correo electrónico, donde Thunderbird y Outlook leen el mismo protocolo, Nostr se usa a través de aplicaciones llamadas clientes:

| Plataforma | Cliente recomendado                       | Nota                                                                    |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| Web      | [phoenix.social](https://phoenix.social) | Acceso directo, no se requiere cuenta                                      |
| iPhone   | Damus o Primal                          | Primal = más fluido, Damus = más resiliente                               |
| Android  | Amethyst o Primal                       | Amethyst = más lento pero resiliente, Primal = fluido pero depende de una caché  |

Primal ofrece la experiencia cotidiana más fluida, pero depende de un servidor de caché; Amethyst es preferible cuando la resiliencia es lo primero. Para empezar, lee la [presentación del protocolo Nostr](<%= blog_path("nostr-protocol") %>), luego sigue el tutorial <%= article_link_to(Tutorial, "nostr-social-network") %>.

Nostr también admite _zaps_, micropagos de Bitcoin a través de la [[LN|Lightning Network]] para apoyar directamente a un autor o un medio de comunicación, sin tarjeta bancaria. La comunidad prefiere Monero por razones de privacidad, y los clientes que aceptan zaps de Monero están en desarrollo. Finalmente, los puentes retransmiten las publicaciones de muchos medios de comunicación a Nostr: incluso si Twitter fuera bloqueado, podrías seguir siguiendo las noticias.

Para encontrar a la comunidad, busca el hashtag [#KipInTouche](https://phoenix.social/t/Kipintouche) en tu cliente.

### Mastodon

Mastodon funciona con el mismo modelo federado que Matrix, con una interfaz cercana a la de Twitter. Creas tu cuenta en [mastodon.social](https://mastodon.social) u otro servidor, luego eliges una aplicación entre los muchos clientes disponibles en teléfono, computadora o web.

Contrariamente a una creencia común, Mastodon no es un espacio sin reglas: cada servidor tiene sus administradores, moderadores y código de conducta, y puede excluir cuentas abusivas. Los grupos pueden ser públicos, solo por invitación o restringidos.

> [!IMPORTANT]
> Al igual que con Matrix, la elección del servidor es decisiva: mastodon.social depende de una jurisdicción, y la presión legal sobre él afectaría a todos sus usuarios. Lo ideal sigue siendo un servidor gestionado por tu colectivo.

### SimpleX, como bonificación

SimpleX, una aplicación de mensajería avanzada que te permite gestionar varias identidades, se mencionó al final del taller. La comunidad no lo promueve por una razón simple: multiplicar herramientas dispersa a los usuarios y evita que cada plataforma alcance una masa crítica.

## Resumen de las herramientas

| Herramienta                  | Tipo                                                      | Arquitectura                                        | Uso                           | Tutorial                                             |
| --------------------- | --------------------------------------------------------- | --------------------------------------------------- | ----------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Mensajería</span>        | <span class="badge badge-info">Descentralizado</span> | 1 a 1 y grupos ≤ 50        | [Enlace](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Mensajería</span>        | <span class="badge badge-success">Federado</span>  | Grupos grandes, escalable        | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Red social</span> | <span class="badge badge-info">Descentralizado</span> | Publicaciones resistentes a la censura    | [Enlace](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Red social</span> | <span class="badge badge-success">Federado</span>  | Alternativa a Twitter moderada | /                                                    |
| **SimpleX** _(bonus)_ | <span class="badge badge-primary">Mensajería</span>        | <span class="badge badge-info">Descentralizado</span> | Múltiples identidades           | /                                                    |

## Por dónde empezar

Lo más simple es empezar con Session para las conversaciones cotidianas, ya que no hay nada que administrar, y con Nostr para seguir y publicar noticias sin miedo a la censura. Matrix tiene todo el sentido si tu colectivo puede ejecutar su propio servidor, y Mastodon si quieres una presencia pública con moderación.

La elección del teléfono también importa. En iPhone, Apple solo decide qué aplicaciones están permitidas, lo que lo convierte en un callejón sin salida para cualquiera que busque resiliencia. Android es más abierto, aunque Google está empezando a restringir la instalación de aplicaciones fuera de Play Store; la computadora sigue siendo la plataforma más libre. En el mismo espíritu, el taller mencionó [OnlyOffice](https://www.onlyoffice.com), una alternativa libre a Microsoft Office, o LibreOffice, con una interfaz más anticuada.

> [!IMPORTANT]
> El objetivo no es usar todas estas herramientas a la vez, sino converger en unas pocas. Si Pedro está en Session, Pablo en SimpleX y Juan en Matrix, nadie se encuentra: elijan juntos.
