Nos e-mails, nos photos, nos documents, nos déplacements et nos conversations passent pour la plupart par une poignée d'entreprises américaines, les [[GAFAM]]. Leurs services sont pratiques et souvent gratuits, mais ce confort a un prix : nos données nourrissent leur modèle économique, nos usages dépendent de leurs conditions, et un compte peut être fermé du jour au lendemain, sans recours. Le collectif invite à sortir de la banque pour reprendre la main sur son argent ; la même logique vaut pour la vie numérique. Dégafamiser, c'est remplacer ces services, un par un, par des alternatives qui respectent votre vie privée et vous laissent maître de vos outils.

{{toc}}

## Pourquoi reprendre la main

Le premier enjeu est la **vie privée**. Un service gratuit se rémunère le plus souvent en exploitant les données de ses utilisateurs : contenu des e-mails analysé, historique de navigation, localisation, carnet d'adresses. Ces informations servent à cibler la publicité, mais elles peuvent aussi être transmises aux autorités. Aux États-Unis, le Cloud Act permet ainsi d'exiger d'une entreprise américaine les données qu'elle héberge, même sur des serveurs situés en Europe.

Le deuxième est la **dépendance**. Quand tous vos fichiers, vos contacts et vos accès à d'autres services reposent sur un seul compte, sa suspension suffit à vous couper d'une grande partie de votre vie. Les conditions d'utilisation peuvent changer, un service peut devenir payant ou disparaître, et vous n'avez pas votre mot à dire.

Le troisième est collectif : la **souveraineté**. Un pays, une entreprise ou une association dont les outils dépendent de quelques sociétés étrangères ne contrôle ni la disponibilité de ces outils, ni le sort de ses données. Choisir des [[FOSS|logiciels libres]] et des hébergeurs indépendants, c'est contribuer à un numérique plus divers et plus résistant.

## Libre, open source, gratuit : ce qui les distingue

Ces mots reviennent sans cesse quand on cherche une alternative, et ils sont souvent confondus.

Un logiciel **libre** garantit quatre libertés à ses utilisateurs : l'utiliser pour n'importe quel usage, étudier son code, le modifier et le redistribuer, y compris pour en tirer un revenu. Ces libertés empêchent un éditeur de vous enfermer : si le projet change de cap, d'autres peuvent reprendre son code et le poursuivre. Firefox, LibreOffice ou Signal sont libres.

**Open source** désigne en pratique les mêmes logiciels, sous les mêmes licences. Le terme met en avant une méthode de développement ouverte, là où « libre » insiste sur la liberté des utilisateurs. Il est pourtant souvent employé à tort : un code simplement publié n'est pas open source si sa licence interdit de le réutiliser.

**Gratuit** ne parle que du prix. Chrome, Gmail ou WhatsApp sont gratuits mais fermés : impossible de vérifier ce qu'ils font de vos données, qui sont justement leur moyen de paiement. À l'inverse, un logiciel libre peut être payant ou proposer une offre payante, comme Bitwarden ou Proton.

**Non commercial** qualifie une licence qui rend le code lisible et modifiable, mais en interdit l'usage commercial sans l'accord de l'éditeur. Le logiciel n'est alors ni libre ni open source, puisque l'une des libertés manque : c'est le cas d'[Anytype](https://anytype.io), une application chiffrée de notes et de bases de données personnelles.

| Type                 | <div class="text-center">Utiliser pour tout usage</div>                                                                                                 | <div class="text-center">Étudier le code</div>                                                                               | <div class="text-center">Modifier</div>                                                                                                            | <div class="text-center">Redistribuer</div>                                                                                                        | Prix              | Exemples                      |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------- | ----------------------------- |
| Libre                | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                            | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                       | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                       | Gratuit ou payant | Firefox, LibreOffice, Signal  |
| Open source          | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                            | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                       | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div>                       | Gratuit ou payant | Brave, Bitwarden, Proton Mail |
| Non commercial       | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Non,</span> pas d'usage commercial</div>      | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui,</span> sans en tirer profit</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Oui,</span> sans en tirer profit</div> | Gratuit ou payant | Anytype                       |
| Propriétaire gratuit | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Non,</span> aux conditions de l'éditeur</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Non</span></div>   | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Non</span></div>                         | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Non</span></div>                         | Gratuit           | Chrome, WhatsApp, Gmail       |

## Les alternatives, de la plus simple à la plus avancée

Inutile de tout changer en un week-end : une transition trop brutale décourage vite. Les alternatives ci-dessous sont classées de la plus simple à la plus avancée, et dans chaque usage, la plus accessible est citée en premier. Les premières étapes se font en quelques minutes, sans rien perdre ; les dernières demandent un peu de temps et de technique.

| Difficulté                                                 | Service des GAFAM                 | Alternatives                                  |
| ---------------------------------------------------------- | --------------------------------- | --------------------------------------------- |
| <span class="badge badge-soft badge-success">Facile</span> | Google Search                     | DuckDuckGo, Startpage, SearXNG                |
| <span class="badge badge-soft badge-success">Facile</span> | Chrome, Edge, Safari              | Brave, Firefox, LibreWolf, Tor Browser        |
| <span class="badge badge-soft badge-success">Facile</span> | Google Traduction                 | Traduction de Firefox, LibreTranslate         |
| <span class="badge badge-soft badge-success">Facile</span> | WhatsApp, Messenger               | Signal, Session, Matrix                       |
| <span class="badge badge-soft badge-success">Facile</span> | Facebook, X, Instagram            | Mastodon, Nostr                               |
| <span class="badge badge-soft badge-success">Facile</span> | Google Maps, YouTube              | CoMaps, OsmAnd, NewPipe, FreeTube             |
| <span class="badge badge-soft badge-warning">Moyen</span>  | Gmail, Outlook                    | Proton Mail, Tuta                             |
| <span class="badge badge-soft badge-warning">Moyen</span>  | Une seule adresse e-mail partout  | Alias de Proton ou Tuta, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Moyen</span>  | Gestionnaire de Google ou d'Apple | Bitwarden, KeePassXC                          |
| <span class="badge badge-soft badge-warning">Moyen</span>  | Google Drive, OneDrive, iCloud    | Proton Drive, Nextcloud                       |
| <span class="badge badge-soft badge-warning">Moyen</span>  | Google Docs, Microsoft 365        | CryptPad, OnlyOffice, LibreOffice             |
| <span class="badge badge-soft badge-warning">Moyen</span>  | ChatGPT, Gemini, Copilot          | LM Studio, Ollama, avec Mistral ou Qwen       |
| <span class="badge badge-soft badge-error">Avancé</span>   | Android de Google, iOS            | /e/OS, GrapheneOS, LineageOS                  |
| <span class="badge badge-soft badge-error">Avancé</span>   | Windows, macOS                    | Linux Mint, Ubuntu, Fedora, Omarchy           |
| <span class="badge badge-soft badge-error">Avancé</span>   | Cloud des GAFAM                   | Nextcloud, Immich, Vaultwarden                |

### Le moteur de recherche

<span class="badge badge-soft badge-success">Facile</span>

C'est le changement le plus simple : un réglage dans votre navigateur. Google enregistre chacune de vos recherches et s'en sert pour vous profiler. [DuckDuckGo](https://duckduckgo.com) ne conserve pas votre historique et s'utilise exactement comme Google. [Startpage](https://www.startpage.com) affiche des résultats de Google sans lui transmettre votre identité, et Brave Search s'appuie sur son propre index. Les plus curieux peuvent essayer SearXNG, un métamoteur libre que l'on peut même héberger soi-même.

### Le navigateur web

<span class="badge badge-soft badge-success">Facile</span>

Le navigateur voit tout ce que vous faites en ligne : les sites visités, les formulaires remplis, les mots de passe saisis. Chrome est pourtant conçu par la plus grande régie publicitaire du monde, et Edge par Microsoft ; tous deux sont liés au compte de leur éditeur.

Le plus simple est [Brave](https://brave.com) : bâti sur la base libre de Chrome, il en garde l'apparence et importe vos favoris, mais bloque d'emblée les publicités et les traqueurs. Vous pouvez désactiver ses fonctions liées aux cryptomonnaies et à l'intelligence artificielle si elles ne vous servent pas. [Firefox](https://www.mozilla.org/fr/firefox/) est le principal navigateur libre qui ne repose pas sur le moteur de Google ; il demande un peu de réglage, comme activer la protection renforcée contre le pistage et ajouter l'extension uBlock Origin. [LibreWolf](https://librewolf.net) en est une version déjà configurée pour la vie privée. Enfin, le navigateur [[Tor]] fait transiter votre connexion par plusieurs relais pour masquer votre adresse IP ; plus lent, il est réservé aux usages qui demandent l'anonymat.

Firefox et LibreWolf traduisent aussi les pages directement sur votre ordinateur, sans les envoyer à un serveur. Pour un texte, [LibreTranslate](https://libretranslate.com) remplace Google Traduction : ce traducteur libre s'utilise en ligne ou s'héberge soi-même.

### Les conversations et les réseaux sociaux

<span class="badge badge-soft badge-success">Facile</span>

WhatsApp chiffre le contenu des messages, mais Meta collecte les métadonnées : qui parle à qui, quand et combien de fois. Signal est l'alternative la plus facile à adopter : il s'utilise comme WhatsApp, avec votre numéro de téléphone. [Session](<%= tutorial_path("session-messaging") %>) va plus loin en ne demandant même pas de numéro, et Matrix convient aux grands groupes, voire à un collectif qui veut son propre serveur. Tous trois sont [[E2EE|chiffrés de bout en bout]].

Une messagerie n'a d'intérêt que si vos proches l'utilisent : proposez-leur d'installer la même application et aidez-les à faire le pas.

Pour publier et suivre l'actualité, Mastodon ressemble à X et s'utilise avec un simple compte. [[Nostr]] demande de gérer une clé privée, mais aucune plateforme ne peut y supprimer votre compte. L'article sur l'[atelier #KipInTouche](<%= blog_path("workshop-kipintouche") %>) compare ces outils en détail.

### Les cartes et la vidéo

<span class="badge badge-soft badge-success">Facile</span>

Il suffit d'installer une application. Les cartes libres d'[[OSM|OpenStreetMap]] sont souvent plus détaillées que celles de Google, surtout pour les chemins et les commerces de proximité. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), très simple, et OsmAnd, plus complet, les utilisent hors connexion, sans vous localiser pour le compte d'un tiers.

Pour regarder YouTube sans compte ni pistage, NewPipe sur Android et FreeTube sur ordinateur font office de clients. PeerTube, une plateforme vidéo fédérée que chacun peut héberger, permet aussi de publier ses propres vidéos.

### La messagerie électronique

<span class="badge badge-soft badge-warning">Moyen</span>

Changer d'adresse e-mail demande un peu plus d'organisation, car c'est elle qui permet de récupérer les mots de passe de presque tous vos comptes. [Proton Mail](https://proton.me/mail), basé en Suisse, et [Tuta](https://tuta.com), basé en Allemagne, chiffrent vos messages et ne lisent pas leur contenu. Tous deux proposent aussi un agenda et des contacts chiffrés, qui remplacent Google Agenda.

Pour changer sans rien perdre, gardez quelque temps votre ancienne adresse et redirigez-la vers la nouvelle, le temps de mettre à jour vos comptes et de prévenir vos correspondants.

Profitez-en pour ne plus donner la même adresse à tout le monde. Utilisée partout, elle permet de recouper vos comptes d'un service à l'autre, et la moindre fuite de données la livre aux spammeurs. Un alias est une adresse de substitution qui transfère les messages vers votre vraie boîte : vous en créez un par site, et vous le désactivez s'il commence à recevoir du spam, sans toucher au reste. Le plus simple est d'utiliser les alias intégrés à Proton ou à Tuta ; des services dédiés comme [SimpleLogin](https://simplelogin.io), rattaché à Proton, ou [addy.io](https://addy.io), open source, les génèrent en un clic depuis le navigateur.

### Les mots de passe

<span class="badge badge-soft badge-warning">Moyen</span>

Confier ses mots de passe au navigateur de Google ou au trousseau d'Apple renforce encore la dépendance à leur compte. [Bitwarden](https://bitwarden.com), libre, synchronise vos mots de passe entre tous vos appareils et importe ceux de Chrome en quelques clics. [KeePassXC](https://keepassxc.org) stocke tout dans un fichier chiffré que vous gardez vous-même ; c'est vous qui le synchronisez et le sauvegardez.

### Le stockage et les documents

<span class="badge badge-soft badge-warning">Moyen</span>

Déplacer ses fichiers prend du temps, surtout s'ils sont nombreux. Proton Drive est l'option la plus simple, chiffrée de bout en bout, dans le même compte que Proton Mail. [Nextcloud](https://nextcloud.com) remplace Google Drive, mais aussi l'agenda, les contacts et la galerie photo : ouvrez un compte chez un hébergeur de confiance ou installez-le sur votre propre serveur si vous êtes à l'aise avec la technique.

Pour les documents, [CryptPad](https://cryptpad.org) permet de rédiger à plusieurs, en ligne et sans rien installer, des textes et des tableurs chiffrés, à la manière de Google Docs. Sur l'ordinateur, [OnlyOffice](https://www.onlyoffice.com/fr), proche de Microsoft Office, et [LibreOffice](https://fr.libreoffice.org) le remplacent sans abonnement.

### L'intelligence artificielle

<span class="badge badge-soft badge-warning">Moyen</span>

Chaque question posée à ChatGPT, Gemini ou Copilot part sur les serveurs de leur éditeur, avec ce qu'elle révèle de votre santé, de votre travail ou de vos projets. La seule façon de garder ces échanges pour soi est de faire tourner le modèle sur sa propre machine : rien ne sort de chez vous, et l'assistant fonctionne même hors connexion.

Le plus simple est d'installer [LM Studio](https://lmstudio.ai), qui télécharge un modèle et l'utilise comme un ChatGPT, sans compte ni ligne de commande. Les modèles dits ouverts publient leurs poids, souvent sous licence libre, mais rarement les données qui ont servi à les entraîner : ceux de Mistral, une entreprise française, ou Qwen, d'Alibaba, plus performant mais discret sur les sujets sensibles pour Pékin. Comptez un ordinateur récent avec au moins 16 Go de mémoire ; une bonne carte graphique accélère nettement les réponses, et les petits modèles restent moins pertinents que les grands services en ligne.

Pour y accéder depuis tous vos appareils, [Ollama](https://ollama.com) fait tourner le modèle sur un serveur, à la maison ou sur un [[VPS]], et [Open WebUI](https://openwebui.com) lui donne une interface web à la manière de ChatGPT. Sans carte graphique, un VPS se contente toutefois de petits modèles, et ceux qui en ont une coûtent cher à louer.

### Le téléphone

<span class="badge badge-soft badge-error">Avancé</span>

Le smartphone est l'appareil qui en sait le plus sur nous. Un Android classique envoie en permanence des données à Google, et un iPhone vous rend entièrement dépendant des choix d'Apple, qui décide seul des applications autorisées. Changer le système d'un téléphone est une étape plus technique : elle efface son contenu, et mieux vaut la faire sur un appareil sauvegardé, voire de rechange.

Le plus simple est d'acheter un téléphone vendu avec [/e/OS](https://e.foundation), un Android d'origine française débarrassé des services Google. [GrapheneOS](https://grapheneos.org), plus sécurisé, s'installe depuis un simple navigateur, mais principalement sur les téléphones Pixel, ce qui ne manque pas d'ironie : une fois installé, Google n'y a plus accès. L'article <%= article_link_to(Blog, "grapheneos-private-phone") %> détaille ses protections, le choix du téléphone et son installation. [LineageOS](https://lineageos.org) fonctionne sur de nombreux modèles, mais son installation demande davantage de manipulations.

Les applications s'installent ensuite depuis Aurora Store, qui donne accès au catalogue du Play Store sans compte Google, ou depuis [F-Droid](https://f-droid.org), qui ne propose que des logiciels libres.

### L'ordinateur

<span class="badge badge-soft badge-error">Avancé</span>

Windows et macOS peuvent laisser place à Linux. [Linux Mint](https://linuxmint.com), dont l'interface rappelle celle de Windows, est la distribution la plus accueillante pour débuter ; Ubuntu et Fedora sont d'autres choix répandus. On peut d'abord essayer Linux Mint depuis une clé USB, sans rien installer. Pour les plus à l'aise avec le clavier, [Omarchy](https://omarchy.org) propose un bureau moderne et entièrement configuré, piloté par des raccourcis plutôt qu'à la souris. Linux redonne aussi une seconde vie aux ordinateurs que Windows juge trop anciens.

### Le serveur à la maison

<span class="badge badge-soft badge-error">Avancé</span>

Dernière étape, héberger soi-même ses services : vos fichiers, vos photos ou votre assistant d'IA restent alors physiquement chez vous. Sur un petit ordinateur dédié, comme un mini-PC, vous pouvez installer des applications comme Nextcloud pour les fichiers, Immich pour les photos, Vaultwarden pour les mots de passe, Ollama et Open WebUI pour l'IA, ou un [[Node|nœud]] Bitcoin.

Un serveur à la maison reste allumé en permanence et dépend de votre connexion : prévoyez une sauvegarde de vos données sur un autre support.

## Adopter une bonne hygiène numérique

Changer d'outils ne suffit pas si l'on continue à semer ses données partout. Quelques réflexes, valables quels que soient vos logiciels, réduisent nettement les traces que vous laissez : créer un alias e-mail par site, fermer les comptes que vous n'utilisez plus, éviter les services qui exigent une pièce d'identité, se faire livrer en point relais, ou couper l'accès des applications au micro, à la caméra et à la position.

L'article <%= article_link_to(Blog, "digital-hygiene") %> détaille ces habitudes et indique par où commencer.

## Les limites à connaître

Dégafamiser demande un effort. Certaines alternatives sont moins polies que les services des GAFAM, et s'auto-héberger implique de maintenir son serveur, de faire ses sauvegardes et ses mises à jour. Passer par un hébergeur associatif ou un service payant mais respectueux est souvent un bon compromis. Le coût est d'ailleurs un bon signe : un service que vous payez a moins de raisons de vous vendre.

L'objectif n'est pas la pureté, mais l'autonomie : chaque service remplacé réduit votre exposition et votre dépendance. Garder un compte Google pour un usage précis, tout en ayant repris le reste en main, vaut bien mieux que de ne rien changer.

## Aller plus loin

Sortir des GAFAM et sortir de la banque relèvent du même mouvement : reprendre le contrôle des outils dont on dépend au quotidien. Pour continuer, découvrez comment [communiquer en privé avec Session](<%= tutorial_path("session-messaging") %>), [débuter sur Nostr](<%= tutorial_path("nostr-social-network") %>) ou [utiliser un portefeuille Monero](<%= tutorial_path("cakewallet-monero") %>).

## Liens utiles

- [Dégooglisons Internet, de Framasoft](https://degooglisons-internet.org)
- [Privacy Guides, comparatif d'outils respectueux de la vie privée](https://www.privacyguides.org/fr/)
- [AlternativeTo, pour trouver une alternative à un logiciel](https://alternativeto.net)
