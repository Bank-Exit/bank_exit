Explaining Bitcoin and Monero to your baker between two customers is not easy. We created our flyer for moments like these: a six-panel leaflet to print and leave on the counter, which answers the first questions and shows how to accept a payment. This article presents what is in it, then another guide you can hand out.

<p class="text-center"><%= link_to "Open the flyer (PDF)", "/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Bitcoin and Monero flyer by the Bank-Exit collective"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_EN_English/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank do %>
      Download the complete <strong>Bitcoin & Monero</strong> flyer from
      <strong>GitHub</strong>
    <% end %>
  </figcaption>
</figure>

## The questions everyone asks

The first half of the leaflet reads like a conversation. Why these two currencies rather than others? Is the price stable? Who already uses them? How much does a payment cost? Can they be stolen? Each question gets a short answer.

The flyer does not hide the awkward points. It says that the price is volatile, and that Bitcoin payments can be traced while Monero payments cannot. It also stresses the [[Seed|recovery phrase]], to be written on paper or engraved in metal, and never kept on a phone or computer.

## Accepting a first payment

The second half is practical, in four steps: download Cake Wallet, create a [[Wallet|wallet]], write down its words, then learn how a customer can get their first moneros. To follow these steps screen by screen, read the tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

The leaflet then suggests places to spend what you have received, starting with [the map](<%= maps_path %>) and <%= link_to "Freedom Grocers", project_path("grocery") %>. It also mentions more advanced tools, for a business with employees or an online shop.

## What comes next

The last panel is for merchants who have just taken the plunge. It suggests putting a logo in the window, giving the accountant a list of transactions once a month, getting listed on the map and letting us know, so that we can help.

Accounting is often what worries people most. The tutorial <%= article_link_to(Tutorial, "accounting") %> comes with a free spreadsheet. It was written with French businesses in mind, as was the accounting advice in the flyer, so check the rules of your own country.

## A guide dedicated to Monero

For merchants who want to know more about Monero, Schmidt1024 has made an illustrated booklet. It goes well with the flyer.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_en.jpg", alt: "Monero for Merchants guide" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet", target: :_blank do %>
      <strong>Monero for Merchants</strong> — illustrated guide by
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## What the flyer does not do

Six panels are no substitute for proper training, and the leaflet is not investment advice, as it says itself. The English version dates from March 2025, so the fees and services it mentions may have changed. To take the time to understand everything, the tutorial <%= article_link_to(Tutorial, "crash-course") %> starts from the beginning.

## Useful links

- [The flyer in PDF format](/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf)
- [Schmidt1024's booklet](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
