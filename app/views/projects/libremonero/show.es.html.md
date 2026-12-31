Recibir un pago en Monero es simple. Saber cuál de los veinte clientes de hoy acaba de pagar es mucho menos, porque Monero no muestra quién envía el dinero. [LibreMonero](https://libremonero.com), el servicio de detección de pagos de Bank-Exit, se encarga de esto para las tiendas en línea: detecta cada pago, lo empareja con el pedido correcto y le dice a tu sitio, sin tocar jamais los fondos. Este artículo explica cómo funciona, qué nos confías y cuánto cuesta.

<p class="text-center"><%= link_to "Descubrir LibreMonero", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Una dirección por pedido

Una wallet de Monero puede crear tantas direcciones de recepción como quieras. Se llaman subdirecciones: todas son diferentes, pero el dinero termina en el mismo lugar.

LibreMonero asigna una a cada pedido. Si Alice y Bruno compran el mismo artículo al mismo tiempo, cada uno ve una dirección diferente en el checkout. Cuando un pago llega a la dirección de Alice, no hay duda: su pedido es el que ha sido pagado.

<%= image_tag @record.figure, alt: "Una tableta lista tres pedidos, cada uno con su propia dirección y estado de pago" %>

## Ve los pagos, pero no puede gastarlos

Una [[Wallet|wallet]] de Monero tiene dos claves. La clave de vista muestra los montos que entran. La clave de gasto los envía. LibreMonero solo pide la primera, y la almacena cifrada.

Tus clientes por lo tanto pagan directamente en tu wallet. LibreMonero nunca guarda el dinero y ni puede bloquearlo ni moverlo.

> [!WARNING]
> LibreMonero no necesita tu clave de gasto ni tu [[Seed|frase de recuperación]]. No se las des a nadie, ni siquiera a alguien que afirme ser nuestro soporte técnico.

## El camino de un pago

Tu cliente confirma su cesta y recibe la dirección y el monto a enviar. Tiene una hora para pagar. Tan pronto como se detecta la transacción, en segundos, el pedido se marca como "detectado".

La red luego confirma el pago. LibreMonero lo trata como final después de diez confirmaciones, o unos veinte minutos. Para un café, la detección puede ser suficiente. Para una computadora, espera la confirmación antes de enviar.

Si el cliente no ha enviado suficiente, el pedido se marca como pagado de menos y se vigila durante veinticuatro horas, dándole tiempo para enviar la diferencia.

## Instalándolo en tu sitio

Reserva unos diez minutos para la configuración, sin servidor que administrar. Creas una cuenta, para la que un apodo es suficiente, luego ingresas la dirección y la clave de vista de tu wallet. Un panel luego muestra los pagos recibidos.

La opción más simple es agregar un botón de pago a tu página. Los desarrolladores también tienen una [[API]] y webhooks, que son mensajes enviados automáticamente a tu sitio cuando un pago cambia de estado. Todo está descrito en la [documentación](https://libremonero.com/docs), y una [demo](https://libremonero.com/demo) te permite ver el resultado antes de registrarte.

BTCPay Server, la otra solución libre bien conocida, requiere que instales y mantengas tu propio servidor. Te hace más independiente, pero toma más trabajo.

## Precios

LibreMonero no toma comisión sobre tus ventas. Pagas según el número de pagos a detectar. Estos son nuestros planes en diciembre de 2026:

|                   | Gratis            | Pro                         |
| ----------------- | --------------- | --------------------------- |
| Precio             | $0              | $10 por mes o $80 al año |
| Pagos detectados | 100 por mes   | 100.000 por mes           |
| Tiempo de detección    | 5 a 10 segundos | 3 segundos                   |

El plan gratuito permite un 50% extra si te pasas. Más allá de eso, tus clientes aún pueden pagar y el dinero sí llega a tu wallet, pero la detección automática se detiene hasta el primero del mes siguiente. Hay un plan personalizado disponible para volúmenes mayores.

## Lo que sabemos sobre ti

No pedimos [[KYC|verificación de identidad]] y no guardamos direcciones [[IP]]. Al servicio también se puede acceder a través de [[Tor]].

Aún debes ser consciente de lo que permite la clave de vista. Quien la tenga sabe los montos que recibes y cuándo. Para limitar lo que nos entregas, crea una wallet reservada para tu tienda, separada de tus ahorros.

## Quién lo usa

Nuestro mercado, <%= link_to "Freedom Grocers", project_path("grocery") %>, toma sus pagos con LibreMonero. Monero Feeder también lo usa. Nuestra app <%= article_link_to(Project, "open-crypto-portfolio") %> se basa en su servicio de precios gratuito para mostrar lo que valen tus ahorros.

## Lo que aún no está listo

Estamos trabajando en un terminal para tiendas físicas y en extensiones para constructores de sitios web. También publicaremos una edición comunitaria de código abierto. Hasta entonces, tienes que confiar en nosotros sobre cómo se almacenan las claves de vista.

Si aceptas pagos sobre el mostrador, el tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presenta soluciones que puedes usar hoy.

## Enlaces útiles

- [LibreMonero](https://libremonero.com)
- [Demo](https://libremonero.com/demo)
- [Documentación](https://libremonero.com/docs)
- [Precios](https://libremonero.com/pricing)
- [Ayuda](https://libremonero.com/help)
