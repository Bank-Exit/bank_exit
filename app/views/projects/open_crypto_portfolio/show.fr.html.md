Quand on commence à épargner en Monero ou en Bitcoin, on finit vite par ouvrir un tableur ou une application pour savoir combien on possède, à quel prix on a acheté et ce que cela vaut aujourd'hui. CoinGecko et CoinMarketCap, par exemple, rattachent la liste de vos avoirs à un compte, lié à votre adresse e-mail. [Open Crypto Portfolio](https://libremonero.com/portfolio), l'application de suivi de Sortie de Banque, fait le même travail sans compte, et sans que vos données quittent votre appareil. Cet article présente ce qu'il permet de faire, comment il protège votre vie privée et comment bien l'utiliser.

<p class="text-center"><%= link_to "Ouvrir Open Crypto Portfolio", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Une liste qui ne regarde que vous

Un suivi d'épargne paraît anodin. C'est pourtant l'un des documents les plus sensibles que l'on puisse tenir : il dit exactement ce que vous possédez. Reliée à un nom, à un e-mail ou à un numéro de téléphone, cette liste devient précieuse pour un escroc, et une fuite de données ne se rattrape pas.

Open Crypto Portfolio règle la question à la source : la liste n'est jamais envoyée. Vos transactions, vos montants et vos notes sont enregistrés dans votre navigateur ou votre téléphone, et c'est là que se font tous les calculs. L'application n'utilise Internet que pour demander des informations publiques, comme les cours du marché ou les actualités, sans rien dire de ce que vous possédez.

<%= image_tag @record.figure, alt: "Une tablette affiche la valeur d'une épargne en Monero, Bitcoin, or et argent, à côté d'un téléphone verrouillé par un code" %>

## Ce qui le distingue de CoinGecko ou CoinMarketCap

CoinGecko et CoinMarketCap proposent eux aussi un suivi gratuit. La différence se joue sur ce qu'ils apprennent de vous. Voici ce qu'annoncent leurs pages officielles et leurs politiques de confidentialité, consultées en décembre 2026 :

<div class="comparison-table">

|                         | Open Crypto Portfolio    | CoinGecko                | CoinMarketCap            |
| ----------------------- | ------------------------ | ------------------------ | ------------------------ |
| Compte                  | ✅ Aucun                 | ❌ Demandé               | ❌ Obligatoire           |
| Vos avoirs              | ✅ Sur votre appareil    | ❌ Liés à votre compte   | ❌ Liés à votre compte   |
| Adresse IP              | ✅ Non conservée         | ❌ Collectée             | ❌ Collectée             |
| Pistage                 | ✅ Aucun                 | ❌ Mesure d'audience     | ❌ Cookies publicitaires |
| Plusieurs appareils     | ⚠️ Sauvegarde à importer | ✅ Automatique           | ✅ Automatique           |
| Suivi d'un portefeuille | ⚠️ Saisie ou fichier CSV | ✅ Proposé               | ✅ Par adresse publique  |

</div>

Les deux dernières lignes montrent l'autre côté de la balance : ces services retrouvent votre suivi sur tous vos appareils, et peuvent suivre un portefeuille sans que vous ayez à tout saisir. En contrepartie, votre liste est rattachée à un compte, et CoinMarketCap indique traiter l'adresse publique et les transactions du portefeuille que vous lui confiez.

Nous avons fait le choix inverse. Open Crypto Portfolio vous demande un peu plus d'efforts, mais il n'y a ni compte à pirater, ni fichier de clients qui puisse fuiter.

## Un carnet, pas un portefeuille

Le mot « [[Portfolio|portfolio]] » peut induire en erreur. Open Crypto Portfolio n'est pas un [[Wallet|portefeuille]] : il ne contient pas de cryptomonnaies, et ne peut ni en recevoir ni en envoyer. C'est un carnet dans lequel vous notez vos achats, vos ventes et vos échanges, pendant que vos fonds restent là où ils sont. Si vous n'avez pas encore de portefeuille, commencez par le tutoriel <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> L'application n'a jamais besoin de votre [[Seed|phrase de récupération]] ni de vos clés privées. Si quelqu'un vous les demande en son nom, c'est une arnaque.

## Suivre son épargne au quotidien

L'écran des cours affiche Monero, Bitcoin, l'or et l'argent, avec des graphiques qui vont d'une semaine à l'historique complet. Vous pouvez y ajouter d'autres cryptomonnaies. Dès la première transaction enregistrée, l'application calcule votre prix d'achat moyen, votre gain ou votre perte, et retrace l'évolution de votre épargne.

Rien n'oblige à tout mélanger. Vous pouvez tenir plusieurs portfolios, par exemple un pour l'épargne de long terme et un autre pour les dépenses courantes, et passer des avoirs de l'un à l'autre. Chacun dispose d'un espace de notes, bien utile pour se rappeler, deux ans plus tard, pourquoi on avait fait tel choix. Et si vous utilisiez déjà CoinMarketCap, vous pouvez importer votre historique au format [[CSV]].

Des alertes peuvent vous signaler un mouvement de prix important. Leur nombre est volontairement plafonné chaque semaine : l'application privilégie le long terme aux mouvements de la journée.

L'application s'intéresse aussi à l'usage réel des cryptomonnaies. Son onglet « News » suit la progression de leur adoption par les commerces, d'après les données d'[[OSM|OpenStreetMap]], sur lesquelles repose également [notre carte](<%= maps_path %>). Un autre onglet compare les façons de conserver une phrase de récupération, du papier à la plaque de métal.

## D'où viennent les cours

Par défaut, l'application ne contacte qu'un seul service : l'[[API]] de notre service <%= article_link_to(Project, "libremonero") %>, qui ne demande ni compte ni clé et ne garde aucune trace des adresses [[IP]].

D'autres sources existent, comme CoinGecko, pour les monnaies que LibreMonero ne propose pas ou lorsqu'il ne répond plus. Elles ne sont jamais utilisées sans votre accord, car ces services voient votre adresse IP et les monnaies que vous demandez.

Au premier lancement, l'application vous demande comment vous connecter, et n'envoie rien avant votre réponse. Le mode automatique, celui que nous recommandons, passe par [[Tor]] quand c'est possible, et se connecte normalement sinon. Le mode direct n'essaie pas Tor. Le mode « Tor uniquement » est le plus strict : si Tor n'est pas disponible, aucun cours ne s'affiche, plutôt que de révéler votre adresse.

## Installer l'application

Sur ordinateur, il n'y a rien à installer : ouvrez [l'application web](https://libremonero.com/portfolio/web/) dans votre navigateur habituel ou dans Tor Browser. Certains navigateurs proposent aussi de l'installer ou de l'ajouter à l'écran d'accueil. Elle se lance alors comme un logiciel ordinaire, et s'ouvre même sans connexion.

Sur Android, une application dédiée ajoute les notifications en arrière-plan. Nous recommandons de l'installer depuis la [page officielle](https://libremonero.com/portfolio) en passant par Obtainium, qui se charge des mises à jour, mais vous pouvez aussi télécharger directement le fichier [[APK]]. Elle se passe des services de Google, et fonctionne donc sur les téléphones décrits dans l'article <%= article_link_to(Blog, "grapheneos-private-phone") %>.

Les plus autonomes peuvent enfin [[Self-hosting|héberger la version web eux-mêmes]] : elle tient dans un simple dossier de fichiers, sans base de données.

## Prendre un bon départ

Avant de saisir votre première transaction, définissez un code de verrouillage et activez le chiffrement dans les paramètres. Ils sont facultatifs, mais sans eux, toute personne qui utilise votre appareil peut ouvrir l'application et lire vos montants. Retenez bien ce code : personne ne pourra le réinitialiser pour vous, et sans lui, vos données chiffrées sont perdues.

Saisissez ensuite vos achats, en indiquant pour chacun la date, la quantité et le prix payé. Si vous en avez beaucoup, commencez par les plus importants, et complétez au fil du temps.

Terminez par une sauvegarde chiffrée, exportée depuis les paramètres et rangée ailleurs que sur le même appareil.

> [!TIP]
> Refaites une sauvegarde après chaque série de transactions. Comme rien n'est conservé en ligne, un téléphone perdu ou un navigateur dont on efface les données emporte tout votre historique avec lui.

## Un logiciel que l'on peut vérifier

Promettre de respecter la vie privée ne coûte rien ; encore faut-il pouvoir le vérifier. Le [code source](https://gitlab.com/bank_exit/open_crypto_portfolio) d'Open Crypto Portfolio est public, sous la licence libre AGPL-3.0, et chaque version est publiée avec son [[Hash|empreinte]]. Il suffit de la comparer à celle du fichier que vous avez téléchargé pour savoir s'il a été modifié. L'aide de l'application affiche aussi cette empreinte, mais calculez-la plutôt vous-même : une copie modifiée pourrait afficher n'importe quoi.

L'application est gratuite, sans publicité ni achat intégré, et vit de dons en Monero. Le service de cours est quant à lui financé par les commerçants qui utilisent LibreMonero pour encaisser leurs paiements.

## Ce qu'il faut accepter en échange

Cette discrétion demande un peu plus de travail. L'application ne se connecte ni à vos portefeuilles ni aux plateformes d'échange : en dehors de l'import CSV, c'est à vous de noter chaque opération. Elle ne synchronise pas non plus vos appareils entre eux. Pour retrouver votre suivi sur votre téléphone, il faut exporter une sauvegarde depuis l'ordinateur, puis l'importer.

C'est le prix d'un outil qui ne sait rien de vous.

## Aller plus loin

Le plus simple est d'essayer : [ouvrez l'application](https://libremonero.com/portfolio/web/), ajoutez une transaction et voyez si l'outil vous convient. Les idées, les signalements de problèmes et les contributions sont les bienvenus sur GitLab.

Et si vous voulez appliquer la même logique au reste de votre vie numérique, l'article <%= article_link_to(Blog, "degafamisation") %> passe en revue les alternatives aux services des géants du web.

## Liens utiles

- [Page officielle d'Open Crypto Portfolio](https://libremonero.com/portfolio)
- [Application web](https://libremonero.com/portfolio/web/)
- [Code source](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [Liste des serveurs contactés par l'application](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md)
- Suivi et compte : [aide de CoinGecko](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [guide de CoinMarketCap](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Politiques de confidentialité comparées : [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
