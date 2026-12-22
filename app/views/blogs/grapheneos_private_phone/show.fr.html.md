Votre téléphone sait où vous dormez, qui vous appelez, ce que vous achetez et à quelle heure vous vous levez. Sur un Android classique, une bonne partie de ces informations part chez Google ; sur un iPhone, Apple décide seul de ce que vous avez le droit d'installer. [GrapheneOS](https://grapheneos.org) propose une troisième voie : un Android [[FOSS]], débarrassé de Google et renforcé en sécurité, qui s'installe depuis un simple navigateur. Cet article explique ce qu'il change, sur quels téléphones il fonctionne, comment l'installer, et ce à quoi il faut renoncer. Il approfondit l'étape du téléphone, la plus avancée de l'article <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## Votre téléphone en sait trop

Un téléphone Android acheté en magasin n'est pas seulement un téléphone : c'est aussi un capteur au service de Google. Les services Google, préinstallés et impossibles à désinstaller, ont un accès privilégié au système. Ils transmettent régulièrement votre position, la liste de vos applications, vos recherches ou vos contacts, même quand vous n'utilisez aucune application de Google. Le fabricant du téléphone ajoute souvent ses propres applications, qui collectent elles aussi des données.

GrapheneOS remplace tout ce logiciel par un système qui ne contient aucun service Google et ne transmet rien sans votre accord.

```mermaid
---
title: 📱 Android classique
---
flowchart LR
    P["📱 Votre téléphone"]
    G["🏢 Services Google<br/>préinstallés"]
    D1["📍 Position"]
    D2["📇 Contacts"]
    D3["📦 Applications<br/>utilisées"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ Avec GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Votre téléphone", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 Applications isolées,<br/>autorisées une à une"]
    N["🌐 Seulement ce<br/>que vous autorisez"]

    P --> A
    A --> N
```

## GrapheneOS en quelques mots

GrapheneOS est un système d'exploitation pour smartphone, construit à partir de la version libre d'Android publiée par Google. Ses développeurs en retirent tout ce qui appartient à Google, puis le renforcent : ils corrigent des failles, durcissent les protections du système et ajoutent des réglages de confidentialité qu'Android n'offre pas.

Le projet est porté par une fondation à but non lucratif basée au Canada et financé par des dons. Son code est public et libre : chacun peut vérifier ce qu'il fait. L'interface reste celle d'Android : on retrouve un écran d'accueil, des notifications et des réglages familiers, et la plupart des applications fonctionnent comme avant.

> [!NOTE]
> GrapheneOS n'est pas un téléphone, mais un logiciel qui remplace le système d'origine. On l'installe sur un téléphone compatible, aujourd'hui un Google Pixel : un paradoxe qui fait sourire, mais une fois GrapheneOS installé, Google n'a plus accès à l'appareil.

## Ce que GrapheneOS change au quotidien

### Une vie privée sous votre contrôle

GrapheneOS ajoute des permissions qu'Android ne propose pas, pour décider précisément de ce que chaque application peut faire :

- **Réseau** : vous pouvez interdire à une application tout accès à Internet. Un clavier, une calculatrice ou une application de notes n'en ont aucun besoin.
- **Capteurs** : l'accéléromètre ou la boussole, souvent accessibles sans rien demander, peuvent être bloqués.
- **Contacts et fichiers limités** : au lieu de donner accès à tout votre carnet d'adresses ou à toutes vos photos, vous choisissez quelques contacts ou quelques dossiers. L'application pense avoir accès à tout, mais ne voit que ce que vous avez choisi de lui montrer.

### Des profils pour cloisonner sa vie

Un téléphone GrapheneOS peut contenir plusieurs **profils**, comme plusieurs téléphones dans un seul. Chaque profil a ses propres applications, ses fichiers et ses comptes, sans aucun accès aux autres. On peut par exemple garder un profil principal sans aucune application de Google, et un second profil pour les quelques applications qui en ont besoin.

```mermaid
---
title: Un téléphone, deux profils cloisonnés
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Votre téléphone GrapheneOS", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Profil<br/>principal"]
    SECOND["🧳 Second<br/>profil"]
    M1["💬 Signal"]
    M2["🪙 Portefeuille<br/>Monero"]
    M3["🗺️ CoMaps"]
    S1["🧩 Google Play<br/>en bac à sable"]
    S2["🏦 Application<br/>bancaire"]
    S3["🚆 Application<br/>de transport"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

Les deux profils ne partagent rien : une application du second profil ne peut ni lire vos messages ni connaître vos contacts du profil principal.

### Une sécurité renforcée

GrapheneOS protège aussi le téléphone contre les attaques et les accès physiques :

- les **mises à jour de sécurité** sont publiées rapidement et s'installent automatiquement en arrière-plan ;
- le téléphone **redémarre seul** après 18 heures sans déverrouillage, par défaut : vos données repassent alors dans leur état le plus protégé, ce qui complique beaucoup l'extraction d'un téléphone volé ou saisi ;
- le **port USB-C** peut refuser toute connexion de données quand l'écran est verrouillé ;
- un **code de contrainte** optionnel efface tout le téléphone s'il est saisi à la place du code habituel ;
- sur les Pixel 8 et suivants, une protection matérielle de la mémoire bloque toute une famille de failles utilisées par les logiciels espions.

## Et les applications ?

La question revient toujours : « Est-ce que mes applications vont marcher ? » La réponse est oui pour la grande majorité, avec quelques exceptions à connaître.

### Où trouver ses applications

- La **boutique de GrapheneOS** fournit quelques applications essentielles, dont Google Play en bac à sable, décrit ci-dessous.
- [F-Droid](https://f-droid.org) propose uniquement des logiciels libres, sans publicité ni pistage.
- [Accrescent](https://accrescent.app), la boutique recommandée par GrapheneOS et disponible dans la sienne, vérifie la signature et l'origine de chaque application. Encore en version alpha, elle ne propose pour l'instant qu'un petit catalogue.
- [Zapstore](https://zapstore.dev) est une boutique décentralisée, bâtie sur [[Nostr]] : chaque application y est signée par son développeur, avec sa clé Nostr.
- **Aurora Store** donne accès au catalogue du Play Store sans compte Google.

### Google Play, mais en bac à sable

Certaines applications ne fonctionnent pas sans les services de Google, pour recevoir des notifications par exemple. GrapheneOS permet d'installer Google Play dans un [[Sandbox|bac à sable]], comme une **application ordinaire**, sans aucun privilège : elle n'a accès qu'à ce que vous lui autorisez, comme n'importe quelle autre application. Installé dans un second profil, Google Play ne voit même rien de votre profil principal.

### Les applications bancaires et le paiement sans contact

C'est la principale limite, et elle concerne directement la sortie de la banque. La plupart des applications bancaires fonctionnent, mais certaines vérifient que le téléphone utilise le système certifié par Google, et refusent de s'ouvrir sur GrapheneOS. La communauté tient à jour une [liste des applications bancaires compatibles](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/) : consultez-la avant de vous lancer.

Le paiement sans contact avec Google Wallet ne fonctionne pas, car Google le réserve aux systèmes qu'il certifie. Une carte bancaire, des espèces ou un paiement en cryptomonnaies restent des alternatives simples.

> [!TIP]
> Pour vos cryptomonnaies, GrapheneOS est un excellent choix : un portefeuille comme Cake Wallet s'installe depuis Accrescent ou depuis son propre dépôt F-Droid, et vous pouvez lui retirer toute permission inutile. Vous pouvez aussi le relier à votre propre [[Node|nœud]], comme l'explique le tutoriel <%= article_link_to(Tutorial, "monero-node-easymonerod") %>.

## Quel téléphone choisir

GrapheneOS fonctionne aujourd'hui uniquement sur les téléphones **Google Pixel**. Ce choix n'a rien d'idéologique : ce sont les seuls téléphones du marché qui permettent d'installer un autre système tout en conservant toutes les protections matérielles, notamment le verrouillage du démarrage et la puce de sécurité.

GrapheneOS suit le calendrier de mises à jour de Google. Mieux vaut donc choisir un modèle récent, encore suivi plusieurs années :

| Modèle             | Mises à jour jusqu'en | Conseil                                 |
| ------------------ | --------------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Terminées             | À éviter, sauf pour tester              |
| Pixel 6a           | 2027                  | À éviter, suivi bientôt terminé         |
| Pixel 7, 7 Pro, 7a | 2027 à 2028           | Bon d'occasion, mais suivi plus court   |
| Pixel 8, 8 Pro, 8a | 2030 à 2031           | Bon compromis, protection de la mémoire |
| Pixel 9, 9 Pro, 9a | 2031 à 2032           | Recommandé, le 9a pour un petit budget  |
| Pixel 10, 10 Pro   | 2032                  | Recommandé, le suivi le plus long       |

Les modèles « a » sont les moins chers, et un Pixel d'occasion en bon état convient parfaitement. Évitez en revanche les téléphones vendus par certains opérateurs, notamment américains, dont le démarrage est verrouillé et empêche l'installation.

Le Pixel 10a est lui aussi pris en charge. Les Pixel 11 le sont déjà, mais de façon encore expérimentale.

Le choix va s'élargir : en mars 2026, Motorola a annoncé un partenariat avec GrapheneOS. Les premiers modèles compatibles sont attendus en 2027, avec sept ans de mises à jour.

## L'installation, étape par étape

GrapheneOS s'installe depuis le site officiel, avec un **installateur web** qui fonctionne dans Chrome, Chromium, Edge ou Brave, et un câble USB. Firefox ne convient pas, car il ne sait pas communiquer avec un appareil branché en USB. Il n'y a aucune ligne de commande à taper : la page vous guide à chaque étape.

> [!WARNING]
> L'installation efface tout le contenu du téléphone. Sauvegardez vos photos, vos contacts et vos fichiers, et surtout la [[Seed|phrase de récupération]] de vos portefeuilles, avant de commencer.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Préparer le téléphone"]
    direction LR
        A["⚙️ Activer le<br/>déverrouillage OEM"]
        B["🔌 Brancher le téléphone<br/>à l'ordinateur"]
        C["🔓 Déverrouiller le<br/>démarrage"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ Installer GrapheneOS"]
    direction LR
        D["💾 Installer GrapheneOS<br/>depuis le navigateur"]
        E["🔒 Reverrouiller<br/>le démarrage"]
        F["📱 Configurer<br/>le téléphone"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

Le [[Bootloader|démarrage]] est le programme qui lance le système à l'allumage du téléphone. Le déverrouiller permet d'installer GrapheneOS ; le **reverrouiller ensuite est indispensable** : c'est ce qui garantit, à chaque démarrage, que le système n'a pas été modifié. Le [guide officiel](https://grapheneos.org/install/web) détaille chaque étape, en anglais.

Une fois installé, GrapheneOS se met à jour seul, comme un téléphone ordinaire. Il ne reste qu'à installer ses applications et à régler leurs permissions.

## Une affaire française

En novembre 2025, deux articles du _Parisien_ ont présenté GrapheneOS comme un outil prisé des trafiquants de drogue, et une procureure a laissé entendre que le projet pourrait être poursuivi s'il ne coopérait pas avec la justice. Les développeurs ont répondu en retirant tous leurs serveurs de France.

Cet épisode rappelle un débat ancien : un outil qui protège la vie privée de tous peut aussi servir à quelques-uns pour échapper à la loi, comme les espèces, le chiffrement ou le secret de la correspondance. GrapheneOS n'offre aucun accès privilégié à la police, ni à personne d'autre, et c'est précisément ce qui le rend fiable pour un journaliste, un militant, une victime de harcèlement ou simplement quelqu'un qui refuse d'être suivi. Utiliser GrapheneOS est parfaitement légal.

## Les limites à connaître

GrapheneOS protège mieux, mais il demande quelques renoncements.

- **Seulement des Pixel.** Il faut acheter un téléphone de Google, en attendant les modèles Motorola.
- **Certaines applications refusent de fonctionner**, surtout des applications bancaires ou de paiement, et le paiement sans contact Google Wallet est impossible.
- **Il faut faire des choix.** Les permissions et les profils sont puissants, mais demandent de réfléchir à ce que chaque application doit pouvoir faire.
- **Pas de support commercial.** L'aide passe par la documentation et le [forum](https://discuss.grapheneos.org) de la communauté, en anglais.

## Les alternatives à GrapheneOS

GrapheneOS n'est pas le seul Android sans Google. Les alternatives sont plus simples ou fonctionnent sur plus de téléphones, mais elles protègent moins bien contre les attaques. /e/OS et iodéOS sont construits à partir de LineageOS, et remplacent les services de Google par **microG**, une réécriture libre qui suffit à la plupart des applications pour recevoir leurs notifications ou se localiser, sans compte Google.

### /e/OS, l'Android prêt à l'emploi

Créé par le Français Gaël Duval, fondateur de la distribution Linux Mandrake, [/e/OS](https://e.foundation) vise d'abord la simplicité. Son entreprise, Murena, vend des téléphones où il est déjà installé, notamment des Fairphone, que Fairphone propose aussi dans sa propre boutique : on l'allume et on s'en sert, comme un téléphone ordinaire. Murena propose aussi un compte optionnel, avec une messagerie, un agenda et un espace de stockage en ligne, pour remplacer Gmail et Google Drive d'un seul geste.

Sa fonction **Advanced Privacy** bloque les pisteurs dans les applications, peut masquer votre adresse IP en passant par [[Tor]] et donner une fausse position aux applications qui la demandent sans raison. En contrepartie, le démarrage ne peut être reverrouillé que sur quelques modèles, avec les versions officielles du système.

### iodéOS, le bloqueur de pistage intégré

Développé par iodé, une entreprise française, [iodéOS](https://iode.tech) ressemble à /e/OS. Son point fort est un **bloqueur de publicités et de pisteurs** intégré au système : il agit dans toutes les applications et affiche, application par application, les connexions qu'il a bloquées. On mesure vite combien un téléphone ordinaire bavarde en arrière-plan.

iodé vend aussi des téléphones où il est préinstallé, neufs ou reconditionnés, dont des Fairphone. L'entreprise reverrouille le démarrage dès que le modèle le permet, ce qui n'est pas le cas de tous.

### LineageOS, pour prolonger un ancien téléphone

[LineageOS](https://lineageos.org) est le projet communautaire sur lequel reposent les deux précédents, successeur de CyanogenMod. Il fonctionne sur des centaines de modèles, y compris des téléphones que leur fabricant ne met plus à jour depuis longtemps : c'est la meilleure façon de donner une seconde vie à un appareil qui dort dans un tiroir.

Il ne contient aucun service Google, ni microG par défaut, et son installation passe par des lignes de commande. Surtout, le démarrage reste déverrouillé sur la plupart des modèles : LineageOS protège bien votre vie privée face à Google, beaucoup moins face à quelqu'un qui aurait le téléphone entre les mains.

### Comment choisir

- Pour la **meilleure protection**, y compris en cas de vol ou de saisie, choisissez GrapheneOS sur un Pixel.
- Pour un téléphone **prêt à l'emploi**, sans rien installer, achetez un appareil sous /e/OS ou iodéOS.
- Pour **recycler un ancien téléphone** qui n'est pas un Pixel, installez LineageOS.

| Système                              | Téléphones               | Points forts                                     |
| ------------------------------------ | ------------------------ | ------------------------------------------------ |
| [GrapheneOS](https://grapheneos.org) | Pixel, bientôt Motorola  | Le plus sécurisé, profils et permissions avancés |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, autres | Vendu préinstallé, d'origine française           |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, autres | Français, bloqueur de pistage intégré            |
| [LineageOS](https://lineageos.org)   | Très nombreux modèles    | Prolonge la vie des anciens téléphones           |

## Aller plus loin

GrapheneOS est sans doute l'étape la plus efficace pour protéger sa vie privée au quotidien : le téléphone est l'appareil qui en sait le plus sur nous, et c'est aussi celui avec lequel on paie de plus en plus. Il complète naturellement la démarche présentée dans l'article <%= article_link_to(Blog, "degafamisation") %>.

Une fois votre téléphone installé, suivez le tutoriel <%= article_link_to(Tutorial, "cakewallet-monero") %> pour y gérer vos moneros, en toute discrétion.

## Liens utiles

- [Site officiel de GrapheneOS](https://grapheneos.org)
- [Guide d'installation web](https://grapheneos.org/install/web)
- [Fonctionnalités de GrapheneOS](https://grapheneos.org/features)
- [Forum de la communauté](https://discuss.grapheneos.org)
- [Compatibilité des applications bancaires](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
