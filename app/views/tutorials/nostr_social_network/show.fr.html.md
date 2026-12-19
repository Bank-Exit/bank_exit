[[Nostr]] est un protocole ouvert sur lequel reposent des réseaux sociaux décentralisés. Vos publications ne sont pas stockées par une entreprise, mais diffusées sur des [[Relay|relais]], des serveurs que n'importe qui peut faire tourner : si l'un d'eux les supprime, elles restent disponibles sur les autres. Votre compte, lui, n'est qu'une paire de clés cryptographiques, que vous seul contrôlez. Ce tutoriel vous accompagne dans vos premiers pas avec **Snort**, un client Nostr qui fonctionne directement dans le navigateur.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - le twitter décentralisé incensurable !",
created_at: "2024-08-17"
) %>

{{toc}}

## Créer votre compte sur Snort

Rendez-vous sur [snort.social](https://snort.social) et cliquez sur **S'inscrire**. L'inscription se déroule en quelques écrans, et les étapes sont très proches sur la plupart des autres clients Nostr.

![Accueil Snort](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Commencez par choisir un pseudonyme, puis un avatar.

![Création du compte](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Choix de l'image](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

Snort vous propose ensuite de sélectionner vos centres d'intérêt et quelques comptes à suivre, pour que votre fil ne soit pas vide à l'arrivée.

![Sélection des centres d'intérêt](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Suivre des contacts](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Pour finir, vous pouvez masquer certains types de contenus de votre fil, comme les contenus pour adultes ou la politique. Tous ces choix restent modifiables par la suite.

## Une identité qui vous appartient

Vous l'aurez remarqué : Snort ne vous a demandé ni adresse e-mail ni numéro de téléphone. Sur Nostr, votre identité se résume à deux clés générées lors de l'inscription. La clé publique, appelée [[npub]] d'après ses premières lettres, est votre identifiant : elle permet aux autres de vous retrouver et de vérifier que vos publications viennent bien de vous. La clé privée, appelée [[nsec]], sert à signer ces publications et doit rester secrète.

Cette identité ne dépend pas de Snort. Vous pouvez à tout moment importer votre clé privée dans une autre application Nostr et y retrouver votre profil et vos abonnements.

![Fil épuré](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Découvrir votre fil et suivre des profils

Vous voici sur votre fil d'actualité. Pour trouver des personnes ou des sujets, utilisez **Chercher** dans le menu, puis cliquez sur **Suivre** sur les profils qui vous intéressent : leurs publications apparaîtront désormais dans votre fil.

![Recherche de contenu](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Suivre des profils](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Sauvegarder votre clé privée

Avant d'aller plus loin, sauvegardez votre clé privée : c'est le seul moyen de récupérer votre compte si vous changez d'appareil ou videz votre navigateur. Dans les paramètres, cliquez sur **Export keys** et notez la clé affichée, ou la phrase de récupération si Snort vous en propose une.

![Exporter les clés](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Confirmation de l'export des clés](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Personne ne peut réinitialiser une clé privée perdue : sans elle, votre compte, vos contacts et vos messages sont perdus. À l'inverse, quiconque la connaît peut publier en votre nom. Conservez-la hors ligne et ne la communiquez jamais.

## Modifier votre profil

Vous pouvez compléter votre profil à tout moment, en changeant votre photo, votre bannière ou votre description.

![Modifier le profil](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Publier votre première note

Sur Nostr, une publication s'appelle une note. Cliquez sur le bouton **Nouvelle note** en bas à gauche, écrivez votre message dans la fenêtre qui s'ouvre, puis validez.

![Publier un message](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Confirmation de publication](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

Votre note est aussitôt diffusée sur les relais auxquels Snort est connecté, et visible depuis n'importe quel client Nostr.

![Message diffusé](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Considérez que tout ce que vous publiez sur Nostr peut rester en ligne pour toujours. Une demande de suppression existe, mais rien n'oblige les relais à la respecter, et une note peut être recopiée sur des relais que vous ne connaissez pas. C'est ce qui rend Nostr si résistant à la censure : pensez-y avant de publier.

## Aller plus loin

Pour comprendre en détail le fonctionnement des clés, des relais et des événements, lisez l'article [Découvrir Nostr](<%= blog_path("nostr-protocol") %>). Vous pourrez ensuite essayer d'autres clients avec la même identité, comme Amethyst sur Android, Damus sur iPhone ou Primal sur le web et le mobile.

## Liens utiles

- [Snort](https://snort.social)
- [Site officiel de Nostr](https://nostr.com/)
