WhatsApp, Telegram ou Signal exigent un numéro de téléphone pour créer un compte, et ce numéro suffit souvent à relier une messagerie à une identité réelle. **Session** fait autrement : l'application ne demande ni numéro ni adresse e-mail, [[E2EE|chiffre les messages de bout en bout]] et les fait transiter par un réseau décentralisé qui masque votre [[IP|adresse IP]]. C'est la messagerie que le collectif recommande au quotidien ; ce tutoriel vous montre comment l'installer et envoyer votre premier message.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Tutoriel messagerie SESSION incensurable ! - 12 min - stop censure Telegram #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## Pourquoi choisir Session ?

Les messageries grand public reposent sur les serveurs d'une seule entreprise, soumise aux lois d'un seul pays. Elles peuvent être contraintes de livrer des métadonnées, comme qui parle à qui et quand, ou être bloquées du jour au lendemain. Session fonctionne sur un réseau de [[Node|nœuds]] répartis dans le monde entier, sans serveur central : il n'existe ni annuaire des utilisateurs à saisir, ni point unique à couper.

Le site [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) compare en détail les messageries selon leur respect de la vie privée, si vous souhaitez situer Session parmi les autres.

## Installer Session

Session est disponible sur téléphone comme sur ordinateur. Téléchargez la version qui correspond à votre appareil :

<%= render "tutorials/session_messaging/session_download" %>

Les captures de ce tutoriel ont été réalisées sur Windows, mais les étapes sont les mêmes sur les autres plateformes.

## Créer votre compte

Au premier lancement, cliquez sur **Créer un compte**. Session vous attribue aussitôt un identifiant public, l'Account ID : une longue suite de caractères qui commence par `05`. Il joue le rôle d'un numéro de téléphone, sans rien révéler de vous, et c'est lui que vous communiquerez à vos contacts.

![Créer un compte](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Choisissez ensuite un pseudonyme. C'est le nom que verront vos interlocuteurs ; il n'a pas besoin d'être unique ni de correspondre à votre vrai nom.

![Choisir un pseudonyme](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

Vous arrivez alors sur l'écran d'accueil de Session, qui listera vos conversations.

![Accès à l'accueil des messages](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Ajouter un contact et envoyer un message

Pour écrire à quelqu'un, cliquez sur **Nouveau message**, puis collez l'Account ID de votre correspondant ou scannez son QR code.

![Créer un nouveau message](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Ajouter un contact](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

Il ne vous reste plus qu'à écrire votre premier message. Session permet aussi d'envoyer des fichiers et des messages vocaux, et de passer des appels.

![Envoi du premier message](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Sauvegarder votre mot de passe de récupération

Comme Session ne connaît ni votre numéro ni votre adresse e-mail, il n'existe aucune procédure de « mot de passe oublié ». Votre compte repose entièrement sur votre **mot de passe de récupération**, une suite de mots que vous trouverez dans les paramètres de l'application. Il vous permet de retrouver votre compte et vos contacts sur un nouvel appareil, ou d'utiliser Session à la fois sur votre téléphone et votre ordinateur : il suffit d'installer l'application et de choisir de restaurer un compte existant.

![Sauvegarde du mot de passe de récupération](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Recopiez votre mot de passe de récupération à la main, ou conservez-le dans un gestionnaire de mots de passe sécurisé. N'en faites jamais de capture d'écran et ne le communiquez à personne : quiconque le connaît peut se faire passer pour vous. Sans lui, un appareil perdu signifie un compte perdu.

## Liens utiles

- [Site officiel de Session](https://getsession.org/)
- [Comparatif des messageries sur PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
