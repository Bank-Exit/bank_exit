Les classements habituels rangent les cryptomonnaies selon leur valeur sur les marchés. Ils disent combien d'argent y est investi, mais rien de leur usage : combien de commerces les acceptent vraiment ? C'est à cette question que répond [CoinAdoptionScore](https://coinadoptionscore.com), l'indicateur créé par Sortie de Banque. Il compare le nombre de commerces qui acceptent une monnaie à la valeur que lui donne le marché. Cet article explique comment le score est calculé, comment le lire et où sont ses limites.

<p class="text-center"><%= link_to "Consulter le classement", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Le prix ne dit pas tout

La capitalisation d'une cryptomonnaie s'obtient en multipliant son cours par le nombre d'unités en circulation. Elle indique ce que les acheteurs sont prêts à payer, pas ce qu'ils font de leurs pièces. Une monnaie peut valoir des milliards et n'être acceptée nulle part.

Les commerces donnent une autre information. Un restaurateur qui affiche Monero sur sa vitrine a installé un portefeuille et accepte d'être payé ainsi. Cela se compte, et c'est ce que fait CoinAdoptionScore.

## Comment le score est calculé

La formule tient en une ligne : le nombre de commerces, divisé par la capitalisation en milliards de dollars. Prenons une monnaie acceptée par 500 commerces et qui vaut 10 milliards de dollars. Son score est de 50, soit 50 commerces pour chaque milliard.

Plus le score est élevé, plus la monnaie est utilisée au regard de son prix. Une petite monnaie bien implantée chez les commerçants peut ainsi devancer une géante.

Les commerces sont comptés à partir d'[[OSM|OpenStreetMap]], la carte libre sur laquelle repose aussi [notre carte](<%= maps_path %>). Les [[ATM|distributeurs automatiques]] sont exclus, car ils servent à acheter ou à vendre des cryptomonnaies, pas à payer un achat. Les capitalisations viennent de CoinMarketCap.

<%= image_tag @record.figure, alt: "Exemple de calcul : 500 commerces divisés par 10 milliards de dollars donnent un score de 50" %>

## Ce que montre le tableau

Nous suivons une quinzaine de cryptomonnaies. À côté du score, le tableau indique le nombre de commerces, son évolution sur trois mois et la capitalisation. Un graphique retrace la progression dans le temps.

D'autres colonnes évaluent la confidentialité et la souveraineté de chaque monnaie. Celles qui protègent la vie privée par défaut sont distinguées de celles où il faut activer une option.

Toutes les données se téléchargent aux formats [[CSV]] et [[JSON]]. Vous pouvez donc refaire les calculs vous-même, ou en tirer vos propres graphiques.

## Pourquoi seulement ces monnaies

Il existe des milliers de cryptomonnaies, et nous avons fait un tri. Nous retenons des projets dont le code est ouvert et le lancement équitable, et dont le réseau repose au moins en partie sur la [[PoW|preuve de travail]]. C'est un choix assumé, qui explique l'absence de certains noms connus.

## Lire le score avec prudence

Le résultat dépend de deux nombres qui bougent. Si le cours d'une monnaie chute de moitié, son score double sans qu'un seul commerce de plus l'accepte. Regardez donc toujours le nombre de commerces et son évolution, et pas seulement le classement.

Il arrive aussi qu'une donnée manque. En décembre 2026, par exemple, la capitalisation de plusieurs monnaies, dont Bitcoin, n'était pas disponible, et leur score s'affichait à zéro alors que Bitcoin comptait plus de 30 000 commerces. Un zéro ne signifie donc pas toujours que personne n'utilise la monnaie.

Enfin, le score dépend des commerces inscrits sur OpenStreetMap. Ceux que personne n'a signalés ne comptent pas, et le score ne dit rien du nombre de paiements réellement effectués.

> [!WARNING]
> Un bon score ne veut pas dire qu'une monnaie va prendre de la valeur. C'est une mesure d'usage, pas un conseil d'achat.

## Faire progresser la mesure

Si un commerce près de chez vous accepte Bitcoin ou Monero et n'apparaît pas sur la carte, vous pouvez le signaler avec le formulaire <%= link_to "Proposer un commerçant", new_merchant_proposal_path %>. Une fois ajouté à OpenStreetMap, il pourra être compté à son tour.

Notre application <%= article_link_to(Project, "open-crypto-portfolio") %> suit aussi cette adoption : son onglet « News » montre la progression du nombre de commerces, d'après les données d'OpenStreetMap.

## Liens utiles

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
