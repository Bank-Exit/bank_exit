Crowdfunding platforms such as Leetchi or GoFundMe belong to private companies. They can suspend a fundraiser they dislike, demand supporting documents or block access to the funds, and they have already done so for perfectly legal causes. A Monero fundraiser avoids this risk: donations go straight to your wallet, with no financial intermediary able to hold them back. This tutorial shows you how to create one with **Kuno**, a dedicated open source platform.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "Create an UNSTOPPABLE fundraiser in 10 minutes with Monero and KUNO!",
created_at: "2024-08-07"
) %>

{{toc}}

## Why a Monero fundraiser?

With a Monero fundraiser, each donation is a transaction sent directly to your address. Once confirmed, it can be neither reversed nor blocked, and no company holds the money on your behalf. Kuno only presents the project and displays the donations received: if the website went down, the funds already raised would remain in your wallet, and your supporters could keep sending donations to the same address.

On top of this censorship resistance, Monero keeps its transactions private. Donors remain anonymous, yet you can prove the amounts received and their dates, which lets you stay accountable without exposing anyone.

## Discover Kuno

[Kuno](https://kuno.anne.media) hosts all kinds of fundraisers: documentaries, artistic projects, citizen initiatives, humanitarian aid, translations or community projects. Each page presents the project and its organizer, the funding goal, the Monero receiving address with its QR code, and the history of donations. To contribute, a donor only has to scan the QR code or copy the address from their own wallet.

The collective's first fundraiser, set up to support farmers, is a good example. It raised more than 5.65 [[XMR]] from about thirty contributors, several hundred euros at the time. Its page details how the funds are meant to be used, with photos, and anyone can follow the history of donations there.

## Prepare your Monero wallet

Kuno needs two pieces of information from your wallet: your primary address, to receive the donations, and your private view key, to display them. If you do not have a wallet yet, first follow the tutorial [Install and use Cake Wallet with Monero](<%= tutorial_path("cakewallet-monero") %>). Ideally, create a wallet dedicated to the fundraiser, separate from the one you use every day.

### Get your primary address

In Cake Wallet, tap **Receive** on the main screen and copy your address. Make sure it is the primary address, which starts with `4`, and not a subaddress, which starts with `8`: Kuno can only track donations with the primary address.

### Get your private view key

The private view key lets you see the payments received by a wallet, but not spend them. It is what allows Kuno to detect donations and compute the amount raised, without ever being able to touch your funds.

To display it in Cake Wallet, open the settings, go to **Security and backup**, choose **Show seed and keys** and enter your PIN code. Scroll down to the `Secret view key` line and copy only this key.

> [!CAUTION]
> Never share your [[Seed|recovery phrase]] or your private spend key (`Secret spend key`), with Kuno or anyone else: they give full access to your funds.

## Create the fundraiser

Go to [Kuno](https://kuno.anne.media) and click **Start a Kuno**. Start with the title, then the description, which will earn you most of the donors' trust. Explain who you are, why you are launching this fundraiser, how the money will be used and what you hope to achieve. Also say how to contact you or check your identity, for example by linking to your website or social networks if you already have a community. Images, tags and contact links complete the page.

Then set the goal, in Monero. A realistic amount is best: a first fundraiser that reaches its goal reassures contributors and gives momentum to the next ones.

Finally, enter your Monero address, your private view key and a password. The email address is optional, but it will let you edit the fundraiser later and get a notification for each donation. Click **Start**: your fundraiser is online.

## Receive and track donations

Your page now displays the QR code, the address, the goal and the progress of the fundraiser. To donate, your supporters open their Monero wallet, scan the QR code, choose an amount and send the transaction. Thanks to the private view key, each donation appears automatically on the fundraiser.

Kuno, however, only sees incoming payments: what you spend from this wallet stays private. If you want to report on how the funds are used, post updates about the project in the description yourself.

## Best practices

A successful fundraiser relies on trust. Keep your recovery phrase offline, use a wallet dedicated to the fundraiser, explain clearly how the funds will be used and give contributors ways to check who you are. You take back control of how your projects are funded, with no intermediary able to stop them.
