Les plateformes de financement participatif comme Leetchi ou GoFundMe appartiennent à des entreprises privées. Elles peuvent suspendre une collecte qui leur déplaît, exiger des justificatifs ou bloquer l'accès aux fonds, et elles l'ont déjà fait pour des causes pourtant légales. Une cagnotte en Monero échappe à ce risque : les dons arrivent directement sur votre portefeuille, sans intermédiaire financier capable de les retenir. Ce tutoriel vous montre comment en créer une avec **Kuno**, une plateforme open source dédiée.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "Créez une cagnotte INSTOPPABLE en 10 min avec Monero et KUNO !",
created_at: "2024-08-07"
) %>

{{toc}}

## Pourquoi une cagnotte en Monero ?

Avec une cagnotte Monero, chaque don est une transaction envoyée directement à votre adresse. Une fois confirmée, elle ne peut être ni annulée ni bloquée, et aucune entreprise ne détient l'argent à votre place. Kuno ne sert qu'à présenter le projet et à afficher les dons reçus : si le site devenait indisponible, les fonds déjà collectés resteraient sur votre portefeuille, et vos soutiens pourraient continuer à vous envoyer des dons à la même adresse.

Monero ajoute à cette résistance à la censure la confidentialité de ses transactions. Les donateurs restent anonymes, mais vous pouvez prouver les montants reçus et leurs dates, ce qui permet de rendre des comptes sans exposer personne.

## Découvrir Kuno

[Kuno](https://kuno.anne.media/lang/fr) héberge des cagnottes de toutes sortes : documentaires, projets artistiques, initiatives citoyennes, aide humanitaire, traductions ou projets communautaires. Chaque page présente le projet et son porteur, l'objectif financier, l'adresse Monero de réception avec son QR code, et l'historique des dons. Pour participer, un donateur n'a qu'à scanner le QR code ou copier l'adresse depuis son propre portefeuille.

La première cagnotte du collectif, destinée à soutenir des agriculteurs, en donne un bon exemple. Elle a réuni plus de 5,65 [[XMR]] auprès d'une trentaine de contributeurs, soit plusieurs centaines d'euros au cours de l'époque. Sa page détaille l'utilisation prévue des fonds, avec des photos, et chacun peut y suivre l'historique des dons.

## Préparer votre portefeuille Monero

Kuno a besoin de deux informations tirées de votre portefeuille : votre adresse principale, pour recevoir les dons, et votre clé de vue privée, pour les afficher. Si vous n'avez pas encore de portefeuille, suivez d'abord le tutoriel [Installer et utiliser Cake Wallet avec Monero](<%= tutorial_path("cakewallet-monero") %>). Idéalement, créez un portefeuille dédié à la cagnotte, distinct de celui que vous utilisez au quotidien.

### Récupérer votre adresse principale

Dans Cake Wallet, touchez **Recevoir** depuis l'écran principal et copiez votre adresse. Assurez-vous qu'il s'agit bien de l'adresse principale, qui commence par `4`, et non d'une sous-adresse, qui commence par `8` : Kuno ne peut suivre les dons qu'avec l'adresse principale.

### Récupérer votre clé de vue privée

La clé de vue privée permet de voir les paiements reçus par un portefeuille, mais pas de les dépenser. C'est elle qui permet à Kuno de détecter les dons et de calculer le montant collecté, sans jamais pouvoir toucher à vos fonds.

Pour l'afficher dans Cake Wallet, ouvrez les paramètres, allez dans **Sécurité et sauvegarde**, choisissez **Afficher la phrase secrète et les clés** et entrez votre code PIN. Faites défiler la page jusqu'à la ligne `Secret view key` et copiez uniquement cette clé.

> [!CAUTION]
> Ne communiquez jamais votre [[Seed|phrase de récupération]] ni votre clé de dépense privée (`Secret spend key`), à Kuno comme à qui que ce soit : elles donnent un accès complet à vos fonds.

## Créer la cagnotte

Rendez-vous sur [Kuno](https://kuno.anne.media/lang/fr) et cliquez sur **Start a Kuno**. Commencez par le titre, puis la description, qui fera l'essentiel de la confiance que vous accorderont les donateurs. Expliquez qui vous êtes, pourquoi vous lancez cette collecte, comment l'argent sera utilisé et ce que vous espérez accomplir. Indiquez aussi comment vous contacter ou vérifier votre identité, par exemple en renvoyant vers votre site ou vos réseaux si vous avez déjà une communauté. Des images, des mots-clés et des liens de contact complètent la page.

Fixez ensuite l'objectif, en Monero. Mieux vaut un montant réaliste : une première cagnotte qui atteint son but rassure les contributeurs et donne de l'élan aux suivantes.

Renseignez enfin votre adresse Monero, votre clé de vue privée et un mot de passe. L'adresse e-mail est facultative, mais elle vous permettra de modifier la cagnotte plus tard et de recevoir une notification à chaque don. Cliquez sur **Start** : votre cagnotte est en ligne.

## Recevoir et suivre les dons

Votre page affiche désormais le QR code, l'adresse, l'objectif et la progression de la collecte. Pour donner, vos soutiens ouvrent leur portefeuille Monero, scannent le QR code, choisissent un montant et envoient la transaction. Grâce à la clé de vue privée, chaque don apparaît automatiquement sur la cagnotte.

Kuno ne voit en revanche que les paiements entrants : les dépenses que vous faites depuis ce portefeuille restent privées. Si vous souhaitez rendre compte de l'utilisation des fonds, publiez vous-même des nouvelles du projet dans la description.

## Les bonnes pratiques

Une cagnotte réussie repose sur la confiance. Gardez votre phrase de récupération hors ligne, utilisez un portefeuille dédié à la collecte, expliquez clairement l'usage des fonds et donnez aux contributeurs des moyens de vérifier qui vous êtes. Vous reprenez ainsi le contrôle du financement de vos projets, sans intermédiaire capable de les arrêter.
