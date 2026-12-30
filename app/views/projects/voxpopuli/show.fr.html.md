Une association doit choisir son prochain projet, une copropriété hésite entre deux devis, une équipe veut fixer la date de sa prochaine réunion. On finit souvent par voter à main levée, sous le regard des autres, ou avec un sondage en ligne dont on ignore ce qu'il enregistre. Avec [Vox Populi](https://vote.libre-market.com), l'outil de vote de Sortie de Banque, vous organisez un vote anonyme auquel chacun participe depuis son téléphone, sans créer de compte. Cet article présente son fonctionnement, ses garanties et les cas où il vaut mieux garder l'urne en carton.

<p class="text-center"><%= link_to "Ouvrir Vox Populi", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## En salle ou à distance

En réunion, l'organisateur projette la question sur un écran. Les participants scannent un code QR, votent sur leur téléphone, et les résultats s'affichent en direct. Aucune application n'est à installer.

À distance, un lien suffit. Chacun vote quand il le peut, jusqu'à la clôture. Cette formule convient aux sujets du quotidien, quand il serait excessif de réunir tout le monde.

Nous l'avons pensé pour les associations, les copropriétés, les communes, les coopératives, les syndicats et les écoles, mais rien n'empêche de s'en servir pour choisir un restaurant.

<%= image_tag @record.figure, alt: "Une tablette affiche les résultats d'un vote en direct, entourée de deux téléphones de participants" %>

## Organiser un vote

Seul l'organisateur a besoin d'un compte. Un pseudonyme, une adresse e-mail et un mot de passe suffisent. Il rédige sa question, choisit la façon de voter, puis partage le lien ou le code QR. Pour contrôler qui participe, il peut distribuer des codes d'invitation qui ne servent qu'une fois.

À la clôture, Vox Populi produit un procès-verbal accompagné de son [[Hash|empreinte]]. Si quelqu'un modifie le document par la suite, l'empreinte ne correspond plus.

## Choisir la bonne façon de voter

La manière de compter change parfois le résultat. Vox Populi propose donc quatre méthodes :

- **Le vote à la majorité** est le plus connu : une personne, un choix.
- **Le vote par approbation** permet de cocher toutes les options qui conviennent. Il est pratique pour fixer une date.
- **Le jugement majoritaire** consiste à attribuer une mention à chaque proposition.
- **Le vote par note** consiste à donner des points à chaque proposition.

Les deux dernières aident à repérer la proposition qui convient au plus grand nombre lorsque les avis sont partagés.

Dans tous les cas, le vote blanc est compté à part.

## Comment l'anonymat est protégé

Un vote en ligne doit résoudre une contradiction : vérifier que vous avez le droit de voter, sans savoir ce que vous avez voté. Vox Populi utilise pour cela la signature aveugle. L'idée est celle d'une enveloppe doublée de papier carbone : on la tamponne sans l'ouvrir, et le tampon s'imprime sur le bulletin. Le serveur valide ainsi votre bulletin sans pouvoir le relier à vous. La technique suit une norme publique, la [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Nous n'enregistrons pas non plus les adresses [[IP]], et le site n'utilise aucun pisteur.

## Un code ouvert

Le [code source](https://gitlab.com/bank_exit/vox-populi) est public, sous la licence libre AGPL-3.0. Une organisation qui ne veut dépendre de personne peut [[Self-hosting|installer Vox Populi sur son propre serveur]].

Le service est gratuit et financé par des dons en cryptomonnaies. Le nombre de places offertes est toutefois limité.

## Ce qu'il faut savoir avant de s'en servir

Vox Populi est encore en version de test. Dans un vote ouvert à tous par un simple lien, rien ne garantit pour l'instant qu'une personne ne vote qu'une fois. Si ce point compte pour vous, utilisez les codes d'invitation. Un registre public des bulletins, qui permettrait à chacun de refaire le décompte, est prévu mais n'est pas encore disponible.

> [!WARNING]
> Pour une décision cruciale, nous recommandons nous-mêmes une urne physique et un dépouillement à la main.

## Aller plus loin

Le mieux est de commencer par un vote sans enjeu : le lieu du prochain repas, par exemple. Vous verrez vite si l'outil convient à votre groupe, et vos remarques nous seront utiles tant que le projet est en test.

## Liens utiles

- [Vox Populi](https://vote.libre-market.com)
- [Les principes du projet](https://vote.libre-market.com/principes)
- [Pour qui ?](https://vote.libre-market.com/pour-qui)
- [Soutenir le projet](https://vote.libre-market.com/soutenir)
- [Code source](https://gitlab.com/bank_exit/vox-populi)
