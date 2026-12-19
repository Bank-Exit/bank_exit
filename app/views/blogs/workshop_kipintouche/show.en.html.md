European "Chat Control" projects that would let institutions read private messages, identity checks announced in France to open a social media account, growing pressure on platforms: our communications are increasingly exposed. In July 2026, the #KipInTouche workshop presented free tools to take back control of them, whether private conversations, groups or public posts, without depending on a single jurisdiction or actor that could be forced to hand over your data.

Two families of tools were covered: encrypted messaging, with Session and Matrix, and decentralized social networks, with Nostr and Mastodon. This article sums up the essentials.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Anti-censorship Workshop #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Decentralized or federated

Before choosing a tool, you need to understand how its network is organized, because that is where its resistance to censorship comes from.

In a **decentralized** network, such as Session or Nostr, no server has a special role: your account exists independently of each of them and survives if one shuts down. There is nothing to administer, but the strength of the whole depends on the vitality of the network: if no one is left to run nodes, it dies out.

In a **federated** network, such as Matrix or Mastodon, independent servers talk to each other. Your account is created on one of them and disappears with it if it goes down. In return, you can run your own server and keep full control of it: resilience then rests on the person or collective that administers it.

| Criterion                | Decentralized         | Federated                  |
| ------------------------ | --------------------- | -------------------------- |
| Dependence on a server   | None                  | Tied to the chosen server  |
| Getting started          | Nothing to manage     | A server to administer     |
| If a node/server fails   | The account survives  | The account may disappear  |
| Self-hosting             | Not necessary         | Possible and recommended   |

## Encrypted messaging

### Session

Session takes up Signal's encryption principles, but without its weak point: Signal is centralized and hosted by Amazon in the United States, where the Cloud Act lets the authorities demand access to data. Session instead applies [[E2EE|end-to-end encryption]] over a worldwide network of nodes, with no central server, no single domain name and no jurisdiction it depends on. Shutting it down would be extremely hard for a censor.

Signing up requires neither a phone number nor an email address. The app works on phones and computers, supports audio calls and encrypts groups of up to 50 people. The [Session tutorial](<%= tutorial_path("session-messaging") %>) details its installation.

> [!NOTE]
> The foundation that maintains Session has had funding difficulties, but secured enough to continue for another six to twelve months. Even if it stopped, the network would keep running as long as nodes remain active, just as Bitcoin works without depending on an organization.

### Matrix and Element

Matrix is a federated, end-to-end encrypted messaging protocol, whose best-known client is Element. Its main strength is group size: a well-sized server can host rooms of several tens of thousands of people. Element is available on the web without installation at [app.element.io](https://app.element.io), as a desktop app for Windows, macOS and Linux, and on mobile as Element X.

To create an account, you first choose your **homeserver**, then a username and a strong password, before confirming your email address. When setting preferences, it is better to refuse data sharing to limit metadata.

> [!IMPORTANT]
> The default server, matrix.org, is based in the United Kingdom: if it had to comply with a court order, all its users would be affected. Prefer an independent server run by a collective or an association, such as the community's [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org), or run your own.

Once registered, you can join public rooms, create your own public or private space, and share your profile link so people can reach you. Matrix also asks you to create a recovery key: keep it safe, as it lets you recover your messages on a new device and revoke a compromised session, for example on a stolen phone.

To host your own server, the community provides an automatic installation script: you only need to enter the server's name. A modest machine, with about 100 GB of disk and 4 GB of memory, can host several thousand users, and a simple backup of the files is enough to move to another machine.

## Decentralized social networks

### Nostr

[[Nostr]] is a decentralized social network protocol. It offers the uses of Twitter, profiles, reactions, reposts and comments, but without a central server: once published and copied to several [[Relay|relays]], a message becomes practically impossible to remove, even for its author. This is its main strength against censorship.

As with email, where Thunderbird and Outlook read the same protocol, Nostr is used through apps called clients:

| Platform | Recommended client                       | Note                                                                    |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| Web      | [phoenix.social](https://phoenix.social) | Direct access, no account required                                      |
| iPhone   | Damus or Primal                          | Primal = smoother, Damus = more resilient                               |
| Android  | Amethyst or Primal                       | Amethyst = slower but resilient, Primal = smooth but relies on a cache  |

Primal offers the smoothest everyday experience, but relies on a cache server; Amethyst is preferable when resilience comes first. To get started, read the [presentation of the Nostr protocol](<%= blog_path("nostr-protocol") %>), then follow the tutorial [Get started on Nostr with Snort](<%= tutorial_path("nostr-social-network") %>).

Nostr also supports _zaps_, Bitcoin micropayments over the [[LN|Lightning Network]] to directly support an author or a media outlet, without a bank card. The community prefers Monero for privacy reasons, and clients accepting Monero zaps are under development. Finally, bridges relay the posts of many media outlets to Nostr: even if Twitter were blocked, you could keep following the news.

To find the community, search for the [#KipInTouche](https://phoenix.social/t/Kipintouche) hashtag in your client.

### Mastodon

Mastodon works on the same federated model as Matrix, with an interface close to Twitter's. You create your account on [mastodon.social](https://mastodon.social) or another server, then choose an app among the many clients available on phone, computer or the web.

Contrary to a common belief, Mastodon is not a space without rules: each server has its administrators, moderators and code of conduct, and can exclude abusive accounts. Groups can be public, invitation-only or restricted.

> [!IMPORTANT]
> As with Matrix, the choice of server is decisive: mastodon.social depends on a jurisdiction, and legal pressure on it would affect all its users. The ideal remains a server run by your collective.

### SimpleX, as a bonus

SimpleX, an advanced messaging app that lets you manage several identities, was mentioned at the end of the workshop. The community does not promote it for a simple reason: multiplying tools scatters users and prevents each platform from reaching a critical mass.

## Summary of the tools

| Tool                  | Type                                                      | Architecture                                        | Use                           | Tutorial                                             |
| --------------------- | --------------------------------------------------------- | --------------------------------------------------- | ----------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-info">Decentralized</span> | 1-to-1 and groups ≤ 50        | [Link](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-success">Federated</span>  | Large groups, scalable        | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Social network</span> | <span class="badge badge-info">Decentralized</span> | Censorship-resistant posts    | [Link](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Social network</span> | <span class="badge badge-success">Federated</span>  | Moderated Twitter alternative | /                                                    |
| **SimpleX** _(bonus)_ | <span class="badge badge-primary">Messaging</span>        | <span class="badge badge-info">Decentralized</span> | Multiple identities           | /                                                    |

## Where to start

The simplest is to start with Session for everyday conversations, since there is nothing to administer, and with Nostr to follow and publish news without fear of censorship. Matrix makes full sense if your collective can run its own server, and Mastodon if you want a public presence with moderation.

The choice of phone matters too. On iPhone, Apple alone decides which apps are allowed, which makes it a dead end for anyone seeking resilience. Android is more open, even though Google is starting to restrict installing apps outside the Play Store; the computer remains the freest platform. In the same spirit, the workshop mentioned [OnlyOffice](https://www.onlyoffice.com), a free alternative to Microsoft Office, or LibreOffice, with a more dated interface.

> [!IMPORTANT]
> The goal is not to use all these tools at once, but to converge on a few. If Peter is on Session, Paul on SimpleX and James on Matrix, no one finds each other: choose together.
