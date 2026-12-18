WhatsApp, Telegram or Signal require a phone number to create an account, and that number is often enough to link a messaging account to a real identity. **Session** works differently: the app asks for neither a phone number nor an email address, [[E2EE|encrypts messages end to end]] and routes them through a decentralized network that hides your [[IP|IP address]]. It is the messaging app the collective recommends for everyday use; this tutorial shows you how to install it and send your first message.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Messaging tutorial SESSION incensurable! - 12 min - stop Telegram censorship #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## Why choose Session?

Mainstream messaging apps rely on the servers of a single company, subject to the laws of a single country. They can be forced to hand over metadata, such as who talks to whom and when, or be blocked overnight. Session runs on a network of [[Node|nodes]] spread around the world, without a central server: there is no user directory to seize and no single point to cut off.

The [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) website compares messaging apps in detail according to how well they respect privacy, if you want to see where Session stands among the others.

## Install Session

Session is available on phones as well as computers. Download the version that matches your device:

<%= render "tutorials/session_messaging/session_download" %>

The screenshots in this tutorial were taken on Windows, but the steps are the same on the other platforms.

## Create your account

On first launch, click **Create Account**. Session immediately gives you a public identifier, the Account ID: a long string of characters starting with `05`. It plays the role of a phone number without revealing anything about you, and it is what you will share with your contacts.

![Create account](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Then choose a display name. It is the name your contacts will see; it does not need to be unique or to match your real name.

![Choose a display name](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

You then reach the Session home screen, which will list your conversations.

![Access the message dashboard](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Add a contact and send a message

To write to someone, click **New Message**, then paste your contact's Account ID or scan their QR code.

![Create a new message](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Add a contact](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

All that is left is to write your first message. Session also lets you send files and voice messages, and make calls.

![Sending the first message](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Back up your recovery password

Since Session knows neither your phone number nor your email address, there is no "forgot password" procedure. Your account relies entirely on your **recovery password**, a series of words you will find in the app settings. It lets you recover your account and contacts on a new device, or use Session on both your phone and your computer: just install the app and choose to restore an existing account.

![Recovery password backup](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Copy your recovery password by hand, or keep it in a secure password manager. Never take a screenshot of it and never share it with anyone: whoever knows it can impersonate you. Without it, a lost device means a lost account.

## Useful links

- [Official Session website](https://getsession.org/)
- [Messaging app comparison on PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
