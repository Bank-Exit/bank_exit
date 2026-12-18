Laisser ses cryptomonnaies sur une plateforme d'échange revient à les confier à un tiers, qui peut geler un compte, faire faillite ou transmettre vos données. Ce tutoriel vous montre comment reprendre la main avec **Cake Wallet**, un [[Wallet|portefeuille non custodial]] gratuit et open source : vous y créez votre propre portefeuille Monero, vous sauvegardez votre [[Seed|phrase de récupération]], puis vous apprenez à recevoir, envoyer, acheter et dépenser vos [[XMR]].

> [!IMPORTANT]
> Ce tutoriel reprend la vidéo « Vivre sans banque ! » du collectif. Comptez environ un quart d'heure, en suivant les étapes sur votre téléphone.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: 'Tutoriel "Vivre sans banque !" en 15 Min - Cake Wallet et Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## Pourquoi un portefeuille non custodial ?

Un portefeuille non custodial est un portefeuille dont vous êtes seul à détenir les clés privées. Personne d'autre ne peut bloquer vos fonds ni vous demander de justifier une dépense : l'application se contente de signer, sur votre téléphone, les transactions que vous décidez d'envoyer. C'est tout le sens de l'adage « pas vos clés, pas vos cryptos ».

Cette liberté a une contrepartie : la sécurité de vos fonds repose sur vous. Il n'y a pas de service client pour réinitialiser un mot de passe, et c'est pourquoi la sauvegarde de la phrase de récupération, décrite plus bas, est l'étape la plus importante de ce tutoriel.

Quatre applications sont utilisées dans la vidéo :

| Application | Utilité                                                        |
| ----------- | -------------------------------------------------------------- |
| Cake Wallet | Portefeuille Monero et Bitcoin                                 |
| Relai       | Achat de Bitcoin vers un portefeuille non custodial            |
| BTC Map     | Carte des commerces acceptant Bitcoin                          |
| Bitrefill   | Cartes cadeaux d'enseignes classiques payées en cryptomonnaies |

## Installer Cake Wallet

Téléchargez l'application depuis le site officiel, [cakewallet.com](https://cakewallet.com), qui renvoie vers les différentes sources d'installation. Sur Android, vous avez le choix entre Google Play, F-Droid et le fichier APK téléchargé directement : ces deux dernières options vous évitent de dépendre du magasin d'applications de Google. Cake Wallet existe aussi sur iPhone et sur ordinateur.

> [!WARNING]
> Installez Cake Wallet uniquement depuis les liens de son site officiel. De fausses applications de portefeuille circulent régulièrement sur les magasins d'applications pour voler les fonds de leurs utilisateurs.

## Créer votre portefeuille Monero

À l'ouverture de l'application, acceptez les conditions d'utilisation, choisissez **Créer un nouveau portefeuille**, puis définissez un code PIN. Ce code ne protège que l'accès à l'application sur votre téléphone : il ne permet pas de restaurer le portefeuille. Choisissez-en un différent de celui qui déverrouille votre téléphone, pour qu'une personne qui vous l'aurait vu taper ne puisse pas ouvrir aussi votre portefeuille.

Cake Wallet gère plusieurs cryptomonnaies. Sélectionnez **Monero (XMR)**, donnez un nom à votre portefeuille, puis choisissez le format de la phrase de récupération. La vidéo utilise le format **Legacy de 25 mots** en français, le plus répandu parmi les portefeuilles Monero.

## Sauvegarder votre phrase de récupération

Cake Wallet affiche ensuite votre phrase de récupération de 25 mots. Ces mots sont votre portefeuille : ils permettent de le restaurer sur un nouveau téléphone, après une perte, un vol ou une panne. À l'inverse, quiconque les connaît peut vider vos fonds sans jamais toucher à votre téléphone.

Recopiez-les à la main, sur papier, dans l'ordre, et vérifiez chaque mot. Pour des montants importants, une plaque métallique gravée résiste mieux au feu et à l'eau, et plusieurs copies rangées dans des lieux différents vous protègent d'un sinistre.

> [!CAUTION]
> Ne prenez jamais votre phrase de récupération en photo ou en capture d'écran, ne la stockez pas dans un cloud ou un gestionnaire de notes, et ne la communiquez à personne, pas même à quelqu'un qui se présente comme le support de Cake Wallet.

## Afficher les montants en euros

Par défaut, Cake Wallet peut afficher la contre-valeur de votre solde en dollars. Pour passer en euros, ouvrez les paramètres, allez dans **Affichage** et sélectionnez **EUR** comme devise.

## Recevoir des Monero

Pour recevoir un paiement, touchez **Recevoir** : l'application affiche votre adresse Monero sous forme de texte et de QR code. Les deux représentent la même adresse ; transmettez l'une ou l'autre à la personne qui doit vous payer, en copiant l'adresse ou en lui faisant scanner le QR code.

Le paiement apparaît dans l'application peu après son envoi, mais il doit encore être confirmé par le réseau Monero. Le solde correspondant reste indisponible pendant une vingtaine de minutes, le temps que la transaction soit inscrite dans plusieurs blocs.

## Envoyer des Monero

Pour payer, touchez **Envoyer**, puis saisissez l'adresse du destinataire ou, mieux, scannez son QR code : une adresse Monero compte près d'une centaine de caractères, et une erreur de saisie est vite arrivée. Indiquez ensuite le montant, ajoutez une note si vous le souhaitez, et validez.

Les frais de transaction de Monero sont faibles, généralement de l'ordre de quelques centimes. Cake Wallet vous permet d'augmenter la priorité de la transaction, et donc ses frais, si vous êtes pressé.

> [!TIP]
> Avant d'envoyer un paiement, vérifiez que l'application est bien synchronisée avec le réseau. Un portefeuille qui n'est pas à jour peut afficher un solde inexact ou ne pas parvenir à envoyer la transaction.

## Acheter du Monero avec des euros

Cake Wallet permet d'acheter du Monero sans quitter l'application. Touchez **Acheter**, choisissez l'un des prestataires proposés et le montant souhaité, puis effectuez le virement bancaire demandé. Votre adresse Monero est renseignée automatiquement : les XMR arrivent directement dans votre portefeuille.

Ces prestataires prélèvent en général entre 1 et 3 % de frais, et ils peuvent exiger une vérification d'identité ([[KYC]]) selon le montant. Si vous préférez éviter cette vérification, le tutoriel [Acheter du Monero sans KYC](<%= tutorial_path("monero-nokyc") %>) présente une autre méthode.

## Dépenser vos Monero

Le plus simple pour dépenser vos XMR est de payer directement un commerçant qui les accepte. La [carte de Sortie de Banque](<%= maps_path %>) recense les commerces qui acceptent Monero ou Bitcoin, près de chez vous comme en ligne.

Si aucun commerce n'est encore à votre portée, des services comme Bitrefill vendent des cartes cadeaux et des recharges de nombreuses enseignes classiques, payables en cryptomonnaies.

## Les bonnes pratiques de sécurité

Une fois votre portefeuille en place, quelques habitudes suffisent à le garder sûr : conservez votre phrase de récupération hors ligne, vérifiez l'adresse du destinataire avant chaque envoi, et mettez l'application à jour régulièrement. Gardez sur votre téléphone ce que vous accepteriez de perdre, comme l'argent d'un porte-monnaie, et n'utilisez jamais un portefeuille dont vous ne détenez pas les clés.

Vous disposez maintenant d'un portefeuille Monero personnel, avec lequel vous pouvez recevoir, envoyer, acheter et dépenser des XMR sans dépendre d'aucun intermédiaire. La souveraineté financière commence par là : le contrôle de vos propres clés.
