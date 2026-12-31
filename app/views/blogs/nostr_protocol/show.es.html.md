Gran parte de nuestra comunicación en línea ahora pasa por un puñado de plataformas: redes sociales, aplicaciones de mensajería, espacios de publicación. Elles establecenen las reglas, guardan nuestros datos y pueden cerrar una cuenta de la noche a la mañana. [[Nostr]] parte de otra idea: en lugar de una plataforma más, un protocolo abierto que te permite publicar e intercambiar sin depender de un servidor o una empresa. Este artículo explica cómo funciona, qué aporta y qué le falta aún.

{{toc}}

## Un protocolo, no una aplicación

Nostr significa _Notes and Other Stuff Transmitted by Relays_. No es una red social, sino un conjunto de reglas compartidas que permiten que diferentes aplicaciones se entiendan entre sí, como lo hace [[HTTP]] para la web o [[SMTP]] para el correo electrónico. Puedes escribir desde una aplicación Android y ser leído por alguien que usa un cliente web, sin que ninguno de los dos controle el conjunto.

Esta separación entre el protocolo y las aplicaciones está en el corazón del proyecto. Tu identidad y tu red ya no están vinculadas a una herramienta: puedes cambiar de aplicación sin perder tus seguidores ni tus publicaciones.

## Por qué un nuevo protocolo

En una red social tradicional, todo pasa por el servidor de una sola empresa. Almacena los datos, decide a través de sus algoritmos lo que todos ven, y puede cambiar sus reglas, restringir una cuenta o cambiar cómo circula el contenido en cualquier momento.

```mermaid
flowchart LR
    You["👤 Tú"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Red social"]
    direction TB

    P(("Servidor central"))

    DATA["💾 Datos"]
    ALGO["🤖 Algoritmos"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

Nostr reemplaza este servidor único con muchos **[[Relay|relés]]** independientes. Todos eligen su aplicación y los relés a los que se conectan; mientras dos personas compartan al menos un relé, pueden leerse entre sí.

```mermaid
flowchart TB
    You["👤 Tú"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 App Android <br> (Amethyst)"]
    AppAlice["🍎 App iOS <br> (Damus)"]
    AppBob["🕸️ App web <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Red Nostr"]
    direction LR
        R1["Relé A"]
        R2["Relé B"]
        R3["Relé C"]
    end

    AppYou --> R1
    AppYou --> R2

    AppAlice --> R2

    AppBob --> R2
    AppBob --> R3

    R1 --- R2
    R2 --- R3
```

## Una identidad basada en criptografía

Nostr no pide ni dirección de correo electrónico ni contraseña. Tu identidad es un par de claves. La [[nsec|clave privada]] es tu secreto: permanece en tu dispositivo y se usa para firmar todo lo que publicas. La [[npub|clave pública]] es tu identificador: la compartes libremente para que otros puedan encontrar tu perfil y verificar que tus mensajes realmente vienen de ti.

Cuando publicas, tu aplicación firma el mensaje con tu clave privada, luego lo envía a tus relés. Ellos nunca conocen esta clave: solo almacenan y reenvían mensajes que ya están firmados. La aplicación de tu lector verifica la firma con tu clave pública, lo que garantiza que nadie pudo suplantarte ni alterar tu texto en el camino.

```mermaid
sequenceDiagram
    participant You as 👤 Tú
    participant YourApp as 📱 Tu app
    participant Relay as 🌐 Relé
    participant AliceApp as 📱 App de Alice
    participant Alice as 👩 Alice

    You->>YourApp: Escribir un mensaje
    Note over YourApp: 🔐 Clave privada<br/>Almacenada solo en tu dispositivo
    YourApp->>YourApp: Firmar el mensaje
    YourApp->>Relay: Publicar el mensaje firmado
    Relay-->>AliceApp: Reenviar el mensaje
    AliceApp-->>Alice: Mostrar el mensaje
```

## Eventos y relés

Todo lo que sucede en Nostr toma la forma de un **evento**: una publicación, una reacción, un seguimiento, una actualización de perfil. Cada evento reúne un autor, un contenido, una fecha y una firma, por lo que sigue siendo verificable dondequiera que se copie.

Los relés son los servidores que reciben, guardan y redistribuyen estos eventos. Cualquiera puede ejecutar uno, público, privado o reservado para una comunidad, y cada usuario generalmente depende de varios a la vez: si uno se cierra o los censura, sus mensajes siguen disponibles en otros lugares.

## Qué aporta Nostr

El primer beneficio es la portabilidad. Como tu identidad es una clave y no una cuenta, te sigue de una aplicación a otra, junto con tus seguimientos y tu historial.

El protocolo también es completamente abierto: cualquiera puede construir una aplicación, un relé o un servicio complementario sin pedir permiso. Esta libertad ya ha producido mucho más que redes sociales: herramientas de publicación de formato largo, aplicaciones de mensajería, mercados e incluso pagos de Bitcoin integrados en publicaciones. Finalmente, la ausencia de un servidor central hace que la red en su conjunto sea difícil de cerrar o censurar.

## Límites actuales

Esta autonomía tiene un precio. Todo depende de la clave privada: si la pierdes, pierdes tu identidad, y si alguien la roba, puede publicar en tu nombre, sin servicio de atención al cliente que te la devuelva.

> [!WARNING]
> Nunca compartas tu clave privada, que comienza con `nsec`, y haz una copia de seguridad fuera de línea. Ningún relé ni aplicación podrá recuperarla por ti.

La experiencia también sigue siendo más técnica que una red social tradicional: entender las claves y elegir relés requiere un poco de aprendizaje. En cuanto a la moderación, no hay autoridad central que se encargue de ella; las aplicaciones y los relés ofrecen sus propios filtros, y cada usuario elige los que le convienen.

## Nostr entre las tecnologías abiertas

Nostr pertenece a una larga tradición de herramientas construidas sobre estándares compartidos en lugar de sobre una empresa:

| Tecnología                  | Enfoque                                                |
| --------------------------- | ------------------------------------------------------ |
| Correo electrónico          | Varios proveedores compatibles con un protocolo común  |
| Web                         | Sitios web independientes vinculados por estándares abiertos |
| Nostr                       | Identidades y mensajes intercambiados vía un protocolo abierto |
| Redes sociales tradicionales | Una plataforma generalmente controla las cuentas      |

Su futuro dependerá de su capacidad para volverse accesible al público general sin renunciar a lo que lo hace fuerte: apertura, portabilidad y el control dejado al usuario.

## Ir más lejos

Para poner esto en práctica, el tutorial <%= article_link_to(Tutorial, "nostr-social-network") %> te guía paso a paso: crea tu identidad, haz una copia de seguridad de tu clave privada, elige tus primeros relés y publica un primer mensaje. Luego puedes probar otras aplicaciones y descubrir un ecosistema en rápida evolución.

## Enlaces útiles

- [Sitio web oficial de Nostr](https://nostr.com/)
- [Recursos de Nostr](https://nostr.net/)
- [Especificaciones del protocolo (NIPs)](https://github.com/nostr-protocol/nips)
- [Encuentra tus contactos de Twitter en Nostr](https://nostr.directory/)
- Apps: [Primal](https://primal.net/) (web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
