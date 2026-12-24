Our emails, photos, documents, journeys and conversations mostly go through a handful of American companies, the [[GAFAM]]. Their services are convenient and often free, but this comfort comes at a price: our data feeds their business model, our habits depend on their terms, and an account can be closed overnight, with no recourse. The collective encourages people to leave the banks to take back control of their money; the same logic applies to digital life. De-GAFAMizing means replacing these services, one by one, with alternatives that respect your privacy and leave you in charge of your tools.

{{toc}}

## Why take back control

The first issue is **privacy**. A free service usually earns its money by exploiting its users' data: email content analyzed, browsing history, location, address book. This information is used to target advertising, but it can also be handed over to the authorities. In the United States, the Cloud Act allows the government to demand from an American company the data it hosts, even on servers located in Europe.

The second is **dependence**. When all your files, your contacts and your access to other services rely on a single account, its suspension is enough to cut you off from a large part of your life. Terms of use can change, a service can become paid or disappear, and you have no say in it.

The third is collective: **sovereignty**. A country, a company or an association whose tools depend on a few foreign firms controls neither the availability of those tools nor the fate of its data. Choosing [[FOSS|free software]] and independent hosting providers helps build a more diverse and resilient digital world.

## Free software, open source, free of charge: what sets them apart

These words come up constantly when looking for an alternative, and they are often confused. In English, "free" alone is ambiguous: it can mean freedom or price.

**Free software** guarantees four freedoms to its users: use it for any purpose, study its code, modify it and redistribute it, including to earn money from it. These freedoms prevent a publisher from locking you in: if the project changes course, others can take over its code and carry it on. Firefox, LibreOffice or Signal are free software.

**Open source** refers in practice to the same software, under the same licenses. The term highlights an open development method, where "free software" stresses the freedom of users. Yet it is often misused: code that is merely published is not open source if its license forbids reusing it.

**Free of charge** only speaks of the price. Chrome, Gmail or WhatsApp cost nothing but are closed: there is no way to check what they do with your data, which is precisely how you pay for them. Conversely, free software can be paid for or offer a paid plan, like Bitwarden or Proton.

**Non-commercial** describes a license that makes the code readable and modifiable, but forbids commercial use without the publisher's consent. The software is then neither free software nor open source, since one of the freedoms is missing: this is the case of [Anytype](https://anytype.io), an encrypted app for personal notes and databases.

| Type | <div class="text-center">Use for any purpose</div> | <div class="text-center">Study the code</div> | <div class="text-center">Modify</div> | <div class="text-center">Redistribute</div> | Price | Examples |
| --- | --- | --- | --- | --- | --- | --- |
| Free software | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | Free or paid | Firefox, LibreOffice, Signal |
| Open source | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | Free or paid | Brave, Bitwarden, Proton Mail |
| Non-commercial | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> no commercial use</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes,</span> without profit</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Yes,</span> without profit</div> | Free or paid | Anytype |
| Proprietary free of charge | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No,</span> on the publisher's terms</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">No</span></div> | Free | Chrome, WhatsApp, Gmail |

## The alternatives, from the simplest to the most advanced

There is no need to change everything in a weekend: too abrupt a transition is quickly discouraging. The alternatives below are ranked from the simplest to the most advanced, and for each use, the most accessible one comes first. The first steps take a few minutes, without losing anything; the last ones take some time and technical skill.

| Difficulty                                                 | GAFAM service                  | Alternatives                                 |
| ---------------------------------------------------------- | ------------------------------ | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Easy</span>   | Google Search                  | DuckDuckGo, Startpage, SearXNG               |
| <span class="badge badge-soft badge-success">Easy</span>   | Chrome, Edge, Safari           | Brave, Firefox, LibreWolf, Tor Browser       |
| <span class="badge badge-soft badge-success">Easy</span>   | Google Translate               | Firefox translation, LibreTranslate          |
| <span class="badge badge-soft badge-success">Easy</span>   | WhatsApp, Messenger            | Signal, Session, Matrix                      |
| <span class="badge badge-soft badge-success">Easy</span>   | Facebook, X, Instagram         | Mastodon, Nostr                              |
| <span class="badge badge-soft badge-success">Easy</span>   | Google Maps, YouTube           | CoMaps, OsmAnd, NewPipe, FreeTube            |
| <span class="badge badge-soft badge-warning">Medium</span> | Gmail, Outlook                 | Proton Mail, Tuta                            |
| <span class="badge badge-soft badge-warning">Medium</span> | One email address everywhere   | Proton or Tuta aliases, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Medium</span> | Google's or Apple's manager    | Bitwarden, KeePassXC                         |
| <span class="badge badge-soft badge-warning">Medium</span> | Google Drive, OneDrive, iCloud | Proton Drive, Nextcloud                      |
| <span class="badge badge-soft badge-warning">Medium</span> | Google Docs, Microsoft 365     | CryptPad, OnlyOffice, LibreOffice            |
| <span class="badge badge-soft badge-warning">Medium</span> | ChatGPT, Gemini, Copilot       | LM Studio, Ollama, with Mistral or Qwen      |
| <span class="badge badge-soft badge-error">Advanced</span> | Google's Android, iOS          | /e/OS, GrapheneOS, LineageOS                 |
| <span class="badge badge-soft badge-error">Advanced</span> | Windows, macOS                 | Linux Mint, Ubuntu, Fedora, Omarchy          |
| <span class="badge badge-soft badge-error">Advanced</span> | GAFAM cloud                    | Nextcloud, Immich, Vaultwarden               |

### The search engine

<span class="badge badge-soft badge-success">Easy</span>

This is the simplest change: a setting in your browser. Google records each of your searches and uses them to profile you. [DuckDuckGo](https://duckduckgo.com) does not keep your history and works just like Google. [Startpage](https://www.startpage.com) shows Google results without passing on your identity, and Brave Search relies on its own index. The more curious can try SearXNG, a free metasearch engine that you can even host yourself.

### The web browser

<span class="badge badge-soft badge-success">Easy</span>

The browser sees everything you do online: the websites visited, the forms filled in, the passwords typed. Yet Chrome is built by the world's largest advertising company, and Edge by Microsoft; both are tied to their publisher's account.

The simplest is [Brave](https://brave.com): built on Chrome's free base, it keeps its look and imports your bookmarks, but blocks ads and trackers out of the box. You can turn off its cryptocurrency and artificial intelligence features if you do not use them. [Firefox](https://www.mozilla.org/firefox/) is the main free browser that does not rely on Google's engine; it needs a little setting up, such as turning on enhanced tracking protection and adding the uBlock Origin extension. [LibreWolf](https://librewolf.net) is a version of it already set up for privacy. Finally, the [[Tor]] browser routes your connection through several relays to hide your IP address; slower, it is best kept for uses that require anonymity.

Firefox and LibreWolf also translate pages directly on your computer, without sending them to a server. For a text, [LibreTranslate](https://libretranslate.com) replaces Google Translate: this free software translator can be used online or self-hosted.

### Conversations and social networks

<span class="badge badge-soft badge-success">Easy</span>

WhatsApp encrypts the content of messages, but Meta collects the metadata: who talks to whom, when and how often. Signal is the easiest alternative to adopt: it works like WhatsApp, with your phone number. [Session](<%= tutorial_path("session-messaging") %>) goes further by not even asking for a number, and Matrix suits large groups, or a collective that wants its own server. All three are [[E2EE|end-to-end encrypted]].

A messaging app is only useful if your friends and family use it: suggest they install the same app and help them take the step.

To publish and follow the news, Mastodon looks like X and works with a simple account. [[Nostr]] requires managing a private key, but no platform can delete your account there. The article on the [#KipInTouche workshop](<%= blog_path("workshop-kipintouche") %>) compares these tools in detail.

### Maps and video

<span class="badge badge-soft badge-success">Easy</span>

All it takes is installing an app. The free maps of [[OSM|OpenStreetMap]] are often more detailed than Google's, especially for paths and local shops. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), very simple, and OsmAnd, more complete, use them offline, without locating you on behalf of a third party.

To watch YouTube without an account or tracking, NewPipe on Android and FreeTube on the computer act as clients. PeerTube, a federated video platform that anyone can host, also lets you publish your own videos.

### Email

<span class="badge badge-soft badge-warning">Medium</span>

Changing your email address takes a little more organization, as it is what lets you recover the passwords of almost all your accounts. [Proton Mail](https://proton.me/mail), based in Switzerland, and [Tuta](https://tuta.com), based in Germany, encrypt your messages and do not read their content. Both also offer an encrypted calendar and contacts, which replace Google Calendar.

To switch without losing anything, keep your old address for a while and forward it to the new one, while you update your accounts and let your contacts know.

Take the opportunity to stop giving the same address to everyone. Used everywhere, it lets your accounts be cross-referenced from one service to another, and the slightest data leak hands it over to spammers. An alias is a substitute address that forwards messages to your real inbox: you create one per website, and disable it if it starts receiving spam, without touching the rest. The simplest is to use the aliases built into Proton or Tuta; dedicated services such as [SimpleLogin](https://simplelogin.io), part of Proton, or [addy.io](https://addy.io), which is open source, generate them in one click from the browser.

### Passwords

<span class="badge badge-soft badge-warning">Medium</span>

Entrusting your passwords to Google's browser or Apple's keychain deepens your dependence on their account. [Bitwarden](https://bitwarden.com), free software, syncs your passwords across all your devices and imports Chrome's in a few clicks. [KeePassXC](https://keepassxc.org) stores everything in an encrypted file that you keep yourself; you are the one who syncs and backs it up.

### Storage and documents

<span class="badge badge-soft badge-warning">Medium</span>

Moving your files takes time, especially if there are many. Proton Drive is the simplest option, end-to-end encrypted, in the same account as Proton Mail. [Nextcloud](https://nextcloud.com) replaces Google Drive, but also the calendar, contacts and photo gallery: open an account with a trusted host or install it on your own server if you are comfortable with the technical side.

For documents, [CryptPad](https://cryptpad.org) lets several people write encrypted texts and spreadsheets online, with nothing to install, much like Google Docs. On the computer, [OnlyOffice](https://www.onlyoffice.com), close to Microsoft Office, and [LibreOffice](https://www.libreoffice.org) replace it without a subscription.

### Artificial intelligence

<span class="badge badge-soft badge-warning">Medium</span>

Every question asked to ChatGPT, Gemini or Copilot goes to their publisher's servers, along with what it reveals about your health, your work or your plans. The only way to keep these exchanges to yourself is to run the model on your own machine: nothing leaves your home, and the assistant even works offline.

The simplest is to install [LM Studio](https://lmstudio.ai), which downloads a model and uses it like ChatGPT, with no account and no command line. So-called open models publish their weights, often under a free license, but rarely the data used to train them: those of Mistral, a French company, or Qwen, from Alibaba, more capable but discreet on topics sensitive to Beijing. Count on a recent computer with at least 16 GB of memory; a good graphics card makes the answers much faster, and small models remain less relevant than the large online services.

To reach it from all your devices, [Ollama](https://ollama.com) runs the model on a server, at home or on a [[VPS]], and [Open WebUI](https://openwebui.com) gives it a web interface in the style of ChatGPT. Without a graphics card, however, a VPS can only handle small models, and those that have one are expensive to rent.

### The phone

<span class="badge badge-soft badge-error">Advanced</span>

The smartphone is the device that knows the most about us. A standard Android phone constantly sends data to Google, and an iPhone makes you entirely dependent on Apple's choices, as it alone decides which apps are allowed. Changing a phone's system is a more technical step: it erases its content, and is best done on a backed-up, or even spare, device.

The simplest is to buy a phone sold with [/e/OS](https://e.foundation), an Android of French origin stripped of Google services. [GrapheneOS](https://grapheneos.org), more secure, installs from a simple web browser, but mainly on Pixel phones, which is somewhat ironic: once installed, Google no longer has access to it. The article <%= article_link_to(Blog, "grapheneos-private-phone") %> details its protections, the choice of phone and its installation. [LineageOS](https://lineageos.org) runs on many models, but its installation takes more steps.

Apps are then installed from Aurora Store, which gives access to the Play Store catalog without a Google account, or from [F-Droid](https://f-droid.org), which only offers free software.

### The computer

<span class="badge badge-soft badge-error">Advanced</span>

Windows and macOS can give way to Linux. [Linux Mint](https://linuxmint.com), whose interface is reminiscent of Windows, is the most welcoming distribution for beginners; Ubuntu and Fedora are other common choices. You can first try Linux Mint from a USB stick, without installing anything. For those at ease with the keyboard, [Omarchy](https://omarchy.org) offers a modern, fully configured desktop, driven by shortcuts rather than the mouse. Linux also gives a second life to computers that Windows deems too old.

### The home server

<span class="badge badge-soft badge-error">Advanced</span>

As a last step, you can host your own services: your files, your photos or your AI assistant then physically stay at home. On a small dedicated computer, such as a mini PC, you can install apps such as Nextcloud for files, Immich for photos, Vaultwarden for passwords, Ollama and Open WebUI for AI, or a Bitcoin [[Node|node]].

A home server stays on all the time and depends on your connection: plan a backup of your data on another medium.

## Adopting good digital hygiene

Changing tools is not enough if you keep scattering your data everywhere. A few habits, valid whatever software you use, greatly reduce the traces you leave: creating one email alias per website, closing the accounts you no longer use, avoiding services that require an identity document, having parcels delivered to a pickup point, or cutting off apps' access to the microphone, the camera and your location.

The article <%= article_link_to(Blog, "digital-hygiene") %> details these habits and shows where to start.

## The limits to know

De-GAFAMizing takes effort. Some alternatives are less polished than the GAFAM's services, and self-hosting means maintaining your server, making backups and applying updates. Going through a non-profit host or a paid but respectful service is often a good compromise. The cost is actually a good sign: a service you pay for has fewer reasons to sell you.

The goal is not purity, but autonomy: each service replaced reduces your exposure and your dependence. Keeping a Google account for a specific use, while having taken back control of the rest, is far better than changing nothing.

## Going further

Leaving the GAFAM and leaving the banks are part of the same movement: taking back control of the tools we depend on every day. To continue, find out how to [communicate privately with Session](<%= tutorial_path("session-messaging") %>), [get started on Nostr](<%= tutorial_path("nostr-social-network") %>) or [use a Monero wallet](<%= tutorial_path("cakewallet-monero") %>).

## Useful links

- [Dégooglisons Internet, by Framasoft](https://degooglisons-internet.org) (in French)
- [Privacy Guides, a comparison of privacy-respecting tools](https://www.privacyguides.org/en/)
- [AlternativeTo, to find an alternative to a piece of software](https://alternativeto.net)
