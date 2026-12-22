Your phone knows where you sleep, who you call, what you buy and what time you get up. On a regular Android phone, much of this information goes to Google; on an iPhone, Apple alone decides what you are allowed to install. [GrapheneOS](https://grapheneos.org) offers a third way: a [[FOSS]] Android, stripped of Google and hardened for security, which installs from a simple web browser. This article explains what it changes, which phones it runs on, how to install it, and what you have to give up. It goes deeper into the phone step, the most advanced one of the article <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## Your phone knows too much

An Android phone bought in a store is not just a phone: it is also a sensor working for Google. The Google services, preinstalled and impossible to uninstall, have privileged access to the system. They regularly send your location, the list of your apps, your searches or your contacts, even when you use no Google app at all. The phone maker often adds its own apps, which collect data too.

GrapheneOS replaces all this software with a system that contains no Google service and sends nothing without your consent.

```mermaid
---
title: 📱 Regular Android
---
flowchart LR
    P["📱 Your phone"]
    G["🏢 Preinstalled<br/>Google services"]
    D1["📍 Location"]
    D2["📇 Contacts"]
    D3["📦 Apps<br/>used"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ With GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Your phone", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 Isolated apps,<br/>allowed one by one"]
    N["🌐 Only what<br/>you allow"]

    P --> A
    A --> N
```

## GrapheneOS in a few words

GrapheneOS is a smartphone operating system, built from the open source version of Android published by Google. Its developers remove everything that belongs to Google, then harden it: they fix vulnerabilities, strengthen the protections of the system and add privacy settings that Android does not offer.

The project is run by a non-profit foundation based in Canada and funded by donations. Its code is public and open source: anyone can check what it does. The interface remains that of Android: you find a home screen, notifications and familiar settings, and most apps work as before.

> [!NOTE]
> GrapheneOS is not a phone, but software that replaces the original system. It is installed on a compatible phone, today a Google Pixel: an irony that makes people smile, but once GrapheneOS is installed, Google no longer has access to the device.

## What GrapheneOS changes in everyday life

### Privacy under your control

GrapheneOS adds permissions that Android does not offer, to decide precisely what each app can do:

- **Network**: you can deny an app any access to the internet. A keyboard, a calculator or a notes app has no need for it.
- **Sensors**: the accelerometer or the compass, often accessible without asking, can be blocked.
- **Limited contacts and files**: instead of giving access to your whole address book or all your photos, you pick a few contacts or a few folders. The app thinks it has access to everything, but only sees what you chose to show it.

### Profiles to compartmentalize your life

A GrapheneOS phone can hold several **profiles**, like several phones in one. Each profile has its own apps, files and accounts, with no access to the others. You can for example keep a main profile without any Google app, and a second profile for the few apps that need it.

```mermaid
---
title: One phone, two separate profiles
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "Your GrapheneOS phone", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Main<br/>profile"]
    SECOND["🧳 Second<br/>profile"]
    M1["💬 Signal"]
    M2["🪙 Monero<br/>wallet"]
    M3["🗺️ CoMaps"]
    S1["🧩 Sandboxed<br/>Google Play"]
    S2["🏦 Banking<br/>app"]
    S3["🚆 Transport<br/>app"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

The two profiles share nothing: an app in the second profile can neither read your messages nor know your contacts from the main profile.

### Stronger security

GrapheneOS also protects the phone against attacks and physical access:

- **security updates** are released quickly and install automatically in the background;
- the phone **restarts on its own** after 18 hours without being unlocked, by default: your data then returns to its most protected state, which makes extracting data from a stolen or seized phone much harder;
- the **USB-C port** can refuse any data connection when the screen is locked;
- an optional **duress PIN** wipes the whole phone if it is entered instead of the usual code;
- on the Pixel 8 and later, a hardware memory protection blocks a whole family of vulnerabilities used by spyware.

## What about apps?

The question always comes up: "Will my apps work?" The answer is yes for the vast majority, with a few exceptions worth knowing.

### Where to find your apps

- The **GrapheneOS App Store** provides a few essential apps, including sandboxed Google Play, described below.
- [F-Droid](https://f-droid.org) only offers free and open source software, without ads or tracking.
- [Accrescent](https://accrescent.app), the store recommended by GrapheneOS and available in its own, checks the signature and origin of each app. Still in alpha, it only offers a small catalog for now.
- [Zapstore](https://zapstore.dev) is a decentralized store, built on [[Nostr]]: each app is signed by its developer, with their Nostr key.
- **Aurora Store** gives access to the Play Store catalog without a Google account.

### Google Play, but sandboxed

Some apps do not work without the Google services, to receive notifications for example. GrapheneOS lets you install Google Play in a [[Sandbox|sandbox]], as an **ordinary app**, without any privilege: it only has access to what you allow, like any other app. Installed in a second profile, Google Play does not even see anything of your main profile.

### Banking apps and contactless payment

This is the main limit, and it directly concerns leaving the banks. Most banking apps work, but some check that the phone runs the system certified by Google, and refuse to open on GrapheneOS. The community keeps an up-to-date [list of compatible banking apps](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/): check it before you start.

Contactless payment with Google Wallet does not work, because Google reserves it for the systems it certifies. A bank card, cash or a cryptocurrency payment remain simple alternatives.

> [!TIP]
> For your cryptocurrencies, GrapheneOS is an excellent choice: a wallet like Cake Wallet installs from Accrescent or from its own F-Droid repository, and you can remove any unnecessary permission from it. You can also connect it to your own [[Node|node]], as explained in the tutorial <%= article_link_to(Tutorial, "monero-node-easymonerod") %>.

## Which phone to choose

GrapheneOS currently runs only on **Google Pixel** phones. This choice has nothing ideological: they are the only phones on the market that allow installing another system while keeping all the hardware protections, especially the locked bootloader and the security chip.

GrapheneOS follows the update schedule of Google. It is therefore better to choose a recent model, still supported for several years:

| Model              | Updates until | Advice                                  |
| ------------------ | ------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Ended         | Avoid, except for testing               |
| Pixel 6a           | 2027          | Avoid, support ending soon              |
| Pixel 7, 7 Pro, 7a | 2027 to 2028  | Fine second-hand, but shorter support   |
| Pixel 8, 8 Pro, 8a | 2030 to 2031  | Good compromise, memory protection      |
| Pixel 9, 9 Pro, 9a | 2031 to 2032  | Recommended, the 9a for a small budget  |
| Pixel 10, 10 Pro   | 2032          | Recommended, the longest support        |

The "a" models are the cheapest, and a second-hand Pixel in good condition is perfectly suitable. Avoid however the phones sold by some carriers, especially in the United States, whose bootloader is locked and prevents the installation.

The Pixel 10a is supported too. The Pixel 11 models already are, but still experimentally.

The choice will widen: in March 2026, Motorola announced a partnership with GrapheneOS. The first compatible models are expected in 2027, with seven years of updates.

## Installation, step by step

GrapheneOS installs from the official website, with a **web installer** that works in Chrome, Chromium, Edge or Brave, and a USB cable. Firefox does not work, because it cannot communicate with a device plugged in over USB. There is no command line to type: the page guides you through each step.

> [!WARNING]
> The installation erases all the content of the phone. Back up your photos, contacts and files, and above all the [[Seed|seed phrase]] of your wallets, before you start.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Prepare the phone"]
    direction LR
        A["⚙️ Enable<br/>OEM unlocking"]
        B["🔌 Connect the phone<br/>to the computer"]
        C["🔓 Unlock the<br/>bootloader"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ Install GrapheneOS"]
    direction LR
        D["💾 Install GrapheneOS<br/>from the browser"]
        E["🔒 Lock the<br/>bootloader again"]
        F["📱 Set up<br/>the phone"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

The [[Bootloader|bootloader]] is the program that starts the system when the phone is turned on. Unlocking it allows installing GrapheneOS; **locking it again afterwards is essential**: it is what guarantees, at every startup, that the system has not been modified. The [official guide](https://grapheneos.org/install/web) details each step.

Once installed, GrapheneOS updates itself, like an ordinary phone. All that is left is to install your apps and set their permissions.

## A French affair

In November 2025, two articles in the French newspaper _Le Parisien_ presented GrapheneOS as a tool favored by drug traffickers, and a prosecutor suggested that the project could be prosecuted if it did not cooperate with the justice system. The developers responded by removing all their servers from France.

This episode recalls an old debate: a tool that protects everyone's privacy can also help a few escape the law, like cash, encryption or the secrecy of correspondence. GrapheneOS offers no privileged access to the police, or to anyone else, and that is precisely what makes it trustworthy for a journalist, an activist, a victim of harassment or simply someone who refuses to be tracked. Using GrapheneOS is perfectly legal.

## Limits to know

GrapheneOS protects better, but it requires a few trade-offs.

- **Only Pixels.** You have to buy a Google phone, while waiting for the Motorola models.
- **Some apps refuse to work**, especially banking or payment apps, and contactless payment with Google Wallet is impossible.
- **You have to make choices.** Permissions and profiles are powerful, but require thinking about what each app should be able to do.
- **No commercial support.** Help comes from the documentation and the community [forum](https://discuss.grapheneos.org).

## Alternatives to GrapheneOS

GrapheneOS is not the only Android without Google. The alternatives are simpler or run on more phones, but they protect less well against attacks. /e/OS and iodéOS are built from LineageOS, and replace the Google services with **microG**, a free rewrite that is enough for most apps to receive their notifications or get a location, without a Google account.

### /e/OS, the ready-to-use Android

Created by the Frenchman Gaël Duval, founder of the Mandrake Linux distribution, [/e/OS](https://e.foundation) aims first of all at simplicity. His company, Murena, sells phones with it already installed, including Fairphones, which Fairphone also offers in its own store: you turn it on and use it, like an ordinary phone. Murena also offers an optional account, with email, a calendar and online storage, to replace Gmail and Google Drive in one go.

Its **Advanced Privacy** feature blocks trackers in apps, can hide your IP address by going through [[Tor]] and give a fake location to apps that ask for it without reason. On the other hand, the bootloader can only be locked again on a few models, with the official versions of the system.

### iodéOS, the built-in tracker blocker

Developed by iodé, a French company, [iodéOS](https://iode.tech) is similar to /e/OS. Its strong point is an **ad and tracker blocker** built into the system: it works in all apps and shows, app by app, the connections it has blocked. You quickly realize how much an ordinary phone chatters in the background.

iodé also sells phones with it preinstalled, new or refurbished, including Fairphones. The company locks the bootloader again whenever the model allows it, which is not the case for all of them.

### LineageOS, to extend the life of an old phone

[LineageOS](https://lineageos.org) is the community project the two previous ones are based on, successor of CyanogenMod. It runs on hundreds of models, including phones their maker has stopped updating long ago: it is the best way to give a second life to a device sleeping in a drawer.

It contains no Google service, nor microG by default, and its installation involves command lines. Above all, the bootloader stays unlocked on most models: LineageOS protects your privacy well against Google, much less against someone who would have the phone in their hands.

### How to choose

- For the **best protection**, including in case of theft or seizure, choose GrapheneOS on a Pixel.
- For a **ready-to-use** phone, without installing anything, buy a device running /e/OS or iodéOS.
- To **recycle an old phone** that is not a Pixel, install LineageOS.

| System                               | Phones                   | Strengths                                          |
| ------------------------------------ | ------------------------ | -------------------------------------------------- |
| [GrapheneOS](https://grapheneos.org) | Pixel, soon Motorola     | The most secure, advanced profiles and permissions |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, others | Sold preinstalled, of French origin                |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, others | French, built-in tracker blocker                   |
| [LineageOS](https://lineageos.org)   | Very many models         | Extends the life of old phones                     |

## Going further

GrapheneOS is probably the most effective step to protect your privacy every day: the phone is the device that knows the most about us, and it is also the one we pay with more and more. It naturally complements the approach presented in the article <%= article_link_to(Blog, "degafamisation") %>.

Once your phone is set up, follow the tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> to manage your moneros on it, discreetly.

## Useful links

- [GrapheneOS official website](https://grapheneos.org)
- [Web installation guide](https://grapheneos.org/install/web)
- [GrapheneOS features](https://grapheneos.org/features)
- [Community forum](https://discuss.grapheneos.org)
- [Banking apps compatibility](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
