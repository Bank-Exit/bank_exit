Pour recevoir un don ou un paiement en cryptomonnaie, il suffit d'une adresse. Encore faut-il la montrer : près de cent caractères recopiés au bas d'une page n'inspirent pas confiance, et personne ne les tapera à la main. [CryptoBox](https://monero-map.org/crypto_box), notre outil libre, transforme cette adresse en une bannière propre, avec un code QR, à coller sur une vitrine ou à placer sur un site. Cet article montre comment créer la vôtre et l'utiliser.

<p class="text-center"><%= link_to "Créer ma bannière", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Autocollant ou bannière de don

CryptoBox produit deux types de visuels. Le premier est un autocollant pour les commerçants, à poser sur la porte ou près de la caisse, pour que les clients sachent qu'ils peuvent payer ainsi. Le second est une bannière de don, pour une association, un créateur ou un projet libre.

Dans les deux cas, vous choisissez entre Monero, Bitcoin et la [[G1|June]]. Une bannière correspond à une seule monnaie. Si vous en acceptez plusieurs, créez-en une pour chacune.

[![Trois autocollants CryptoBox pour Monero, Bitcoin et June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Créer la vôtre

Sélectionnez la monnaie, puis collez votre adresse de réception. Vous la trouverez dans votre [[Wallet|portefeuille]], sur l'écran qui sert à recevoir un paiement. Si vous n'en avez pas encore, commencez par le tutoriel <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Vous pouvez ensuite indiquer un nom ou un pseudonyme, ainsi que l'adresse d'un site ou un e-mail de contact. La bannière apparaît avec son code QR, et vous pouvez l'imprimer ou l'enregistrer sous forme d'image.

> [!TIP]
> Avant d'imprimer, scannez le code avec un autre téléphone et envoyez-vous une toute petite somme. Une erreur dans l'adresse se corrige facilement à l'écran, beaucoup moins sur cinquante autocollants.

## L'afficher sur un site

Pour un site web, CryptoBox fournit un code HTML à copier et à coller, accompagné de l'image. Une version plus simple ne contient que l'image et l'adresse. Une fois en place, la bannière ne dépend plus de CryptoBox : si l'outil disparaissait, la vôtre continuerait de fonctionner.

L'argent arrive directement dans votre portefeuille. CryptoBox n'encaisse rien et ne prélève rien, puisqu'il se contente de mettre en forme votre adresse.

## Une adresse visible par tous

Une adresse affichée en public peut être lue par n'importe qui, et les trois monnaies ne réagissent pas de la même façon. Avec Bitcoin et la June, les transactions sont traçables : quiconque connaît l'adresse peut consulter les sommes reçues. Avec Monero, ces informations restent illisibles. Si vous préférez ne pas exposer le total de vos dons, choisissez Monero.

## Utiliser l'outil sans connexion

Le [code source](https://github.com/Bank-Exit/Crypto_Box_sticker) est public, sous la licence libre AGPL-3.0. Vous pouvez en télécharger l'archive, la décompresser et ouvrir le fichier `index.html` dans votre navigateur : CryptoBox se lance alors depuis votre propre ordinateur.

## Ce qu'il ne fait pas

CryptoBox affiche une adresse, rien de plus. Il ne calcule pas de montant, ne prévient pas quand un paiement arrive et ne dit pas quel client a payé. Pour une boutique en ligne, ce suivi est le travail de <%= article_link_to(Project, "libremonero") %>. Pour un commerce, le tutoriel <%= article_link_to(Tutorial, "cryptopayment-for-business") %> présente les outils d'encaissement.

L'interface n'existe pour le moment qu'en français. Nous prévoyons de la traduire en anglais.

## Liens utiles

- [CryptoBox](https://monero-map.org/crypto_box)
- [Code source](https://github.com/Bank-Exit/Crypto_Box_sticker)
