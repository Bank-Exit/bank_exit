Une grande partie de nos échanges en ligne passe aujourd'hui par quelques plateformes : réseaux sociaux, messageries, espaces de publication. Elles fixent les règles, gardent nos données et peuvent fermer un compte du jour au lendemain. [[Nostr]] part d'une autre idée : plutôt qu'une plateforme de plus, un protocole ouvert, qui permet de publier et d'échanger sans dépendre d'un serveur ni d'une entreprise. Cet article explique comment il fonctionne, ce qu'il apporte et ce qui lui manque encore.

{{toc}}

## Un protocole, pas une application

Nostr signifie _Notes and Other Stuff Transmitted by Relays_, « des notes et autres choses transmises par des relais ». Ce n'est pas un réseau social, mais un ensemble de règles communes qui permettent à des applications différentes de se comprendre, comme le font [[HTTP]] pour le web ou [[SMTP]] pour l'e-mail. On peut écrire depuis une application Android et être lu par quelqu'un qui utilise un client web, sans que l'une ou l'autre ne contrôle l'ensemble.

Cette séparation entre le protocole et les applications est au cœur du projet. Votre identité et votre réseau ne sont plus liés à un outil : vous pouvez changer d'application sans perdre vos abonnés ni vos publications.

## Pourquoi un nouveau protocole

Sur un réseau social classique, tout passe par le serveur d'une seule entreprise. Elle stocke les données, choisit par ses algorithmes ce que chacun voit, et peut à tout moment modifier ses règles, restreindre un compte ou changer la façon dont les contenus circulent.

```mermaid
flowchart LR
    You["👤 Vous"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Réseau social"]
    direction TB

    P(("Serveur central"))

    DATA["💾 Données"]
    ALGO["🤖 Algorithmes"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

Nostr remplace ce serveur unique par une multitude de **[[Relay|relais]]** indépendants. Chacun choisit son application et les relais auxquels il se connecte ; tant que deux personnes partagent au moins un relais, elles peuvent se lire.

```mermaid
flowchart TB
    You["👤 Vous"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 Application Android <br> (Amethyst)"]
    AppAlice["🍎 Application iOS <br> (Damus)"]
    AppBob["🕸️ Application web <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Réseau Nostr"]
    direction LR
        R1["Relais A"]
        R2["Relais B"]
        R3["Relais C"]
    end

    AppYou --> R1
    AppYou --> R2

    AppAlice --> R2

    AppBob --> R2
    AppBob --> R3

    R1 --- R2
    R2 --- R3
```

## Une identité fondée sur la cryptographie

Nostr ne demande ni adresse e-mail ni mot de passe. Votre identité tient dans une paire de clés. La [[nsec|clé privée]] est votre secret : elle reste sur votre appareil et sert à signer tout ce que vous publiez. La [[npub|clé publique]] est votre identifiant : vous la partagez librement pour que les autres retrouvent votre profil et vérifient que vos messages viennent bien de vous.

Quand vous publiez, votre application signe le message avec votre clé privée, puis l'envoie à vos relais. Ceux-ci ne connaissent jamais cette clé : ils se contentent de stocker et de transmettre des messages déjà signés. L'application de votre lecteur vérifie la signature avec votre clé publique, ce qui garantit que personne n'a pu se faire passer pour vous ni modifier votre texte en chemin.

```mermaid
sequenceDiagram
    participant You as 👤 Vous
    participant YourApp as 📱 Votre application
    participant Relay as 🌐 Relais
    participant AliceApp as 📱 Application d'Alice
    participant Alice as 👩 Alice

    You->>YourApp: Écriture d'un message
    Note over YourApp: 🔐 Clé privée<br/>Conservée uniquement sur votre appareil
    YourApp->>YourApp: Signature du message
    YourApp->>Relay: Publication du message signé
    Relay-->>AliceApp: Transmission du message
    AliceApp-->>Alice: Affichage du message
```

## Événements et relais

Tout ce qui se passe sur Nostr prend la forme d'un **événement** : une publication, une réaction, un abonnement, la mise à jour d'un profil. Chaque événement réunit un auteur, un contenu, une date et une signature, si bien qu'il reste vérifiable où qu'il soit recopié.

Les relais sont les serveurs qui reçoivent, conservent et redistribuent ces événements. N'importe qui peut en faire tourner un, public, privé ou réservé à une communauté, et chaque utilisateur en utilise généralement plusieurs à la fois : si l'un ferme ou le censure, ses messages restent disponibles ailleurs.

## Ce que Nostr apporte

Le premier apport est la portabilité. Parce que votre identité est une clé et non un compte, elle vous suit d'une application à l'autre, avec vos abonnements et votre historique.

Le protocole est aussi entièrement ouvert : chacun peut créer une application, un relais ou un service complémentaire sans demander d'autorisation. Cette liberté a déjà fait naître bien plus que des réseaux sociaux : outils de publication longue, messageries, places de marché, et jusqu'à des paiements en Bitcoin intégrés aux publications. Enfin, l'absence de serveur central rend le réseau difficile à couper ou à censurer dans son ensemble.

## Les limites actuelles

Cette autonomie a un prix. Tout repose sur la clé privée : si vous la perdez, vous perdez votre identité, et si quelqu'un la vole, il peut publier à votre place, sans service client pour vous la rendre.

> [!WARNING]
> Ne partagez jamais votre clé privée, qui commence par `nsec`, et sauvegardez-la hors ligne. Aucun relais ni aucune application ne pourra la récupérer pour vous.

L'expérience reste aussi plus technique qu'un réseau social classique : comprendre les clés et choisir ses relais demande un petit apprentissage. Quant à la modération, il n'existe pas d'autorité centrale pour l'assurer ; ce sont les applications et les relais qui proposent leurs propres filtres, et chaque utilisateur qui choisit ceux qui lui conviennent.

## Nostr parmi les technologies ouvertes

Nostr s'inscrit dans une longue tradition d'outils fondés sur des standards communs plutôt que sur une entreprise :

| Technologie                | Approche                                                    |
| -------------------------- | ----------------------------------------------------------- |
| E-mail                     | Plusieurs fournisseurs compatibles avec un protocole commun |
| Web                        | Des sites indépendants reliés par des standards ouverts     |
| Nostr                      | Des identités et messages échangés via un protocole ouvert  |
| Réseaux sociaux classiques | Une plateforme contrôle généralement les comptes            |

Son avenir dépendra de sa capacité à devenir accessible au grand public sans renoncer à ce qui fait sa force : l'ouverture, la portabilité et le contrôle laissé à l'utilisateur.

## Aller plus loin

Pour passer à la pratique, le tutoriel [Débuter sur Nostr avec Snort](<%= tutorial_path("nostr-social-network") %>) vous accompagne pas à pas : créer votre identité, sauvegarder votre clé privée, choisir vos premiers relais et publier un premier message. Vous pourrez ensuite essayer les autres applications et découvrir un écosystème qui évolue vite.

## Liens utiles

- [Site officiel de Nostr](https://nostr.com/)
- [Ressources sur Nostr](https://nostr.net/)
- [Spécifications du protocole (NIPs)](https://github.com/nostr-protocol/nips)
- [Retrouver ses contacts Twitter présents sur Nostr](https://nostr.directory/)
- Applications : [Primal](https://primal.net/) (web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
