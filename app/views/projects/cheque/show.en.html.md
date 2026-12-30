Giving a little Monero, Bitcoin or June to someone who has no wallet soon turns into a computer lesson. Our [cheque generator](https://monero-map.org/cheque) gets around the problem: you print a paper cheque, slip it into an envelope, and the person cashes it whenever they are ready, by scanning a QR code. This article explains how to prepare one, how to cash it and which precautions to take.

<p class="text-center"><%= link_to "Create a cheque", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## A wallet printed on paper

The word "cheque" describes the object well, but not how it works. A bank cheque is a promise: the bank will take the money from your account later. Here, the money is already there. Each cheque is a brand new [[Wallet|wallet]] (Monero, Bitcoin or June), to which you send the amount before giving it away.

The QR code printed on the right contains this wallet's [[Seed|recovery phrase]]. The words are also written underneath, in case the code becomes unreadable. On the left are the amount, the creation date and a "used on" line to fill in. The text on the cheque is in French.

<figure>
  <%= image_tag @record.figure, alt: "Three paper cheques on a table: Monero, Bitcoin and June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Illustration with dummy codes.
  </figcaption>
</figure>

## Preparing a cheque

On the generator page, choose a design: France, Switzerland, Armenia, the United States and Mexico each have their own, and France has several regional versions. Then choose the currency (Monero, Bitcoin or June) and enter the amount, in that currency or in euros. The conversion uses the current rate.

Click on "Générer les chèques", then send the amount from your own wallet. To practise without spending anything, you can create empty test cheques. All that is left is to print the page on an ordinary A4 sheet and cut it out.

This video, in French, shows the whole process:

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "CRYPTO CHEQUE MONERO - Accelerating adoption, tangible and without a phone #MoneroCheque",
created_at: "2024-10-26"
) %>

## Cashing it

The person who receives the cheque installs a wallet for the cheque's currency on their phone, then restores the cheque's wallet using the QR code or the printed words. The amount appears once the wallet has synced.

Advise them to move the funds straight away to a wallet they created themselves. As long as the money stays in the cheque's wallet, anyone who has seen the words can spend it. To create their own: <%= article_link_to(Tutorial, "cakewallet-monero") %> (for Monero) and <%= article_link_to(Tutorial, "crash-course") %> (for Bitcoin).

> [!WARNING]
> Look after a cheque as you would a banknote: whoever holds it, or has taken a photo of it, can cash it. Never publish it online or send it through a messaging app.

## When to use it

The cheque suits small amounts and first times: a birthday, an introductory workshop, a thank-you to a volunteer. There is something to hold, and the technical part can wait until tomorrow.

For an everyday payment between two people who already have wallets, it adds nothing. A direct transfer is quicker and safer.

## Where the idea comes from

We did not invent the principle. We borrowed it from the G-chèques, the paper cheques with QR codes made by the [[G1|June]] community, and adapted it to Monero and Bitcoin.

Nor does it create money or banknotes. The cheque simply carries money that already exists.

## Useful links

- [The cheque generator](https://monero-map.org/cheque)
- [The video demonstration](https://www.youtube.com/watch?v=mK3AaPkwxSk)
