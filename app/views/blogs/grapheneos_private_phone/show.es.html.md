Tu teléfono sabe dónde duermes, a quién llamas, qué compras y a qué hora te levantas. En un teléfono Android normal, gran parte de esta información va a Google; en un iPhone, Apple solo decide qué se te permite instalar. [GrapheneOS](https://grapheneos.org) ofrece un tercer camino: un [[FOSS]] Android, despojado de Google y endurecido para la seguridad, que se instala desde un simple navegador web. Este artículo explica qué cambia, en qué teléfonos funciona, cómo instalarlo y a qué tienes que renunciar. Profundiza en el paso del teléfono, el más avanzado del artículo <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## Tu teléfono sabe demasiado

Un teléfono Android comprado en una tienda no es solo un teléfono: también es un sensor que trabaja para Google. Los servicios de Google, preinstalados e imposibles de desinstalar, tienen acceso privilegiadio al sistema. Envían regularmente tu ubicación, la lista de tus aplicaciones, tus búsquedas o tus contactos, incluso cuando no usas ninguna aplicación de Google en absoluto. El fabricante del teléfono a menudo agrega sus propias aplicaciones, que también recopilan datos.

GrapheneOS reemplaza todo este software con un sistema que no contiene ningún servicio de Google y no envía nada sin tu consentimiento.

```mermaid
---
title: 📱 Android normal
---
flowchart LR
    P["📱 Tu teléfono"]
    G["🏢 Servicios<br/>de Google preinstalados"]
    D1["📍 Ubicación"]
    D2["📇 Contactos"]
    D3["📦 Apps<br/>usadas"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ Con GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Tu teléfono", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 Apps aisladas,<br/>permitidas una por una"]
    N["🌐 Solo lo que<br/>tú permitas"]

    P --> A
    A --> N
```

## GrapheneOS en pocas palabras

GrapheneOS es un sistema operativo de teléfono inteligente, construido a partir de la versión de código abierto de Android publicada por Google. Sus desarrolladores eliminan todo lo que pertenece a Google, luego lo endurecen: corrigen vulnerabilidades, refuerzan las protecciones del sistema y agregan configuraciones de privacidad que Android no ofrece.

El proyecto está dirigido por una fundación sin fines de lucro con sede en Canadá y financiado por donaciones. Su código es público y de código abierto: cualquiera puede verificar lo que hace. La interfaz sigue siendo la de Android: encuentras una pantalla de inicio, notificaciones y configuraciones familiares, y la mayoría de las aplicaciones funcionan como antes.

> [!NOTE]
> GrapheneOS no es un teléfono, sino software que reemplaza el sistema original. Se instala en un teléfono compatible, hoy un Google Pixel: una ironía que hace sonreír, pero una vez instalado GrapheneOS, Google ya no tiene acceso al dispositivo.

## Lo que GrapheneOS cambia en la vida cotidiana

### Privacidad bajo tu control

GrapheneOS agrega permisos que Android no ofrece, para decidir precisamente lo que cada aplicación puede hacer:

- **Red**: puedes denegar a una aplicación cualquier acceso a internet. Un teclado, una calculadora o una aplicación de notas no lo necesita.
- **Sensores**: el acelerómetro o la brújula, a menudo accesibles sin preguntar, pueden bloquearse.
- **Contactos y archivos limitados**: en lugar de dar acceso a toda tu libreta de direcciones o todas tus fotos, eliges algunos contactos o algunas carpetas. La aplicación cree que tiene acceso a todo, pero solo ve lo que elegiste mostrarle.

### Perfiles para compartimentar tu vida

Un teléfono GrapheneOS puede contener varios **perfiles**, como varios teléfonos en uno. Cada perfil tiene sus propias aplicaciones, archivos y cuentas, sin acceso a los demás. Puedes por ejemplo mantener un perfil principal sin ninguna aplicación de Google, y un segundo perfil para las pocas aplicaciones que lo necesitan.

```mermaid
---
title: Un teléfono, dos perfiles separados
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Tu teléfono GrapheneOS", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Perfil<br/>principal"]
    SECOND["🧳 Segundo<br/>perfil"]
    M1["💬 Signal"]
    M2["🪙 Monero<br/>wallet"]
    M3["🗺️ CoMaps"]
    S1["🧩 Google Play<br/>en sandbox"]
    S2["🏦 App<br/>bancaria"]
    S3["🚆 App de<br/>transporte"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

Los dos perfiles no comparten nada: una aplicación en el segundo perfil ni puede leer tus mensajes ni conocer tus contactos del perfil principal.

### Seguridad más fuerte

GrapheneOS también protege el teléfono contra ataques y acceso físico:

- las **actualizaciones de seguridad** se publican rápidamente y se instalan automáticamente en segundo plano;
- el teléfono **se reinicia solo** después de 18 horas sin ser desbloqueado, por defecto: tus datos entonces vuelven a su estado más protegido, lo que hace que extraer datos de un teléfono robado o incautado sea mucho más difícil;
- el **puerto USB-C** puede negar cualquier conexión de datos cuando la pantalla está bloqueada;
- un **PIN de coacción** opcional borra todo el teléfono si se ingresa en lugar del código habitual;
- en el Pixel 8 y posteriores, una protección de memoria de hardware bloquea toda una familia de vulnerabilidades utilizadas por spyware.

## ¿Qué pasa con las aplicaciones?

La pregunta siempre surge: "¿Funcionarán mis aplicaciones?" La respuesta es sí para la gran mayoría, con algunas excepciones que vale la pena conocer.

### Dónde encontrar tus aplicaciones

- La **GrapheneOS App Store** proporciona algunas aplicaciones esenciales, incluyendo Google Play en sandbox, descrito a continuación.
- [F-Droid](https://f-droid.org) solo ofrece software libre y de código abierto, sin anuncios ni seguimiento.
- [Accrescent](https://accrescent.app), la tienda recomendada por GrapheneOS y disponible en la suya propia, verifica la firma y el origen de cada aplicación. Aún en alfa, solo ofrece un pequeño catálogo por ahora.
- [Zapstore](https://zapstore.dev) es una tienda descentralizada, construida sobre [[Nostr]]: cada aplicación está firmada por su desarrollador, con su clave Nostr.
- **Aurora Store** da acceso al catálogo de Play Store sin una cuenta de Google.

### Google Play, pero en sandbox

Algunas aplicaciones no funcionan sin los servicios de Google, para recibir notificaciones por ejemplo. GrapheneOS te permite instalar Google Play en un [[Sandbox|sandbox]], como una **aplicación ordinaria**, sin ningún privilegio: solo tiene acceso a lo que permitas, como cualquier otra aplicación. Instalado en un segundo perfil, Google Play ni siquiera ve nada de tu perfil principal.

### Aplicaciones bancarias y pago sin contacto

Esta es la principal limitación, y concierne directamente a salir de los bancos. La mayoría de las aplicaciones bancarias funcionan, pero algunas verifican que el teléfono ejecute el sistema certificado por Google, y se niegan a abrirse en GrapheneOS. La comunidad mantiene una [lista actualizada de aplicaciones bancarias compatibles](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/): verifícala antes de empezar.

El pago sin contacto con Google Wallet no funciona, porque Google lo reserva para los sistemas que certifica. Una tarjeta bancaria, efectivo o un pago en criptomoneda siguen siendo alternativas simples.

> [!TIP]
> Para tus criptomonedas, GrapheneOS es una excelente opción: una wallet como Cake Wallet se instala desde Accrescent o desde su propio repositorio F-Droid, y puedes eliminar cualquier permiso innecesario. También puedes conectarla a tu propio [[Node|nodo]], como se explica en el tutorial <%= article_link_to(Tutorial, "monero-node-easymonerod") %>.

## Qué teléfono elegir

GrapheneOS actualmente solo funciona en teléfonos **Google Pixel**. Esta elección no tiene nada de ideológica: son los únicos teléfonos del mercado que permiten instalar otro sistema mientras se mantienen todas las protecciones de hardware, especialmente el bootloader bloqueado y el chip de seguridad.

GrapheneOS sigue el calendario de actualizaciones de Google. Por lo tanto, es mejor elegir un modelo reciente, aún soportado durante varios años:

| Modelo              | Actualizaciones hasta | Consejo                                  |
| ------------------ | ------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Finalizado         | Evitar, excepto para pruebas               |
| Pixel 6a           | 2027          | Evitar, soporte terminando pronto              |
| Pixel 7, 7 Pro, 7a | 2027 a 2028  | Bien de segunda mano, pero soporte más corto   |
| Pixel 8, 8 Pro, 8a | 2030 a 2031  | Buen compromiso, protección de memoria      |
| Pixel 9, 9 Pro, 9a | 2031 a 2032  | Recomendado, el 9a para un presupuesto pequeño  |
| Pixel 10, 10 Pro   | 2032          | Recomendado, el soporte más largo        |

Los modelos "a" son los más baratos, y un Pixel de segunda mano en buen estado es perfectamente adecuado. Evita sin embargo los teléfonos vendidos por algunos operadores, especialmente en Estados Unidos, cuyo bootloader está bloqueado e impide la instalación.

El Pixel 10a también es compatible. Los modelos Pixel 11 ya lo son, pero aún experimentalmente.

La elección se ampliará: en marzo de 2026, Motorola anunció una asociación con GrapheneOS. Se esperan los primeros modelos compatibles en 2027, con siete años de actualizaciones.

## Instalación, paso a paso

GrapheneOS se instala desde el sitio web oficial, con un **instalador web** que funciona en Chrome, Chromium, Edge o Brave, y un cable USB. Firefox no funciona, porque no puede comunicarse con un dispositivo conectado por USB. No hay línea de comandos que escribir: la página te guía a través de cada paso.

> [!WARNING]
> La instalación borra todo el contenido del teléfono. Haz una copia de seguridad de tus fotos, contactos y archivos, y sobre todo de la [[Seed|frase semilla]] de tus wallets, antes de empezar.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Preparar el teléfono"]
    direction LR
        A["⚙️ Habilitar<br/>desbloqueo OEM"]
        B["🔌 Conectar el teléfono<br/>a la computadora"]
        C["🔓 Desbloquear el<br/>bootloader"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ Instalar GrapheneOS"]
    direction LR
        D["💾 Instalar GrapheneOS<br/>desde el navegador"]
        E["🔒 Bloquear el<br/>bootloader nuevamente"]
        F["📱 Configurar<br/>el teléfono"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

El [[Bootloader|bootloader]] es el programa que inicia el sistema cuando se enciende el teléfono. Desbloquearlo permite instalar GrapheneOS; **bloquearlo nuevamente después es esencial**: es lo que garantiza, en cada inicio, que el sistema no ha sido modificado. La [guía oficial](https://grapheneos.org/install/web) detalla cada paso.

Una vez instalado, GrapheneOS se actualiza solo, como un teléfono ordinario. Solo queda instalar tus aplicaciones y configurar sus permisos.

## Un asunto francés

En noviembre de 2025, dos artículos del periódico francés _Le Parisien_ presentaron GrapheneOS como una herramienta favorecida por los traficantes de drogas, y un fiscal sugirió que el proyecto podría ser procesado si no cooperaba con la justicia. Los desarrolladores respondieron eliminando todos sus servidores de Francia.

Este episodio recuerda un viejo debate: una herramienta que protege la privacidad de todos también puede ayudar a unos pocos a escapar de la ley, como el efectivo, el cifrado o el secreto de la correspondencia. GrapheneOS no ofrece acceso privilegiado a la policía, ni a nadie más, y eso es precisamente lo que lo hace confiable para un periodista, un activista, una víctima de acoso o simplemente alguien que se niega a ser rastreado. Usar GrapheneOS es perfectamente legal.

## Límites a conocer

GrapheneOS protege mejor, pero requiere algunos compromisos.

- **Solo Pixels.** Tienes que comprar un teléfono de Google, mientras esperas los modelos de Motorola.
- **Algunas aplicaciones se niegan a funcionar**, especialmente aplicaciones bancarias o de pago, y el pago sin contacto con Google Wallet es imposible.
- **Tienes que tomar decisiones.** Los permisos y perfiles son poderosos, pero requieren pensar en lo que cada aplicación debería poder hacer.
- **Sin soporte comercial.** La ayuda viene de la documentación y del [foro](https://discuss.grapheneos.org) de la comunidad.

## Alternativas a GrapheneOS

GrapheneOS no es el único Android sin Google. Las alternativas son más simples o funcionan en más teléfonos, pero protegen menos bien contra ataques. /e/OS y iodéOS se construyen a partir de LineageOS, y reemplazan los servicios de Google con **microG**, una reescritura libre que es suficiente para que la mayoría de las aplicaciones reciban sus notificaciones u obtengan una ubicación, sin una cuenta de Google.

### /e/OS, el Android listo para usar

Creado por el francés Gaël Duval, fundador de la distribución Mandrake Linux, [/e/OS](https://e.foundation) apunta ante todo a la simplicidad. Su empresa, Murena, vende teléfonos con él ya instalado, incluyendo Fairphones, que Fairphone también ofrece en su propia tienda: lo enciendes y lo usas, como un teléfono ordinaria. Murena también ofrece una cuenta opcional, con correo electrónico, un calendario y almacenamiento en línea, para reemplazar Gmail y Google Drive de una vez.

Su función **Advanced Privacy** bloquea rastreadores en las aplicaciones, puede ocultar tu dirección IP pasando por [[Tor]] y dar una ubicación falsa a las aplicaciones que la piden sin razón. Por otro lado, el bootloader solo puede bloquearse nuevamente en algunos modelos, con las versiones oficiales del sistema.

### iodéOS, el bloqueador de rastreadores integrado

Desarrollado por iodé, una empresa francesa, [iodéOS](https://iode.tech) es similar a /e/OS. Su punto fuerte es un **bloqueador de anuncios y rastreadores** integrado en el sistema: funciona en todas las aplicaciones y muestra, aplicación por aplicación, las conexiones que ha bloqueado. Rápidamente te das cuenta de cuánto charla un teléfono ordinario en segundo plano.

iodé también vende teléfonos con él preinstalado, nuevos o reacondicionados, incluyendo Fairphones. La empresa bloquea el bootloader nuevamente cuando el modelo lo permite, lo que no es el caso de todos.

### LineageOS, para extender la vida de un teléfono viejo

[LineageOS](https://lineageos.org) es el proyecto comunitario en el que se basan los dos anteriores, sucesor de CyanogenMod. Funciona en cientos de modelos, incluyendo teléfonos que su fabricante dejó de actualizar hace mucho tiempo: es la mejor manera de dar una segunda vida a un dispositivo que duerme en un cajón.

No contiene ningún servicio de Google, ni microG por defecto, y su instalación implica líneas de comandos. Sobre todo, el bootloader permanece desbloqueado en la mayoría de los modelos: LineageOS protege bien tu privacidad contra Google, mucho menos contra alguien que tendría el teléfono en sus manos.

### Cómo elegir

- Para la **mejor protección**, incluso en caso de robo o incautación, elige GrapheneOS en un Pixel.
- Para un teléfono **listo para usar**, sin instalar nada, compra un dispositivo que ejecute /e/OS o iodéOS.
- Para **reciclar un teléfono viejo** que no es un Pixel, instala LineageOS.

| Sistema                               | Teléfonos                   | Fortalezas                                          |
| ------------------------------------ | ------------------------ | -------------------------------------------------- |
| [GrapheneOS](https://grapheneos.org) | Pixel, pronto Motorola     | El más seguro, perfiles y permisos avanzados |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, otros | Vendido preinstalado, de origen francés                |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, otros | Francés, bloqueador de rastreadores integrado                   |
| [LineageOS](https://lineageos.org)   | Muchos modelos         | Extiende la vida de los teléfonos viejos                     |

## Ir más lejos

GrapheneOS es probablemente el paso más efectivo para proteger tu privacidad todos los días: el teléfono es el dispositivo que más sabe de nosotros, y también es con el que pagamos cada vez más. Complementa naturalmente el enfoque presentado en el artículo <%= article_link_to(Blog, "degafamisation") %>.

Una vez que tu teléfono esté configurado, sigue el tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> para gestionar tus moneros en él, discretamente.

## Enlaces útiles

- [Sitio web oficial de GrapheneOS](https://grapheneos.org)
- [Guía de instalación web](https://grapheneos.org/install/web)
- [Funciones de GrapheneOS](https://grapheneos.org/features)
- [Foro de la comunidad](https://discuss.grapheneos.org)
- [Compatibilidad de aplicaciones bancarias](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
