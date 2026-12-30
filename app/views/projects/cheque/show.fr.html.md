Offrir un peu de Monero, de Bitcoin ou de June à quelqu'un qui n'a pas de portefeuille tourne vite au cours d'informatique. Notre [générateur de chèques](https://monero-map.org/cheque) contourne le problème : vous imprimez un chèque en papier, vous le glissez dans une enveloppe, et la personne l'encaisse le jour où elle est prête, en scannant un code QR. Cet article explique comment en préparer un, comment l'encaisser et quelles précautions prendre.

<p class="text-center"><%= link_to "Créer un chèque", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Un portefeuille imprimé sur du papier

Le mot « chèque » décrit bien l'objet, mais pas son fonctionnement. Un chèque bancaire est une promesse : la banque ira chercher l'argent sur votre compte. Ici, l'argent est déjà là. Chaque chèque correspond à un [[Wallet|portefeuille]] tout neuf (Monero, Bitcoin ou June), sur lequel vous envoyez la somme avant de l'offrir.

Le code QR imprimé à droite contient la [[Seed|phrase de récupération]] de ce portefeuille. Les mots sont aussi écrits en dessous, au cas où le code deviendrait illisible. À gauche figurent le montant, la date de création et une ligne « Utilisé le » à remplir.

<figure>
  <%= image_tag @record.figure, alt: "Trois chèques en papier posés sur une table : Monero, Bitcoin et June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Illustration avec des codes factices.
  </figcaption>
</figure>

## Préparer un chèque

Sur la page du générateur, choisissez un modèle : la France, la Suisse, l'Arménie, les États-Unis et le Mexique ont chacun le leur, et la France propose plusieurs versions régionales. Indiquez ensuite la monnaie (Monero, Bitcoin ou June) et le montant, dans cette monnaie ou en euros. La conversion se fait au cours du moment.

Cliquez sur « Générer les chèques », puis envoyez la somme depuis votre propre portefeuille. Pour vous entraîner sans rien dépenser, vous pouvez créer des chèques de test vides. Il ne reste qu'à imprimer la page sur une feuille A4 ordinaire et à découper.

Cette vidéo montre toute l'opération :

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "CRYPTO CHEQUE MONERO - Accélérer l'adoption, du palpable, sans téléphone #MoneroCheque",
created_at: "2024-10-26"
) %>

## L'encaisser

La personne qui reçoit le chèque installe un portefeuille de la monnaie du chèque sur son téléphone, puis restaure celui du chèque à l'aide du code QR ou des mots imprimés. La somme apparaît après la synchronisation.

Conseillez-lui de transférer aussitôt les fonds vers un portefeuille qu'elle a créé elle-même. Tant que l'argent reste sur celui du chèque, quiconque a vu les mots peut le dépenser. Pour créer le sien : <%= article_link_to(Tutorial, "cakewallet-monero") %> (pour Monero) et <%= article_link_to(Tutorial, "crash-course") %> (pour Bitcoin).

> [!WARNING]
> Un chèque se garde comme un billet : celui qui le tient, ou qui l'a pris en photo, peut encaisser la somme. Ne le publiez jamais en ligne et ne l'envoyez pas par messagerie.

## Quand l'utiliser

Le chèque convient bien aux petites sommes et aux premières fois : un anniversaire, un atelier d'initiation, un remerciement à un bénévole. On tient quelque chose dans la main, et la partie technique peut attendre le lendemain.

Pour un paiement courant entre deux personnes déjà équipées, il n'apporte rien. Un envoi direct est plus rapide et plus sûr.

## D'où vient l'idée

Nous n'avons pas inventé le principe. Nous l'avons repris des G-chèques, les chèques en papier à code QR de la communauté de la [[G1|June]], et décliné pour Monero et Bitcoin.

Il ne s'agit pas non plus d'une création de monnaie ou de billets. Le chèque ne fait que transporter des monnaies qui existent déjà.

## Liens utiles

- [Le générateur de chèques](https://monero-map.org/cheque)
- [La démonstration en vidéo](https://www.youtube.com/watch?v=mK3AaPkwxSk)
