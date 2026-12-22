Explicarle Bitcoin y Monero a tu panadero entre dos clientes no es fácil. Hemos creado nuestro folleto para esos momentos: es un desplegable de seis caras, para imprimir y dejar en el mostrador, que responde a las primeras preguntas y muestra cómo aceptar un pago. Este artículo presenta su contenido y otra guía que puedes repartir.

<p class="text-center"><%= link_to "Abrir el folleto (PDF)", "/pdfs/Flyers_SDB_2025_V4_7_ESP1.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_7_ESP1.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Folleto de Bitcoin y Monero del colectivo Salida del Banco"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_ES_Spanish/Flyers_SDB_2025_V4_7_ESP1.pdf", target: :_blank do %>
      Descargar el folleto completo de <strong>Bitcoin y Monero</strong> desde
      <strong>GitHub</strong>
    <% end %>
  </figcaption>
</figure>

## Las preguntas que hace todo el mundo

El folleto empieza como una conversación. ¿Por qué estas dos monedas y no otras? ¿El precio es estable? ¿Quién las usa ya? ¿Cuánto cuesta un pago? ¿Me las pueden robar? Cada pregunta recibe una respuesta corta.

El folleto no esconde los puntos delicados. Dice que el precio es volátil, y que los pagos en Bitcoin se pueden rastrear mientras que los de Monero no. Insiste también en la [[Seed|frase de recuperación]], que hay que escribir en papel o grabar en metal, y nunca guardar en un teléfono o un ordenador.

## Aceptar un primer pago

Después llega la práctica, en cuatro pasos: descargar Cake Wallet, crear una [[Wallet|billetera]], apuntar sus palabras y saber cómo puede un cliente conseguir sus primeros moneros. Para seguir estos pasos pantalla por pantalla, consulta el tutorial para <%= link_to "instalar Cake Wallet", tutorial_path("cakewallet-monero") %>.

El folleto indica luego dónde gastar lo que se ha recibido, empezando por [el mapa](<%= maps_path %>) y <%= link_to "la Tienda Libre", project_path("grocery") %>. También cita herramientas más avanzadas, para un comercio con empleados o una tienda en línea.

## ¿Y después?

La última cara se dirige al comerciante que acaba de empezar. Le aconseja poner un logotipo en el escaparate, entregar cada mes la lista de transacciones a su contable, inscribirse en el mapa y avisarnos, para que podamos ayudarle.

La contabilidad suele ser lo que más preocupa. El tutorial <%= article_link_to(Tutorial, "accounting") %> incluye una hoja de cálculo gratuita. Está pensado para empresas francesas, igual que los consejos contables del folleto, así que comprueba las normas de tu país.

## Una guía dedicada a Monero

Para los comerciantes que quieran saber más sobre Monero, Schmidt1024 ha creado un librito ilustrado. Es un buen complemento del folleto.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_es.jpg", alt: "Guía Monero para comerciantes" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet", target: :_blank do %>
      <strong>Monero para comerciantes</strong> — guía ilustrada de
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## Lo que el folleto no hace

Seis caras no sustituyen una formación, y el folleto no es un consejo de inversión, como él mismo precisa. La versión española es de enero de 2025, y las comisiones o los servicios que cita pueden haber cambiado desde entonces. Para entenderlo todo con calma, la <%= link_to "formación completa sobre Bitcoin y Monero", tutorial_path("crash-course") %> empieza desde el principio.

## Enlaces útiles

- [El folleto en formato PDF](/pdfs/Flyers_SDB_2025_V4_7_ESP1.pdf)
- [El librito de Schmidt1024](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
