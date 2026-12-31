[[Nostr]] es un protocolo abierto sobre el que se construyen redes sociales descentralizadas. Tus publicaciones no son almacenadas por una empresa sino transmitidas a [[Relay|relés]], servidores que cualquiera puede ejecutar: si uno de ellos las elimina, permanecen disponibles en los otros. Tu cuenta, por su parte, es solo un par de claves criptográficas que solo tú controlas. Este tutorial te guía en tus primeros pasos con **Snort**, un cliente de Nostr que funciona directamente en el navegador.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - ¡twitter decentralizado, incensurable!",
created_at: "2024-08-17"
) %>

{{toc}}

## Crea tu cuenta en Snort

Ve a [snort.social](https://snort.social) y haz clic en **Registrarse**. Registrarse toma unas pocas pantallas, y los pasos son muy similares en la mayoría de los otros clientes de Nostr.

![Página de inicio de Snort](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Comienza eligiendo un nombre de usuario, luego un avatar.

![Crear cuenta](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Elegir foto](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

Snort luego sugiere seleccionar tus intereses y algunas cuentas a seguir, para que tu feed no esté vacío cuando llegues.

![Seleccionar intereses](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Seguir amigos](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Finalmente, puedes ocultar algunos tipos de contenido de tu feed, como contenido para adultos o política. Todas estas opciones se pueden cambiar más tarde.

## Una identidad que te pertenece

Puede que hayas notado: Snort no pidió ni dirección de correo electrónico ni número de teléfono. En Nostr, tu identidad se reduce a dos claves generadas cuando te registras. La clave pública, llamada [[npub]] por sus primeras letras, es tu identificador: permite que otros te encuentren y verifiquen que tus publicaciones realmente vienen de ti. La clave privada, llamada [[nsec]], firma esas publicaciones y debe permanecer secreta.

Esta identidad no depende de Snort. Puedes importar tu clave privada en otra aplicación de Nostr en cualquier momento y encontrar tu perfil y seguimientos allí.

![Feed limpio](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Explora tu feed y sigue perfiles

Aquí está tu feed de noticias. Para encontrar personas o temas, usa **Buscar** en el menú, luego haz clic en **Seguir** en los perfiles que te interesen: sus publicaciones ahora aparecerán en tu feed.

![Buscar contenido](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Seguir perfiles](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Haz una copia de seguridad de tu clave privada

Antes de ir más lejos, haz una copia de seguridad de tu clave privada: es la única forma de recuperar tu cuenta si cambias de dispositivo o borras tu navegador. En la configuración, haz clic en **Exportar claves** y escribe la clave mostrada, o la frase de recuperación si Snort ofrece una.

![Exportar claves](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Confirmación de exportación de claves](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Nadie puede restablecer una clave privada perdida: sin ella, tu cuenta, contactos y mensajes se han ido. Por el contrario, cualquiera que la conozca puede publicar en tu nombre. Guárdala fuera de línea y nunca la compartas.

## Edita tu perfil

Puedes completar tu perfil en cualquier momento cambiando tu foto, banner o descripción.

![Editar perfil](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Publica tu primera nota

En Nostr, una publicación se llama nota. Haz clic en el botón **Nueva nota** en la esquina inferior izquierda, escribe tu mensaje en la ventana que se abre, luego confirma.

![Publicar mensaje](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Confirmación de publicación de mensaje](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

Tu nota se transmite inmediatamente a los relés a los que Snort está conectado, y es visible desde cualquier cliente de Nostr.

![Mensaje transmitido](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Asume que cualquier cosa que publiques en Nostr puede permanecer en línea para siempre. Existe una solicitud de eliminación, pero nada obliga a los relés a honrarla, y una nota puede copiase a relés que no conoces. Esto es lo que hace a Nostr tan resistente a la censura: tenlo en cuenta antes de publicar.

## Ir más lejos

Para entender en detalle cómo funcionan las claves, los relés y los eventos, lee el artículo <%= article_link_to(Blog, "nostr-protocol") %>. Luego puedes probar otros clientes con la misma identidad, como Amethyst en Android, Damus en iPhone o Primal en la web y móvil.

## Enlaces útiles

- [Snort](https://snort.social)
- [Sitio web oficial de Nostr](https://nostr.com/)
