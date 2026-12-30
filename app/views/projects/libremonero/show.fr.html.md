Recevoir un paiement en Monero est simple. Savoir lequel de vos vingt clients du jour vient de payer l'est beaucoup moins, car Monero ne montre pas qui envoie l'argent. [LibreMonero](https://libremonero.com), le service de détection des paiements de Sortie de Banque, s'en charge pour les boutiques en ligne : il repère chaque paiement, le rattache à la bonne commande et prévient votre site, sans jamais toucher aux fonds. Cet article explique comment il fonctionne, ce que vous nous confiez et combien il coûte.

<p class="text-center"><%= link_to "Découvrir LibreMonero", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Une adresse par commande

Un portefeuille Monero peut créer autant d'adresses de réception qu'on le souhaite. On les appelle des sous-adresses : elles sont toutes différentes, mais l'argent arrive au même endroit.

LibreMonero en attribue une à chaque commande. Si Alice et Bruno achètent le même article au même moment, chacun voit une adresse différente au moment de payer. Quand un paiement arrive sur celle d'Alice, il n'y a aucun doute : c'est sa commande qui est réglée.

<%= image_tag @record.figure, alt: "Une tablette liste trois commandes, chacune avec son adresse et l'état de son paiement" %>

## Il voit les paiements, mais ne peut pas les dépenser

Un [[Wallet|portefeuille]] Monero possède deux clés. La clé de vue permet de voir les sommes qui arrivent. La clé de dépense permet de les envoyer. LibreMonero ne demande que la première, et la conserve chiffrée.

Vos clients paient donc directement dans votre portefeuille. LibreMonero ne détient jamais l'argent et ne peut ni le bloquer ni le déplacer.

> [!WARNING]
> LibreMonero n'a pas besoin de votre clé de dépense ni de votre [[Seed|phrase de récupération]]. Ne les donnez à personne, même à quelqu'un qui se présente comme notre support technique.

## Le parcours d'un paiement

Votre client valide son panier et obtient l'adresse et le montant à envoyer. Il a une heure pour payer. Dès que la transaction est repérée, en quelques secondes, la commande passe à l'état « détecté ».

Le paiement est ensuite confirmé par le réseau. LibreMonero le considère comme définitif après dix confirmations, soit une vingtaine de minutes. Pour un café, la détection peut suffire. Pour un ordinateur, attendez la confirmation avant d'expédier.

Si le client n'a pas envoyé assez, la commande est signalée comme incomplète et reste surveillée pendant vingt-quatre heures, le temps qu'il envoie la différence.

## L'installer sur son site

Comptez une dizaine de minutes pour la mise en place, sans serveur à administrer. Vous créez un compte, pour lequel un pseudonyme suffit, puis vous indiquez l'adresse et la clé de vue de votre portefeuille. Un tableau de bord affiche ensuite les paiements reçus.

Le plus simple est d'ajouter un bouton de paiement à votre page. Les développeurs disposent aussi d'une [[API]] et de webhooks, des messages envoyés automatiquement à votre site quand un paiement change d'état. Tout est décrit dans la [documentation](https://libremonero.com/docs), et une [démonstration](https://libremonero.com/demo) permet de voir le résultat avant de s'inscrire.

BTCPay Server, l'autre solution libre bien connue, demande d'installer et d'entretenir son propre serveur. Il vous rend plus indépendant, mais réclame plus de travail.

## Les tarifs

LibreMonero ne prend aucune commission sur vos ventes. Vous payez selon le nombre de paiements à détecter. Voici nos offres en décembre 2026 :

|                       | Gratuit         | Pro                             |
| --------------------- | --------------- | ------------------------------- |
| Prix                  | 0 $             | 10 $ par mois ou 80 $ par an    |
| Paiements détectés    | 100 par mois    | 100 000 par mois                |
| Délai de détection    | 5 à 10 secondes | 3 secondes                      |

L'offre gratuite accorde une marge de 50 % en cas de dépassement. Au-delà, vos clients peuvent toujours payer et l'argent arrive bien dans votre portefeuille, mais la détection automatique s'arrête jusqu'au premier du mois suivant. Une offre sur mesure existe pour les volumes plus importants.

## Ce que nous savons de vous

Nous ne demandons pas de [[KYC|vérification d'identité]] et ne conservons pas les adresses [[IP]]. Le service est aussi accessible par [[Tor]].

Il faut toutefois avoir conscience de ce que permet la clé de vue. Celui qui la détient connaît les sommes que vous recevez et leurs dates. Pour limiter ce que vous nous confiez, créez un portefeuille réservé à votre boutique, distinct de celui de votre épargne.

## Qui l'utilise

Notre place de marché, <%= link_to "l'Épicerie Libre", project_path("grocery") %>, encaisse ses paiements avec LibreMonero. Monero Feeder s'en sert aussi. Notre application <%= article_link_to(Project, "open-crypto-portfolio") %> utilise quant à elle son service gratuit de cours pour afficher la valeur de votre épargne.

## Ce qui n'est pas encore prêt

Nous préparons un terminal pour les magasins physiques, ainsi que des extensions pour les outils de création de sites. Nous publierons aussi une édition communautaire au code ouvert. D'ici là, vous devez nous faire confiance sur la façon dont les clés de vue sont conservées.

Si vous encaissez au comptoir, le tutoriel <%= article_link_to(Tutorial, "cryptopayment-for-business") %> présente des solutions déjà utilisables.

## Liens utiles

- [LibreMonero](https://libremonero.com)
- [Démonstration](https://libremonero.com/demo)
- [Documentation](https://libremonero.com/docs)
- [Tarifs](https://libremonero.com/pricing)
- [Aide](https://libremonero.com/help)
