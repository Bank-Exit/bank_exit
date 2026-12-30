The usual rankings sort cryptocurrencies by their value on the markets. They tell you how much money is invested in them, but nothing about how they are used: how many businesses actually accept them? That is the question answered by [CoinAdoptionScore](https://coinadoptionscore.com), the indicator created by Bank-Exit. It compares the number of businesses that accept a currency with the value the market gives it. This article explains how the score is calculated, how to read it and where its limits are.

<p class="text-center"><%= link_to "See the ranking", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Price does not tell the whole story

A cryptocurrency's market capitalization is its price multiplied by the number of units in circulation. It shows what buyers are willing to pay, not what they do with their coins. A currency can be worth billions and be accepted nowhere.

Businesses tell us something else. A restaurant owner who puts Monero in the window has set up a wallet and agrees to be paid that way. This can be counted, and that is what CoinAdoptionScore does.

## How the score is calculated

The formula fits on one line: the number of businesses, divided by the market capitalization in billions of dollars. Take a currency accepted by 500 businesses and worth 10 billion dollars. Its score is 50, meaning 50 businesses for every billion.

The higher the score, the more the currency is used relative to its price. A small currency that is popular with merchants can therefore rank ahead of a giant.

Businesses are counted using [[OSM|OpenStreetMap]], the free map on which [our own map](<%= maps_path %>) is also built. [[ATM|Cash machines]] are left out, because they are used to buy or sell cryptocurrency, not to pay for a purchase. Market capitalizations come from CoinMarketCap.

<%= image_tag @record.figure, alt: "Example calculation: 500 businesses divided by 10 billion dollars give a score of 50" %>

## What the table shows

We follow around fifteen cryptocurrencies. Next to the score, the table gives the number of businesses, how it has changed over three months and the market capitalization. A chart traces its progress over time.

Other columns rate the privacy and sovereignty of each currency. Those that protect privacy by default are distinguished from those where you have to turn an option on.

All the data can be downloaded in [[CSV]] and [[JSON]] formats, so you can redo the calculations yourself or draw your own charts.

## Why only these currencies

There are thousands of cryptocurrencies, and we have made a selection. We keep projects with open source code and a fair launch, whose network relies at least partly on [[PoW|proof of work]]. This is a deliberate choice, and it explains why some familiar names are missing.

## Reading the score with care

The result depends on two numbers that both move. If a currency's price halves, its score doubles without a single extra business accepting it. So always look at the number of businesses and how it is changing, not just at the ranking.

Data can also be missing. In December 2026, for example, the market capitalization of several currencies, including Bitcoin, was unavailable, and their score was shown as zero, even though Bitcoin had more than 30,000 businesses. A zero does not always mean that nobody uses the currency.

Lastly, the score depends on the businesses listed in OpenStreetMap. Those that nobody has reported do not count, and the score says nothing about how many payments are actually made.

> [!WARNING]
> A good score does not mean that a currency will gain value. It measures use, and is not advice to buy.

## Improving the measurement

If a business near you accepts Bitcoin or Monero and is not on the map, you can report it with the form <%= link_to "Suggest a merchant", new_merchant_proposal_path %>. Once added to OpenStreetMap, it can be counted too.

Our app <%= article_link_to(Project, "open-crypto-portfolio") %> follows this adoption too: its "News" tab shows how the number of businesses is growing, based on OpenStreetMap data.

## Useful links

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
