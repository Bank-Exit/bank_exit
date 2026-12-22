Expliquer Bitcoin et Monero à son boulanger entre deux clients n'est pas facile. Nous avons créé notre flyer pour ces moments-là : c'est un dépliant de six volets, à imprimer et à laisser sur le comptoir, qui répond aux premières questions et montre comment accepter un paiement. Cet article présente son contenu, puis les autres supports à distribuer autour de vous.

<p class="text-center"><%= link_to "Ouvrir le flyer (PDF)", "/pdfs/Flyers_SDB_2026_V5_1.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2026_V5_1.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Flyer Bitcoin et Monero du collectif Sortie de Banque"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_SDB_2026_V5_1.pdf", target: :_blank do %>
      Télécharger le flyer complet <strong>Bitcoin & Monero</strong> sur
      <strong>GitHub</strong>
    <% end %>
  </figcaption>
</figure>

## Les questions que tout le monde pose

La première moitié du dépliant suit le fil d'une conversation. Pourquoi ces deux monnaies plutôt que d'autres ? Le cours est-il stable ? Qui les utilise déjà ? Combien coûte un paiement ? Peut-on se faire voler ? Chaque question reçoit une réponse courte.

Le flyer ne cache pas les points délicats. Il dit que le cours varie, et que les paiements en Bitcoin sont traçables alors que ceux en Monero ne le sont pas. Il insiste aussi sur la [[Seed|phrase de récupération]], à écrire sur du papier ou à graver dans du métal, et jamais à garder dans un téléphone ou un ordinateur.

## Accepter un premier paiement

La seconde moitié passe à la pratique, en quatre étapes : télécharger Cake Wallet, créer un [[Wallet|portefeuille]], noter ses mots, puis savoir comment un client peut se procurer ses premiers moneros. Pour suivre ces étapes écran par écran, lisez le tutoriel <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Le dépliant indique ensuite où dépenser ce que l'on a reçu, notamment grâce à [la carte](<%= maps_path %>) et à <%= link_to "l'Épicerie Libre", project_path("grocery") %>. Il cite enfin des outils plus avancés, pour un commerce avec des employés ou une boutique en ligne.

## Et après ?

Le dernier volet s'adresse au commerçant qui vient de se lancer. Il lui conseille d'afficher un logo sur sa vitrine, de transmettre chaque mois la liste des transactions à son comptable, de s'inscrire sur la carte et de nous prévenir, pour que nous puissions l'aider.

La comptabilité est souvent ce qui inquiète le plus. Le tutoriel <%= article_link_to(Tutorial, "accounting") %> s'accompagne d'un tableur gratuit.

## Des cartes pour engager la conversation

Un dépliant complet est parfois de trop pour un premier contact. Nous avons donc préparé des cartes d'accroche pour les commerçants et les artisans. Chaque page en contient trois, à imprimer et à découper.

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_9_accroche_pros.pdf"
    class="w-full rounded-lg lg:h-150"
    title="Cartes d'accroche pour les commerçants et artisans"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "/pdfs/Flyers_SDB_2025_V4_9_accroche_pros.pdf", download: true do %>
      Télécharger les <strong>cartes d'accroche</strong> pour les
      <strong>commerçants et artisans</strong>
    <% end %>
  </figcaption>
</figure>

## Un guide consacré à Monero

Pour un commerçant qui veut en savoir plus sur Monero, Schmidt1024 a réalisé un livret illustré, traduit en français. Il complète bien le flyer.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_fr.jpg", alt: "Guide Monero pour les commerçants" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet/src/branch/main/translations/fr/Monero%20pour%20les%20Commer%C3%A7ants.pdf", target: :_blank do %>
      <strong>Monero pour les commerçants</strong> — guide illustré de
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## Ce que le flyer ne fait pas

Six volets ne remplacent pas une formation, et le dépliant n'est pas un conseil en investissement : il le précise lui-même. Il date de mai 2026, et les frais ou les services qu'il cite peuvent avoir changé depuis. Pour prendre le temps de tout comprendre, le tutoriel <%= article_link_to(Tutorial, "crash-course") %> reprend le sujet depuis le début.

## Liens utiles

- [Le flyer au format PDF](/pdfs/Flyers_SDB_2026_V5_1.pdf)
- [Les cartes d'accroche au format PDF](/pdfs/Flyers_SDB_2025_V4_9_accroche_pros.pdf)
- [Le livret de Schmidt1024](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
