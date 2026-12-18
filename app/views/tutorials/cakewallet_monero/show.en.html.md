Leaving your cryptocurrencies on an exchange means handing them over to a third party, which can freeze your account, go bankrupt or pass on your data. This tutorial shows you how to take back control with **Cake Wallet**, a free and open source [[Wallet|non-custodial wallet]]: you create your own Monero wallet, back up your [[Seed|recovery phrase]], then learn how to receive, send, buy and spend your [[XMR]].

> [!IMPORTANT]
> This tutorial follows the collective's "Living without a bank" video. Allow about a quarter of an hour, following the steps on your phone.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: '15-minute "Living without a bank" tutorial - Cake Wallet and Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## Why a non-custodial wallet?

A non-custodial wallet is a wallet whose private keys are held by you alone. Nobody else can freeze your funds or ask you to justify a payment: the app simply signs, on your phone, the transactions you decide to send. That is the whole point of the saying "not your keys, not your coins".

This freedom comes at a price: the security of your funds rests with you. There is no customer service to reset a password, which is why backing up your recovery phrase, described below, is the most important step of this tutorial.

Four apps are used in the video:

| App         | Purpose                                             |
| ----------- | --------------------------------------------------- |
| Cake Wallet | Monero and Bitcoin wallet                           |
| Relai       | Buying Bitcoin to a non-custodial wallet            |
| BTC Map     | Map of businesses accepting Bitcoin                 |
| Bitrefill   | Gift cards from mainstream stores, paid with crypto |

## Install Cake Wallet

Download the app from the official website, [cakewallet.com](https://cakewallet.com), which links to the various installation sources. On Android, you can choose between Google Play, F-Droid and the APK file downloaded directly: the last two spare you from depending on Google's app store. Cake Wallet is also available on iPhone and on desktop.

> [!WARNING]
> Only install Cake Wallet from the links on its official website. Fake wallet apps regularly appear in app stores to steal their users' funds.

## Create your Monero wallet

When you open the app, accept the terms of use, choose **Create a new wallet**, then set a PIN code. This code only protects access to the app on your phone: it cannot restore the wallet. Pick one that differs from your phone's unlock code, so that someone who saw you type it cannot open your wallet as well.

Cake Wallet supports several cryptocurrencies. Select **Monero (XMR)**, name your wallet, then choose the format of the recovery phrase. The video uses the **Legacy 25-word** format, the most widespread among Monero wallets.

## Back up your recovery phrase

Cake Wallet then displays your 25-word recovery phrase. These words are your wallet: they let you restore it on a new phone after a loss, a theft or a breakdown. Conversely, anyone who knows them can empty your funds without ever touching your phone.

Copy them by hand, on paper, in order, and check every word. For large amounts, an engraved metal plate withstands fire and water better, and several copies kept in different places protect you from a disaster.

> [!CAUTION]
> Never take a photo or a screenshot of your recovery phrase, never store it in a cloud or a notes app, and never give it to anyone, not even someone claiming to be Cake Wallet support.

## Display amounts in euros

By default, Cake Wallet may show the value of your balance in dollars. To switch to euros, open the settings, go to **Display** and select **EUR** as the currency.

## Receive Monero

To receive a payment, tap **Receive**: the app shows your Monero address as text and as a QR code. Both represent the same address; give either one to the person who is paying you, by copying the address or letting them scan the QR code.

The payment appears in the app shortly after it is sent, but it still has to be confirmed by the Monero network. The corresponding balance stays unavailable for about twenty minutes, while the transaction is included in several blocks.

## Send Monero

To pay, tap **Send**, then enter the recipient's address or, better, scan their QR code: a Monero address is nearly a hundred characters long, and a typo is easily made. Then enter the amount, add a note if you wish, and confirm.

Monero transaction fees are low, usually a few cents. Cake Wallet lets you raise the priority of the transaction, and therefore its fees, if you are in a hurry.

> [!TIP]
> Before sending a payment, check that the app is synchronized with the network. A wallet that is not up to date may show a wrong balance or fail to send the transaction.

## Buy Monero with euros

Cake Wallet lets you buy Monero without leaving the app. Tap **Buy**, choose one of the providers offered and the amount you want, then make the requested bank transfer. Your Monero address is filled in automatically: the XMR arrive straight in your wallet.

These providers usually charge between 1 and 3% in fees, and they may require identity verification ([[KYC]]) depending on the amount. If you would rather avoid it, the tutorial [Buy Monero without KYC](<%= tutorial_path("monero-nokyc") %>) presents another method.

## Spend your Monero

The simplest way to spend your XMR is to pay a merchant who accepts them directly. The [Bank-Exit map](<%= maps_path %>) lists the businesses accepting Monero or Bitcoin, near you as well as online.

If no business is within reach yet, services such as Bitrefill sell gift cards and top-ups for many mainstream stores, payable in cryptocurrencies.

## Security best practices

Once your wallet is set up, a few habits are enough to keep it safe: keep your recovery phrase offline, check the recipient's address before each payment, and update the app regularly. Keep on your phone only what you could afford to lose, like the cash in a purse, and never use a wallet whose keys you do not hold.

You now have a personal Monero wallet, with which you can receive, send, buy and spend XMR without depending on any intermediary. Financial sovereignty starts there: with control of your own keys.
