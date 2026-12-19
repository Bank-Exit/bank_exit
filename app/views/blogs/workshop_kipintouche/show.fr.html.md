Projets européens de type « Chat Control », qui permettraient aux institutions de lire les messages privés, vérification d'identité annoncée en France pour ouvrir un compte sur les réseaux sociaux, pressions croissantes sur les plateformes : nos communications sont de plus en plus exposées. En juillet 2026, l'atelier #KipInTouche a présenté des outils libres pour en reprendre le contrôle, qu'il s'agisse de conversations privées, de groupes ou de publications publiques, sans dépendre d'une juridiction ni d'un acteur unique qui pourrait être contraint de livrer vos données.

Deux familles d'outils y ont été étudiées : les messageries chiffrées, avec Session et Matrix, et les réseaux sociaux décentralisés, avec Nostr et Mastodon. Cet article en reprend l'essentiel.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Atelier anti-censure #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Décentralisé ou fédéré

Avant de choisir un outil, il faut comprendre comment son réseau est organisé, car c'est de là que vient sa résistance à la censure.

Dans un réseau **décentralisé**, comme Session ou Nostr, aucun serveur n'a de rôle particulier : votre compte existe indépendamment de chacun d'eux et survit si l'un ferme. Il n'y a rien à administrer, mais la solidité de l'ensemble dépend de la vitalité du réseau : s'il ne reste plus personne pour faire tourner des nœuds, il s'éteint.

Dans un réseau **fédéré**, comme Matrix ou Mastodon, des serveurs indépendants communiquent entre eux. Votre compte est créé sur l'un d'eux et disparaît avec lui s'il tombe. En contrepartie, vous pouvez faire tourner votre propre serveur et en garder le contrôle complet : la résilience repose alors sur la personne ou le collectif qui l'administre.

| Critère                  | Décentralisé     | Fédéré                     |
| ------------------------ | ---------------- | -------------------------- |
| Dépendance à un serveur  | Aucune           | Lié au serveur choisi      |
| Mise en route            | Rien à gérer     | Un serveur à administrer   |
| Si un nœud/serveur tombe | Le compte survit | Le compte peut disparaître |
| Auto-hébergement         | Pas nécessaire   | Possible et recommandé     |

## Les messageries chiffrées

### Session

Session reprend les principes de chiffrement de Signal, mais sans son point faible : Signal est centralisé et hébergé chez Amazon aux États-Unis, où le Cloud Act permet aux autorités d'exiger l'accès aux données. Session applique au contraire un [[E2EE|chiffrement de bout en bout]] sur un réseau mondial de nœuds, sans serveur central, sans nom de domaine unique et sans juridiction dont il dépendrait. Le couper serait extrêmement difficile pour un censeur.

L'inscription ne demande ni numéro de téléphone ni adresse e-mail. L'application fonctionne sur téléphone comme sur ordinateur, prend en charge les appels audio et chiffre les groupes jusqu'à 50 personnes. Le [tutoriel Session](<%= tutorial_path("session-messaging") %>) détaille son installation.

> [!NOTE]
> La fondation qui maintient Session a connu des difficultés de financement, mais a obtenu de quoi continuer six à douze mois de plus. Même si elle s'arrêtait, le réseau continuerait de fonctionner tant que des nœuds restent actifs, comme Bitcoin fonctionne sans dépendre d'une organisation.

### Matrix et Element

Matrix est un protocole de messagerie fédérée, chiffrée de bout en bout, dont le client le plus connu est Element. Son grand atout est la taille des groupes : un serveur bien dimensionné peut accueillir des salons de plusieurs dizaines de milliers de personnes. Element existe en version web sans installation sur [app.element.io](https://app.element.io), en application de bureau pour Windows, macOS et Linux, et sur mobile sous le nom d'Element X.

Pour créer un compte, on choisit d'abord son **serveur d'accueil**, puis un nom d'utilisateur et un mot de passe robuste, avant de confirmer son adresse e-mail. Au moment des préférences, mieux vaut refuser le partage de données pour limiter les métadonnées.

> [!IMPORTANT]
> Le serveur proposé par défaut, matrix.org, est basé au Royaume-Uni : s'il devait se plier à une injonction, tous ses utilisateurs seraient concernés. Préférez un serveur indépendant, tenu par un collectif ou une association, comme celui de la communauté [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org), ou lancez le vôtre.

Une fois inscrit, on peut rejoindre des salons publics, créer son propre espace public ou privé, et partager son lien de profil pour être contacté. Matrix demande aussi de créer une clé de récupération : conservez-la précieusement, car elle permet de retrouver ses messages sur un nouvel appareil et de révoquer une session compromise, par exemple sur un téléphone volé.

Pour héberger son propre serveur, la communauté met à disposition un script d'installation automatique : il suffit d'indiquer le nom du serveur. Une machine modeste, avec environ 100 Go de disque et 4 Go de mémoire, peut accueillir plusieurs milliers d'utilisateurs, et une simple sauvegarde des fichiers suffit pour migrer vers une autre machine.

## Les réseaux sociaux décentralisés

### Nostr

[[Nostr]] est un protocole de réseau social décentralisé. On y retrouve les usages de Twitter, profils, réactions, partages et commentaires, mais sans serveur central : une fois publié et recopié sur plusieurs [[Relay|relais]], un message devient pratiquement impossible à faire disparaître, y compris pour son auteur. C'est sa principale force face à la censure.

Comme pour l'e-mail, où Thunderbird et Outlook lisent le même protocole, Nostr s'utilise à travers des applications appelées clients :

| Plateforme | Client recommandé                        | Remarque                                                                          |
| ---------- | ---------------------------------------- | --------------------------------------------------------------------------------- |
| Web        | [phoenix.social](https://phoenix.social) | Accès direct, sans compte requis                                                  |
| iPhone     | Damus ou Primal                          | Primal = plus fluide, Damus = plus résilient                                      |
| Android    | Amethyst ou Primal                       | Amethyst = plus lent mais résilient, Primal = fluide mais dépend du cache serveur |

Primal offre l'expérience la plus fluide au quotidien, mais s'appuie sur un serveur de cache ; Amethyst est préférable si la résilience prime. Pour bien démarrer, lisez la [présentation du protocole Nostr](<%= blog_path("nostr-protocol") %>), puis suivez le tutoriel [Débuter sur Nostr avec Snort](<%= tutorial_path("nostr-social-network") %>).

Nostr permet aussi les _zaps_, des micropaiements en Bitcoin via le [[LN|réseau Lightning]] pour soutenir directement un auteur ou un média, sans carte bancaire. La communauté leur préfère Monero pour des raisons de confidentialité, et des clients acceptant les zaps en Monero sont en développement. Enfin, des passerelles relaient sur Nostr les publications de nombreux médias : même si Twitter venait à être bloqué, on pourrait continuer à suivre l'actualité.

Pour retrouver la communauté, cherchez le hashtag [#KipInTouche](https://phoenix.social/t/Kipintouche) dans votre client.

### Mastodon

Mastodon fonctionne sur le même modèle fédéré que Matrix, avec une interface proche de celle de Twitter. On crée son compte sur [mastodon.social](https://mastodon.social) ou sur un autre serveur, puis on choisit une application parmi les nombreux clients disponibles, sur téléphone, sur ordinateur ou sur le web.

Contrairement à une idée reçue, Mastodon n'est pas un espace sans règles : chaque serveur a ses administrateurs, ses modérateurs et sa charte, et peut exclure les comptes abusifs. Les groupes peuvent être publics, sur invitation ou restreints.

> [!IMPORTANT]
> Comme pour Matrix, le choix du serveur est déterminant : mastodon.social dépend d'une juridiction, et une pression légale sur lui toucherait tous ses utilisateurs. L'idéal reste un serveur géré par votre collectif.

### SimpleX, en bonus

SimpleX, une messagerie avancée qui permet de gérer plusieurs identités, a été évoquée en fin d'atelier. La communauté ne la met pas en avant pour une raison simple : multiplier les outils disperse les utilisateurs et empêche chaque plateforme d'atteindre une masse critique.

## Récapitulatif des outils

| Outil                 | Type                                                     | Architecture                                       | Usage                       | Tutoriel                                             |
| --------------------- | -------------------------------------------------------- | -------------------------------------------------- | --------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Messagerie</span>      | <span class="badge badge-info">Décentralisé</span> | 1-to-1 et groupes ≤ 50      | [Lien](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Messagerie</span>      | <span class="badge badge-success">Fédéré</span>    | Groupes larges, scalable    | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Réseau social</span> | <span class="badge badge-info">Décentralisé</span> | Publication incensurable    | [Lien](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Réseau social</span> | <span class="badge badge-success">Fédéré</span>    | Alternative Twitter modérée | /                                                    |
| **SimpleX** _(bonus)_ | <span class="badge badge-primary">Messagerie</span>      | <span class="badge badge-info">Décentralisé</span> | Multi-identités             | /                                                    |

## Par où commencer

Le plus simple est de commencer par Session pour les conversations du quotidien, puisqu'il n'y a rien à administrer, et par Nostr pour suivre et publier l'actualité sans craindre la censure. Matrix prend tout son sens si votre collectif peut faire tourner son propre serveur, et Mastodon si vous cherchez une présence publique avec modération.

Le choix du téléphone compte aussi. Sur iPhone, Apple décide seul des applications autorisées, ce qui en fait une impasse pour qui cherche la résilience. Android est plus ouvert, même si Google commence à restreindre l'installation d'applications hors du Play Store ; l'ordinateur reste la plateforme la plus libre. Dans le même esprit, l'atelier a cité [OnlyOffice](https://www.onlyoffice.com/fr), alternative libre et gratuite à Microsoft Office, ou LibreOffice, à l'interface plus datée.

> [!IMPORTANT]
> L'objectif n'est pas d'utiliser tous ces outils à la fois, mais de converger vers quelques-uns. Si Pierre est sur Session, Paul sur SimpleX et Jacques sur Matrix, personne ne se retrouve : choisissez ensemble.
