Accepter Bitcoin ou Monero dans son commerce est devenu simple ; enregistrer ces paiements dans sa comptabilité l'est beaucoup moins. À quelle valeur inscrire un paiement reçu en [[XMR]] ? Que déclarer quand le cours a changé à la clôture de l'exercice ? Pour répondre à ces questions, le collectif met à disposition un tableur gratuit et open source, relu par un expert-comptable et un commissaire aux comptes, qui calcule les chiffres à transmettre à votre comptable.

> [!NOTE]
> Le tableur est conçu pour les entreprises françaises : SAS, SARL, associations, auto-entreprises et entreprises individuelles. Il facilite le travail de votre expert-comptable, mais ne remplace pas son avis.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## Les principes comptables appliqués

En France, les cryptomonnaies détenues par une entreprise s'inscrivent au compte 522, « jetons numériques ». Chaque paiement reçu y est enregistré à sa valeur en euros le jour de sa réception, et le total de ces entrées constitue votre chiffre d'affaires en cryptomonnaies.

Tant que vous conservez vos cryptomonnaies, aucune plus-value n'est réalisée : la hausse du cours n'a pas d'effet sur votre résultat fiscal. Une plus-value, ou une moins-value, n'apparaît qu'au moment où vous les vendez ou les dépensez. Le tableur la calcule par défaut selon la méthode du coût unitaire moyen pondéré (CUMP), la plus simple et la plus prudente ; la méthode FIFO, « premier entré, premier sorti », est aussi proposée.

À la clôture de l'exercice, le stock de cryptomonnaies est valorisé au plus bas de son coût d'acquisition et de sa valeur de marché au 31 décembre, conformément au principe de prudence.

## Renseigner les paramètres

Le premier onglet, **01_Parametres**, décrit votre situation : le type d'entreprise, l'année fiscale, la méthode de calcul et le cours du Monero et du Bitcoin au 31 décembre, que vous trouverez sur un site comme CoinGecko. Si vous déteniez déjà des cryptomonnaies au 1er janvier, indiquez aussi ce stock initial.

![Paramètres et explications](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_L'onglet des paramètres et les explications destinées au comptable_

## Saisir vos transactions

Si vous encaissez vos paiements avec Bitrequest, importez simplement l'export CSV de l'application dans l'onglet **02_Bitrequest_import**. Pour tout autre portefeuille, comme Cake Wallet, recopiez vos transactions ligne par ligne dans l'onglet **03_Tout_autre_wallet** : le sens de l'opération (reçue ou envoyée), le montant, la cryptomonnaie, sa valeur en euros à la date de la transaction, et si vous le souhaitez les frais, le client et une description.

Saisissez les transactions dans l'ordre chronologique, sur un portefeuille réservé à votre activité professionnelle. Si cette saisie manuelle devient fastidieuse, c'est plutôt bon signe : vous avez assez de clients pour passer à Bitrequest et à son export comptable.

![Import manuel des transactions](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_La saisie manuelle des transactions d'un portefeuille Cake Wallet_

## Transmettre les résultats à votre comptable

Le dernier onglet, **04_Resultats_Comptables**, se remplit tout seul. Il retrace les mouvements du compte 522, les plus-values et moins-values de l'exercice et votre trésorerie en cryptomonnaies. Il indique aussi si votre chiffre d'affaires en cryptomonnaies dépasse le seuil de la franchise de TVA, fixé à 85 800 € en 2025.

Trois montants suffisent à votre comptable pour la liasse fiscale : le chiffre d'affaires en cryptomonnaies, les plus-values imposables et la valeur du stock final au bilan.

![Résultats comptables](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_Les résultats de l'exercice, calculés automatiquement_

## Les limites de la version actuelle

La version 1.2 calcule entièrement les résultats pour Monero ; la prise en charge complète du Bitcoin, dont le stock initial, est en cours d'ajout. Si vous rencontrez un cas que le tableur ne couvre pas, ou si vous souhaitez l'améliorer, n'hésitez pas à contacter le collectif.

<%= render partial: "tutorials/accounting/accounting_download" %>
