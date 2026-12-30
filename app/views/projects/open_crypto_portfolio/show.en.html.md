When you start saving in Monero or Bitcoin, you soon end up opening a spreadsheet or an app to know how much you own, what you paid for it and what it is worth today. CoinGecko and CoinMarketCap, for example, tie the list of your holdings to an account, linked to your email address. [Open Crypto Portfolio](https://libremonero.com/portfolio), Bank-Exit's tracking app, does the same job without an account, and without your data leaving your device. This article explains what it can do, how it protects your privacy and how to use it well.

<p class="text-center"><%= link_to "Launch Open Crypto Portfolio", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## A list for your eyes only

Tracking your savings seems harmless. Yet it is one of the most sensitive documents you can keep: it says exactly what you own. Linked to a name, an email address or a phone number, this list becomes valuable to a scammer, and a data leak cannot be undone.

Open Crypto Portfolio solves the problem at the source: the list is never sent. Your transactions, amounts and notes are stored in your browser or on your phone, and all the calculations happen there. The app only uses the internet to request public information, such as market prices or news, without revealing anything about what you own.

<%= image_tag @record.figure, alt: "A tablet shows the value of savings in Monero, Bitcoin, gold and silver, next to a phone locked with a code" %>

## How it differs from CoinGecko or CoinMarketCap

CoinGecko and CoinMarketCap also offer free tracking. The difference lies in what they learn about you. Here is what their official pages and privacy policies say, as of December 2026:

<div class="comparison-table">

|                    | Open Crypto Portfolio  | CoinGecko                | CoinMarketCap          |
| ------------------ | ---------------------- | ------------------------ | ---------------------- |
| Account            | ✅ None                | ❌ Requested             | ❌ Required            |
| Your holdings      | ✅ On your device      | ❌ Tied to your account  | ❌ Tied to your account |
| IP address         | ✅ Not kept            | ❌ Collected             | ❌ Collected           |
| Tracking           | ✅ None                | ❌ Audience measurement  | ❌ Advertising cookies |
| Several devices    | ⚠️ Backup to import    | ✅ Automatic             | ✅ Automatic           |
| Following a wallet | ⚠️ Manual or CSV file  | ✅ Available             | ✅ By public address   |

</div>

The last two rows show the other side of the scale: these services find your tracking on all your devices, and can follow a wallet without you having to enter everything. In return, your list is tied to an account, and CoinMarketCap states that it processes the public address and the transactions of the wallet you entrust to it.

We made the opposite choice. Open Crypto Portfolio asks for a little more effort, but there is no account to hack, and no customer file that could leak.

## A notebook, not a wallet

The word “[[Portfolio|portfolio]]” can be misleading. Open Crypto Portfolio is not a [[Wallet|wallet]]: it holds no cryptocurrency, and can neither receive nor send any. It is a notebook where you write down your purchases, sales and swaps, while your funds stay where they are. If you do not have a wallet yet, start with the tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> The app never needs your [[Seed|seed phrase]] or your private keys. If someone asks you for them in its name, it is a scam.

## Tracking your savings day to day

The prices screen shows Monero, Bitcoin, gold and silver, with charts ranging from one week to the full history. You can add other cryptocurrencies. From the first transaction you record, the app calculates your average purchase price and your gain or loss, and traces how your savings evolve.

Nothing forces you to mix everything together. You can keep several portfolios, for example one for long-term savings and another for everyday spending, and move holdings from one to the other. Each has a space for notes, handy for remembering, two years later, why you made a given choice. And if you already used CoinMarketCap, you can import your history in [[CSV]] format.

Alerts can let you know about a large price movement. Their number is deliberately capped each week: the app favors the long term over the movements of the day.

The app also looks at how cryptocurrencies are used in real life. Its “News” tab follows the growth of their adoption by shops, based on data from [[OSM|OpenStreetMap]], which also powers [our map](<%= maps_path %>). Another tab compares the ways to store a seed phrase, from paper to metal plates.

## Where the prices come from

By default, the app contacts a single service: the [[API]] of our <%= article_link_to(Project, "libremonero") %> service, which requires neither an account nor a key and keeps no record of [[IP]] addresses.

Other sources exist, such as CoinGecko, for the coins LibreMonero does not offer or when it stops responding. They are never used without your consent, because these services see your IP address and the coins you ask for.

On first launch, the app asks how you want to connect, and sends nothing before you answer. Automatic mode, the one we recommend, goes through [[Tor]] when possible, and connects normally otherwise. Direct mode does not try Tor. “Tor only” mode is the strictest: if Tor is not available, no price is displayed, rather than revealing your address.

## Installing the app

On a computer, there is nothing to install: open the [web app](https://libremonero.com/portfolio/web/) in your usual browser or in Tor Browser. Some browsers also offer to install it or add it to the home screen. It then launches like ordinary software, and opens even without a connection.

On Android, a dedicated app adds background notifications. We recommend installing it from the [official page](https://libremonero.com/portfolio) with Obtainium, which takes care of updates, but you can also download the [[APK]] file directly. The app does without Google services, so it works on the phones described in the article <%= article_link_to(Blog, "grapheneos-private-phone") %>.

Finally, the most self-reliant can [[Self-hosting|host the web version themselves]]: it fits in a simple folder of files, with no database.

## Getting off to a good start

Before entering your first transaction, set a lock code and turn on encryption in the settings. Both are optional, but without them, anyone using your device can open the app and read your amounts. Remember this code well: nobody can reset it for you, and without it, your encrypted data is lost.

Then enter your purchases, with the date, the quantity and the price paid for each. If you have many, start with the largest ones, and fill in the rest over time.

Finish with an encrypted backup, exported from the settings and stored somewhere other than on the same device.

> [!TIP]
> Make a new backup after each batch of transactions. As nothing is stored online, a lost phone or a browser whose data is cleared takes your whole history with it.

## Software you can verify

Promising to respect privacy costs nothing; it still has to be verifiable. The [source code](https://gitlab.com/bank_exit/open_crypto_portfolio) of Open Crypto Portfolio is public, under the open source AGPL-3.0 license, and each version is published with its [[Hash|hash]]. Just compare it with the hash of the file you downloaded to know whether it has been modified. The help section of the app also displays this hash, but it is better to calculate it yourself: a modified copy could display anything.

The app is free, with no ads or in-app purchases, and lives on donations in Monero. The price service is funded by the merchants who use LibreMonero to accept payments.

## What you have to accept in return

This discretion takes a little more work. The app connects neither to your wallets nor to exchanges: apart from the CSV import, it is up to you to record each operation. It does not sync your devices with each other either. To find your tracking on your phone, you have to export a backup from the computer, then import it.

That is the price of a tool that knows nothing about you.

## Going further

The easiest way is to try it: [open the app](https://libremonero.com/portfolio/web/), add a transaction and see whether the tool suits you. Ideas, bug reports and contributions are welcome on GitLab.

And if you want to apply the same logic to the rest of your digital life, the article <%= article_link_to(Blog, "degafamisation") %> reviews the alternatives to the services of the web giants.

## Useful links

- [Official page of Open Crypto Portfolio](https://libremonero.com/portfolio)
- [Web app](https://libremonero.com/portfolio/web/)
- [Source code](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [List of the servers contacted by the app](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md) (in French)
- Tracking and accounts: [CoinGecko help](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [CoinMarketCap guide](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Privacy policies compared: [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
