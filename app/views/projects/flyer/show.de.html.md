Bitcoin und Monero deinem Bäcker zwischen zwei Kunden zu erklären ist nicht einfach. Wir haben unseren Flyer für solche Momente erstellt: ein sechsseitiges Faltblatt zum Drucken und Auf-den-Tresen-Legen, das die ersten Fragen beantwortet und zeigt, wie man eine Zahlung annimmt. Dieser Artikel präsentiert, was drin ist, dann einen anderen Leitfaden, den du aushändigen kannst.

<p class="text-center"><%= link_to "Den Flyer öffnen (PDF)", "/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Bitcoin- und Monero-Flyer des Bank-Exit-Kollektivs"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_EN_English/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank do %>
      Den vollständigen <strong>Bitcoin & Monero</strong>-Flyer von
      <strong>GitHub</strong> herunterladen
    <% end %>
  </figcaption>
</figure>

## Die Fragen, die jeder stellt

Die erste Hälfte des Faltblatts liest sich wie ein Gespräch. Warum diese beiden Währungen statt anderer? Ist der Preis stabil? Wer verwendet sie bereits? Wie viel kostet eine Zahlung? Können sie gestohlen werden? Jede Frage erhält eine kurze Antwort.

Der Flyer versteckt die heiklen Punkte nicht. Er sagt, dass der Preis volatil ist und dass Bitcoin-Zahlungen nachverfolgt werden können, während Monero-Zahlungen es nicht können. Er betont auch die [[Seed|Wiederherstellungsphrase]], die auf Papier geschrieben oder in Metall graviert und niemals auf einem Telefon oder Computer aufbewahrt werden sollte.

## Eine erste Zahlung annehmen

Die zweite Hälfte ist praktisch, in vier Schritten: Cake Wallet herunterladen, eine [[Wallet|Wallet]] erstellen, ihre Wörter aufschreiben, dann lernen, wie ein Kunde seine ersten Moneros bekommen kann. Um diese Schritte Bildschirm für Bildschirm zu folgen, lies das Tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Das Faltblatt schlägt dann Orte vor, um das Empfangene auszugeben, beginnend mit [der Karte](<%= maps_path %>) und <%= link_to "Freedom Grocers", project_path("grocery") %>. Es erwähnt auch fortgeschrittenere Werkzeuge für ein Unternehmen mit Angestellten oder einen Online-Shop.

## Was als Nächstes kommt

Das letzte Panel ist für Händler, die gerade den Sprung gewagt haben. Es schlägt vor, ein Logo ins Schaufenster zu stellen, dem Buchhalter einmal im Monat eine Liste der Transaktionen zu geben, auf der Karte gelistet zu werden und es uns wissen zu lassen, damit wir helfen können.

Buchhaltung ist oft das, was die Menschen am meisten beunruhigt. Das Tutorial <%= article_link_to(Tutorial, "accounting") %> kommt mit einer kostenlosen Tabelle. Sie wurde mit französischen Unternehmen im Hinterkopf geschrieben, wie auch der Buchhaltungsrat im Flyer, also überprüfe die Regeln deines eigenen Landes.

## Ein Leitfaden, der Monero gewidmet ist

Für Händler, die mehr über Monero wissen möchten, hat Schmidt1024 ein illustriertes Heft gemacht. Es passt gut zum Flyer.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_en.jpg", alt: "Monero für Händler-Leitfaden" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet", target: :_blank do %>
      <strong>Monero für Händler</strong> — illustrierter Leitfaden von
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## Was der Flyer nicht tut

Sechs Panels sind kein Ersatz für eine proper Schulung, und das Faltblatt ist keine Anlageberatung, wie es selbst sagt. Die englische Version stammt von März 2025, also können sich die Gebühren und Dienste, die es erwähnt, geändert haben. Um sich die Zeit zu nehmen, alles zu verstehen, beginnt das Tutorial <%= article_link_to(Tutorial, "crash-course") %> von vorn.

## Nützliche Links

- [Der Flyer im PDF-Format](/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf)
- [Schmidt1024s Heft](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
