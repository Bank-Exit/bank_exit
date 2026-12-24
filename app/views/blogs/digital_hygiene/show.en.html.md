You lock your front door, you do not leave your papers lying around and you do not give your address to just anyone. Online, these precautions often vanish: we fill in every field of a form, accept every permission and leave dozens of forgotten accounts behind us. Digital hygiene means getting these common-sense habits back. They require neither technical skills nor new hardware, and greatly reduce the traces you leave.

{{toc}}

## Data you never gave away cannot leak

Every piece of information entrusted to a service can be sold, stolen in a hack or cross-referenced with others. On its own, an email address or a date of birth seems harmless. Put together, they are enough to draw your portrait, send you a convincing fraudulent message or impersonate you.

You do not control the security of the services you use, but you do control what you give them. This is the idea behind all the advice in this article: give less, close what is no longer used and protect what remains.

There is no need to do everything in a day. The table below shows where to start.

| Effort                                                         | Habit                                             | What you gain                                |
| -------------------------------------------------------------- | ------------------------------------------------- | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Immediate</span>  | Leave optional fields empty                       | Less data in circulation                     |
| <span class="badge badge-soft badge-success">Immediate</span>  | Remove unnecessary permissions from your phone    | Less collection without your knowledge       |
| <span class="badge badge-soft badge-success">Immediate</span>  | Have parcels delivered to a pickup point          | A postal address that spreads less           |
| <span class="badge badge-soft badge-warning">An evening</span> | Set up email aliases                              | Accounts that are harder to cross-reference  |
| <span class="badge badge-soft badge-warning">An evening</span> | Install a password manager                        | A leak only compromises a single account     |
| <span class="badge badge-soft badge-error">Over time</span>    | Close old accounts                                | Less data forgotten with third parties       |
| <span class="badge badge-soft badge-error">Over time</span>    | Choose services without identity verification     | Identity documents that do not circulate     |

## Give away as little as possible

Before filling in a form, ask yourself whether the service really needs the information. Leave optional fields empty, order without creating an account when you can, and use a pseudonym wherever your identity serves no purpose, such as on a forum.

Only give your phone number when it is essential: people rarely change it, which makes it an excellent way to cross-reference your accounts. For the same reason, avoid the "Sign in with Google" or "with Facebook" buttons, which tell these companies which services you use and make all your access depend on a single account.

## Use one email alias per website

Given out everywhere, the same email address links your accounts together, and the slightest leak hands it over to spammers. An alias is a substitute address that forwards messages to your real inbox. You create one per website, and disable it if it starts receiving spam, without touching the rest. It also tells you where the leak came from, since only one website knew it.

[Proton Mail](https://proton.me/mail) and [Tuta](https://tuta.com) offer aliases built into their email service. Dedicated services such as [SimpleLogin](https://simplelogin.io) or [addy.io](https://addy.io) work with the inbox you already have.

## Avoid KYC when possible

An identity document or a selfie sent to a service often stays stored there for a long time, and a leak can be used to steal your identity. Unlike a password, a face or a date of birth cannot be changed. Between two equivalent services, prefer the one that does not require [[KYC]]. For cryptocurrencies, our tutorials show how to get [Bitcoin](<%= tutorial_path("bitcoin-nokyc") %>) or [Monero](<%= tutorial_path("monero-nokyc") %>) without identity verification.

When a document is unavoidable, make sure you know who is asking for it, hide the unnecessary information if the service allows it, and add a watermark across the copy with the recipient, the purpose and the date: it will be harder to reuse elsewhere.

## Close unused accounts

An old, forgotten account keeps your data, often behind an outdated password. To find yours, go through your password manager and search your emails for "welcome" or "confirm your address". [Have I Been Pwned](https://haveibeenpwned.com) also shows which known leaks your address appears in.

Retrieve what you want to keep, erase the profile information, then delete the account: uninstalling the app does not close it. [JustDeleteMe](https://justdeleteme.xyz) lists the deletion links of many services. If the option is nowhere to be found, ask support in writing to delete the account. After that, one cleanup a year is enough to keep things under control.

## Protect your postal address

Every online shop that delivers to your home knows where you live, and so do its leaks. Delivery to a pickup point or a parcel locker avoids giving this address to the seller, provided you do not enter it elsewhere in the order, for example as a billing address when it is not needed. This is not anonymity, as a name and a means of contact are generally still requested.

Remember to destroy the labels too before throwing away your boxes: they often show your name, your address and your phone number.

## Limit what your phone can access

Many apps ask for permissions unrelated to what they do: a flashlight app, for example, has no reason to read your address book. In the privacy settings, review the apps that access the microphone, the camera, your location, your contacts and your photos, and remove everything that is not justified. For the rest, only grant access while the app is in use.

Turn off location, Bluetooth and Wi-Fi when you are not using them; some phones also let you disable the microphone and the camera for the whole system in one tap. Delete the apps you no longer open, and think about the photos you publish: their file may contain the place and time they were taken.

To go further, the article <%= article_link_to(Blog, "grapheneos-private-phone") %> presents a system that gives much finer control over this access.

## Be wary of public Wi-Fi

In a café, a station or a hotel, you know neither who runs the network nor who is on it with you. Preferably go through a [[VPN]]: it encrypts your connection and prevents the network operator, or a malicious neighbor, from seeing the websites you visit. Choose it carefully, as it is then the one that sees your traffic. Failing that, sharing your phone's connection is better than an unknown network.

## Lock down what remains

For the accounts you keep, use a long, unique password created by a manager such as [Bitwarden](https://bitwarden.com) or [KeePassXC](https://keepassxc.org). Turn on two-factor authentication, preferably with an app or a physical key rather than by SMS, starting with your email account: it is the one that lets you reset the other passwords.

Install updates promptly, as they fix flaws that are sometimes already being exploited. Be wary of messages that play on urgency: rather than clicking their link, open the website yourself. And keep a backup of your important files on an unplugged medium.

## Stay realistic

These habits reduce your exposure, they do not make you anonymous. Some procedures will always require your identity, and data that has already been disclosed cannot be taken back. The goal is to stop giving away out of habit what nobody needs to know.

A few habits kept up over time are better than perfect discipline abandoned after a week. Start with the ones that cost nothing, then add the others at your own pace.

## Going further

Once these habits are in place, the next step is to replace the services that live off your data: the article <%= article_link_to(Blog, "degafamisation") %> reviews the alternatives, from the simplest to the most advanced. You can also [communicate privately with Session](<%= tutorial_path("session-messaging") %>), a messaging app that asks for neither a phone number nor an email address.

## Useful links

- [Have I Been Pwned, to find out whether your address appears in a leak](https://haveibeenpwned.com)
- [JustDeleteMe, to find out how to delete an account](https://justdeleteme.xyz)
- [Privacy Guides, a comparison of privacy-respecting tools](https://www.privacyguides.org/en/)
