Much of our online communication now goes through a handful of platforms: social networks, messaging apps, publishing spaces. They set the rules, keep our data and can close an account overnight. [[Nostr]] starts from another idea: rather than one more platform, an open protocol that lets you publish and exchange without depending on a server or a company. This article explains how it works, what it brings and what it still lacks.

{{toc}}

## A protocol, not an app

Nostr stands for _Notes and Other Stuff Transmitted by Relays_. It is not a social network, but a set of shared rules that let different apps understand each other, as [[HTTP]] does for the web or [[SMTP]] for email. You can write from an Android app and be read by someone using a web client, without either of them controlling the whole.

This separation between the protocol and the apps is at the heart of the project. Your identity and your network are no longer tied to a tool: you can switch apps without losing your followers or your posts.

## Why a new protocol

On a traditional social network, everything goes through the server of a single company. It stores the data, decides through its algorithms what everyone sees, and can change its rules, restrict an account or change how content circulates at any time.

```mermaid
flowchart LR
    You["👤 You"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Social network"]
    direction TB

    P(("Central server"))

    DATA["💾 Data"]
    ALGO["🤖 Algorithms"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

Nostr replaces this single server with many independent **[[Relay|relays]]**. Everyone chooses their app and the relays they connect to; as long as two people share at least one relay, they can read each other.

```mermaid
flowchart TB
    You["👤 You"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 Android app <br> (Amethyst)"]
    AppAlice["🍎 iOS app <br> (Damus)"]
    AppBob["🕸️ Web app <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Nostr network"]
    direction LR
        R1["Relay A"]
        R2["Relay B"]
        R3["Relay C"]
    end

    AppYou --> R1
    AppYou --> R2

    AppAlice --> R2

    AppBob --> R2
    AppBob --> R3

    R1 --- R2
    R2 --- R3
```

## An identity based on cryptography

Nostr asks for neither an email address nor a password. Your identity is a pair of keys. The [[nsec|private key]] is your secret: it stays on your device and is used to sign everything you publish. The [[npub|public key]] is your identifier: you share it freely so others can find your profile and check that your messages really come from you.

When you publish, your app signs the message with your private key, then sends it to your relays. They never know this key: they only store and forward messages that are already signed. Your reader's app checks the signature with your public key, which guarantees that no one could impersonate you or alter your text along the way.

```mermaid
sequenceDiagram
    participant You as 👤 You
    participant YourApp as 📱 Your app
    participant Relay as 🌐 Relay
    participant AliceApp as 📱 Alice's app
    participant Alice as 👩 Alice

    You->>YourApp: Write a message
    Note over YourApp: 🔐 Private key<br/>Stored only on your device
    YourApp->>YourApp: Sign the message
    YourApp->>Relay: Publish the signed message
    Relay-->>AliceApp: Forward the message
    AliceApp-->>Alice: Display the message
```

## Events and relays

Everything that happens on Nostr takes the form of an **event**: a post, a reaction, a follow, a profile update. Each event brings together an author, a content, a date and a signature, so it remains verifiable wherever it is copied.

Relays are the servers that receive, keep and redistribute these events. Anyone can run one, public, private or reserved for a community, and each user usually relies on several at once: if one shuts down or censors them, their messages remain available elsewhere.

## What Nostr brings

The first benefit is portability. Because your identity is a key and not an account, it follows you from one app to another, along with your follows and your history.

The protocol is also fully open: anyone can build an app, a relay or a complementary service without asking permission. This freedom has already produced far more than social networks: long-form publishing tools, messaging apps, marketplaces, and even Bitcoin payments built into posts. Finally, the absence of a central server makes the network as a whole hard to shut down or censor.

## Current limits

This autonomy comes at a price. Everything relies on the private key: if you lose it, you lose your identity, and if someone steals it, they can post in your name, with no customer service to give it back.

> [!WARNING]
> Never share your private key, which starts with `nsec`, and back it up offline. No relay or app will be able to recover it for you.

The experience also remains more technical than a traditional social network: understanding keys and choosing relays takes a little learning. As for moderation, there is no central authority to handle it; apps and relays offer their own filters, and each user picks the ones that suit them.

## Nostr among open technologies

Nostr belongs to a long tradition of tools built on shared standards rather than on a company:

| Technology                  | Approach                                                |
| --------------------------- | ------------------------------------------------------- |
| Email                       | Several providers compatible with a common protocol     |
| Web                         | Independent websites linked by open standards           |
| Nostr                       | Identities and messages exchanged via an open protocol  |
| Traditional social networks | A platform generally controls the accounts              |

Its future will depend on its ability to become accessible to the general public without giving up what makes it strong: openness, portability and the control left to the user.

## Going further

To put this into practice, the tutorial [Get started on Nostr with Snort](<%= tutorial_path("nostr-social-network") %>) guides you step by step: create your identity, back up your private key, choose your first relays and publish a first message. You can then try the other apps and discover a fast-moving ecosystem.

## Useful links

- [Official Nostr website](https://nostr.com/)
- [Nostr resources](https://nostr.net/)
- [Protocol specifications (NIPs)](https://github.com/nostr-protocol/nips)
- [Find your Twitter contacts on Nostr](https://nostr.directory/)
- Apps: [Primal](https://primal.net/) (web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
