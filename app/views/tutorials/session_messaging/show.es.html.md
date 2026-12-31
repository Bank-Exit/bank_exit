WhatsApp, Telegram o Signal requieren un número de teléfono para crear una cuenta, y ese número a menudo es suficiente para vincular una cuenta de mensajería a una identidad real. **Session** funciona de manera diferente: la aplicación no pide ni número de teléfono ni dirección de correo electrónico, [[E2EE|cifra los mensajes de extremo a extremo]] y los enruta a través de una red descentralizada que oculta tu [[IP|dirección IP]]. Es la aplicación de mensajería que el colectivo recomienda para el uso cotidiano; este tutorial te muestra cómo instalarla y enviar tu primer mensaje.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Tutorial de mensajería SESSION incensurable! - 12 min - stop Telegram censorship #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## ¿Por qué elegir Session?

Las aplicaciones de mensajería convencionales dependen de los servidores de una sola empresa, sujeta a las leyes de un solo país. Pueden ser obligadas a entregar metadatos, como quién habla con quién y cuándo, o ser bloqueadas de la noche a la mañana. Session funciona en una red de [[Node|nodos]] distribuidos por todo el mundo, sin servidor central: no hay directorio de usuarios que incautar ni punto único que cortar.

El sitio web [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) compara las aplicaciones de mensajería en detalle según qué tan bien respetan la privacidad, si quieres ver dónde se sitúa Session entre las demás.

## Instala Session

Session está disponible en teléfonos y computadoras. Descarga la versión que corresponde a tu dispositivo:

<%= render "tutorials/session_messaging/session_download" %>

Las capturas de pantalla de este tutorial se tomaron en Windows, pero los pasos son los mismos en las otras plataformas.

## Crea tu cuenta

En el primer inicio, haz clic en **Crear cuenta**. Session inmediatamente te da un identificador público, el ID de cuenta: una larga cadena de caracteres que comienza con `05`. Juega el papel de un número de teléfono sin revelar nada sobre ti, y es lo que compartirás con tus contactos.

![Crear cuenta](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Luego elige un nombre para mostrar. Es el nombre que verán tus contactos; no necesita ser único ni coincidir con tu nombre real.

![Elegir un nombre para mostrar](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

Luego llegas a la pantalla de inicio de Session, que listará tus conversaciones.

![Acceder al panel de mensajes](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Agrega un contacto y envía un mensaje

Para escribirle a alguien, haz clic en **Nuevo mensaje**, luego pega el ID de cuenta de tu contacto o escanea su código QR.

![Crear un nuevo mensaje](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Agregar un contacto](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

Solo queda escribir tu primer mensaje. Session también te permite enviar archivos y mensajes de voz, y hacer llamadas.

![Enviando el primer mensaje](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Haz una copia de seguridad de tu contraseña de recuperación

Dado que Session no conoce ni tu número de teléfono ni tu dirección de correo electrónico, no hay procedimiento de "contraseña olvidada". Tu cuenta depende completamente de tu **contraseña de recuperación**, una serie de palabras que encontrarás en la configuración de la aplicación. Te permite recuperar tu cuenta y contactos en un nuevo dispositivo, o usar Session tanto en tu teléfono como en tu computadora: solo instala la aplicación y elige restaurar una cuenta existente.

![Copia de seguridad de la contraseña de recuperación](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Copia tu contraseña de recuperación a mano, o guárdala en un gestor de contraseñas seguro. Nunca le tomes una captura de pantalla y nunca la compartas con nadie: quien la conozca puede suplantarte. Sin ella, un dispositivo perdido significa una cuenta perdida.

## Enlaces útiles

- [Sitio web oficial de Session](https://getsession.org/)
- [Comparación de aplicaciones de mensajería en PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
