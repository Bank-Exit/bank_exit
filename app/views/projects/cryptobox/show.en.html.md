To receive a donation or a payment in cryptocurrency, all you need is an address. You still have to show it: almost a hundred characters pasted at the bottom of a page do not inspire trust, and nobody will type them by hand. [CryptoBox](https://monero-map.org/crypto_box), our free tool, turns that address into a clean banner with a QR code, to stick on a shop window or place on a website. This article shows how to create yours and use it.

<p class="text-center"><%= link_to "Create my banner", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Sticker or donation banner

CryptoBox makes two kinds of visuals. The first is a sticker for merchants, to put on the door or next to the till, so that customers know they can pay this way. The second is a donation banner, for an association, a creator or a free software project.

In both cases, you choose between Monero, Bitcoin and [[G1|June]]. Each banner covers a single currency. If you accept several, create one for each.

[![Three CryptoBox stickers for Monero, Bitcoin and June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Creating yours

Select the currency, then paste your receiving address. You will find it in your [[Wallet|wallet]], on the screen used to receive a payment. If you do not have one yet, start with the tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

You can then add a name or nickname, along with a website address or a contact email. The banner appears with its QR code, and you can print it or save it as an image.

> [!TIP]
> Before printing, scan the code with another phone and send yourself a tiny amount. A mistake in the address is easy to fix on screen, much less so on fifty stickers.

## Displaying it on a website

For a website, CryptoBox provides HTML code to copy and paste, along with the image. A simpler version contains only the image and the address. Once in place, the banner no longer depends on CryptoBox: if the tool disappeared, yours would keep working.

The money goes straight to your wallet. CryptoBox collects nothing and takes no fee, since all it does is lay out your address.

## An address everyone can see

Anyone can read an address displayed in public, and the three currencies do not behave in the same way. With Bitcoin and June, transactions can be traced: whoever knows the address can look up the amounts received. With Monero, that information stays unreadable. If you would rather not reveal your total donations, choose Monero.

## Using the tool offline

The [source code](https://github.com/Bank-Exit/Crypto_Box_sticker) is public, under the free AGPL-3.0 licence. You can download the archive, unzip it and open the `index.html` file in your browser: CryptoBox then runs from your own computer.

## What it does not do

CryptoBox displays an address, nothing more. It does not calculate an amount, does not tell you when a payment arrives and cannot say which customer paid. For an online shop, that tracking is the job of <%= article_link_to(Project, "libremonero") %>. For a physical shop, the tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presents the tools for taking payments.

For now, the interface is only available in French. We plan to translate it into English.

## Useful links

- [CryptoBox](https://monero-map.org/crypto_box)
- [Source code](https://github.com/Bank-Exit/Crypto_Box_sticker)
