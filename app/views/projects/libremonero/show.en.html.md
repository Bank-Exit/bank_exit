Receiving a payment in Monero is simple. Knowing which of today's twenty customers has just paid is much less so, because Monero does not show who sends the money. [LibreMonero](https://libremonero.com), Bank-Exit's payment detection service, takes care of this for online shops: it spots each payment, matches it with the right order and tells your site, without ever touching the funds. This article explains how it works, what you entrust to us and how much it costs.

<p class="text-center"><%= link_to "Discover LibreMonero", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## One address per order

A Monero wallet can create as many receiving addresses as you like. They are called subaddresses: they are all different, but the money ends up in the same place.

LibreMonero assigns one to each order. If Alice and Bruno buy the same item at the same time, each sees a different address at checkout. When a payment reaches Alice's address, there is no doubt: her order is the one that has been paid.

<%= image_tag @record.figure, alt: "A tablet lists three orders, each with its own address and payment status" %>

## It sees the payments, but cannot spend them

A Monero [[Wallet|wallet]] has two keys. The view key shows the amounts coming in. The spend key sends them out. LibreMonero only asks for the first, and stores it encrypted.

Your customers therefore pay directly into your wallet. LibreMonero never holds the money and can neither block it nor move it.

> [!WARNING]
> LibreMonero does not need your spend key or your [[Seed|recovery phrase]]. Do not give them to anyone, even someone claiming to be our technical support.

## The path of a payment

Your customer confirms their basket and gets the address and the amount to send. They have one hour to pay. As soon as the transaction is spotted, within seconds, the order is marked as "detected".

The network then confirms the payment. LibreMonero treats it as final after ten confirmations, or around twenty minutes. For a coffee, detection may be enough. For a computer, wait for confirmation before shipping.

If the customer has not sent enough, the order is marked as underpaid and is watched for twenty-four hours, giving them time to send the difference.

## Installing it on your site

Allow around ten minutes for the setup, with no server to manage. You create an account, for which a nickname is enough, then enter your wallet's address and view key. A dashboard then shows the payments received.

The simplest option is to add a payment button to your page. Developers also have an [[API]] and webhooks, which are messages sent automatically to your site when a payment changes status. Everything is described in the [documentation](https://libremonero.com/docs), and a [demo](https://libremonero.com/demo) lets you see the result before signing up.

BTCPay Server, the other well-known free solution, requires you to install and maintain your own server. It makes you more independent, but takes more work.

## Pricing

LibreMonero takes no commission on your sales. You pay according to the number of payments to detect. These are our plans in December 2026:

|                   | Free            | Pro                         |
| ----------------- | --------------- | --------------------------- |
| Price             | $0              | $10 per month or $80 a year |
| Payments detected | 100 per month   | 100,000 per month           |
| Detection time    | 5 to 10 seconds | 3 seconds                   |

The free plan allows an extra 50% if you go over. Beyond that, your customers can still pay and the money does reach your wallet, but automatic detection stops until the first of the following month. A custom plan is available for larger volumes.

## What we know about you

We do not ask for [[KYC|identity verification]] and do not keep [[IP]] addresses. The service can also be reached through [[Tor]].

You should still be aware of what the view key allows. Whoever holds it knows the amounts you receive and when. To limit what you hand over to us, create a wallet reserved for your shop, separate from your savings.

## Who uses it

Our marketplace, <%= link_to "Freedom Grocers", project_path("grocery") %>, takes its payments with LibreMonero. Monero Feeder uses it too. Our app <%= article_link_to(Project, "open-crypto-portfolio") %> relies on its free price service to show what your savings are worth.

## What is not ready yet

We are working on a terminal for physical shops and on extensions for website builders. We will also publish an open source community edition. Until then, you have to trust us on how the view keys are stored.

If you take payments over the counter, the tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> presents solutions you can use today.

## Useful links

- [LibreMonero](https://libremonero.com)
- [Demo](https://libremonero.com/demo)
- [Documentation](https://libremonero.com/docs)
- [Pricing](https://libremonero.com/pricing)
- [Help](https://libremonero.com/help)
