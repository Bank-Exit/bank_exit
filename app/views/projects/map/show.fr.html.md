Avoir des bitcoins ou des moneros dans son téléphone, c'est bien. Savoir où les dépenser, c'est mieux. La carte de Sortie de Banque recense les commerces du monde entier qui acceptent [[BTC|Bitcoin]], [[XMR|Monero]] ou la [[G1|June]] : restaurants, hébergements, artisans, professionnels de santé et bien d'autres. Cet article explique comment y trouver une adresse, d'où viennent les informations et comment y ajouter un commerce.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![La carte des commerçants](/pwa/screenshot-wide-fr.jpg)](<%= maps_path %>)

## Trouver un commerce

Si vous savez ce que vous cherchez, tapez un nom, une adresse ou un mot-clé dans la recherche. Sinon, partez des filtres : choisissez un pays, une catégorie d'activité et la monnaie avec laquelle vous voulez payer. La carte propose Bitcoin, Monero et la June, mais aussi l'or et l'argent.

D'autres options affinent la liste. Vous pouvez ne garder que les commerces ouverts en ce moment, ceux qui livrent à domicile, ceux qui ont été ajoutés récemment ou ceux qui ne demandent pas de [[KYC|vérification d'identité]]. Une option écarte aussi les commerces qui n'acceptent Bitcoin que par le réseau [[LN|Lightning]].

Un clic sur un commerce ouvre sa fiche, avec les monnaies acceptées et les informations connues, comme l'adresse ou les horaires. Si la carte ne vous convient pas, les mêmes résultats s'affichent sous forme de grille ou de tableau.

> [!TIP]
> Avant de faire un long trajet, appelez le commerce. Un changement de gérant ou d'habitudes n'est pas toujours signalé tout de suite.

## Emporter la carte avec soi

En voyage, le réseau manque souvent au mauvais moment. Vous pouvez exporter les commerces affichés dans un fichier [[GPX]], puis l'ouvrir dans une application de cartes qui fonctionne sans connexion. La marche à suivre est détaillée dans le tutoriel <%= article_link_to(Tutorial, "import-merchants-in-comaps") %>.

La carte peut aussi s'afficher sur un autre site, par exemple celui d'une association, limitée à un pays ou à une monnaie. Le tutoriel <%= article_link_to(Tutorial, "documentation-embed-map") %> explique comment faire.

## D'où viennent les informations

La carte repose sur [[OSM|OpenStreetMap]], une carte du monde libre que chacun peut compléter, un peu comme Wikipédia. Nous n'avons donc pas de fichier privé de commerçants : nous lisons les données publiques d'OpenStreetMap quatre fois par jour pour mettre la carte à jour.

Ce choix a une conséquence heureuse. Un commerce ajouté pour notre carte profite à toutes les applications qui utilisent OpenStreetMap, et une correction faite ailleurs finit par arriver chez nous.

## Ajouter un commerce

Votre boulanger vient d'accepter son premier paiement en Monero ? Le formulaire <%= link_to "Proposer un commerçant", new_merchant_proposal_path %> permet de le signaler, sans rien connaître à OpenStreetMap. Chaque proposition est relue avant d'être ajoutée. Une fois le commerce inscrit dans OpenStreetMap, il apparaît sur la carte à la mise à jour suivante.

OpenStreetMap n'accepte que les lieux réels. Une activité qui n'existe qu'en ligne ne peut pas y figurer : elle a sa place dans notre annuaire plutôt que sur la carte.

## Vous êtes commerçant

Être sur la carte, c'est être trouvé par des clients qui cherchent précisément un endroit où payer de cette façon. Il faut d'abord pouvoir encaisser : le tutoriel <%= article_link_to(Tutorial, "cryptopayment-for-business") %> reprend les étapes une à une, du portefeuille à la comptabilité. Proposez ensuite votre commerce avec le même formulaire que tout le monde.

Pensez aussi à prévenir les clients qui passent déjà votre porte. <%= link_to "CryptoBox", project_path("cryptobox") %> permet d'imprimer un autocollant pour la vitrine ou la caisse.

## Ce qu'il faut garder en tête

La carte vaut ce que valent les contributions. Certaines régions sont bien couvertes et d'autres presque vides, et une fiche peut avoir vieilli. Si vous constatez une erreur, signalez-la depuis la fiche du commerce : la personne suivante évitera un déplacement inutile.

## Liens utiles

- [La carte des commerçants](<%= maps_path %>)
- [Proposer un commerçant](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
