Having bitcoins or moneros on your phone is one thing. Knowing where to spend them is another. The Bank-Exit map lists businesses around the world that accept [[BTC|Bitcoin]], [[XMR|Monero]] or [[G1|June]]: restaurants, places to stay, craftspeople, health professionals and many more. This article explains how to find an address, where the information comes from and how to add a business.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![The merchant map](/pwa/screenshot-wide-en.jpg)](<%= maps_path %>)

## Finding a business

If you know what you are looking for, type a name, an address or a keyword in the search box. Otherwise, start with the filters: pick a country, a type of business and the currency you want to pay with. The map covers Bitcoin, Monero and June, as well as gold and silver.

Other options narrow the list down. You can keep only the businesses that are open right now, those that deliver, those added recently or those that do not ask for [[KYC|identity verification]]. Another option leaves out the businesses that only take Bitcoin over the [[LN|Lightning]] network.

Clicking on a business opens its page, with the currencies it accepts and whatever else is known about it, such as its address or opening hours. If you would rather not use a map, the same results can be shown as a grid or a table.

> [!TIP]
> Call ahead before a long trip. A change of owner or of habits is not always reported straight away.

## Taking the map with you

When you travel, the network tends to drop at the worst moment. You can export the businesses on display to a [[GPX]] file, then open it in a map app that works offline. The tutorial <%= article_link_to(Tutorial, "import-merchants-in-comaps") %> covers each step.

The map can also be displayed on another website, such as that of a local association, and limited to one country or one currency. See the tutorial <%= article_link_to(Tutorial, "documentation-embed-map") %>.

## Where the information comes from

The map is built on [[OSM|OpenStreetMap]], a free map of the world that anyone can add to, a little like Wikipedia. We therefore keep no private list of merchants: we read OpenStreetMap's public data four times a day to update the map.

This has a pleasant side effect. A business added for our map benefits every app that uses OpenStreetMap, and a correction made elsewhere eventually reaches us.

## Adding a business

Has your baker just taken a first payment in Monero? The form <%= link_to "Suggest a merchant", new_merchant_proposal_path %> lets you report it, even if you know nothing about OpenStreetMap. Every suggestion is reviewed before it is added. Once the business is in OpenStreetMap, it shows up on the map at the next update.

OpenStreetMap only accepts real places. A business that exists purely online cannot be listed there: it belongs in our directory rather than on the map.

## If you run a business

Being on the map means being found by customers who are looking for exactly this way to pay. You first need to be able to take payments: the tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> goes through the steps one by one, from the wallet to the accounts. Then suggest your business using the same form as everyone else.

Remember to tell the customers who already walk through your door. With <%= link_to "CryptoBox", project_path("cryptobox") %>, you can print a sticker for your window or till.

## What to keep in mind

The map is only as good as its contributions. Some regions are well covered, others are nearly empty, and an entry can be out of date. If you spot a mistake, report it from the business's page: you will save the next person a wasted trip.

## Useful links

- [The merchant map](<%= maps_path %>)
- [Suggest a merchant](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
