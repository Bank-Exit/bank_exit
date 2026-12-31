Spiegare Bitcoin e Monero al tuo fornaio tra due clienti non è facile. abbiamo creato il nostro volantino per momenti come questi: un opuscolo di sei pagine da stampare e lasciare sul banco, che risponde alle prime domande e mostra come accettare un pagamento. Questo articolo presenta cosa c'è dentro, poi un'altra guida che puoi distribuire.

<p class="text-center"><%= link_to "Apri il volantino (PDF)", "/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Volantino Bitcoin e Monero del collettivo Bank-Exit"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_EN_English/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank do %>
      Scarica il <strong>Bitcoin & Monero</strong> volantino completo da
      <strong>GitHub</strong>
    <% end %>
  </figcaption>
</figure>

## Le domande che tutti fanno

La prima metà dell'opuscolo si legge come una conversazione. Perché queste due valute invece di altre? Il prezzo è stabile? Chi le usa già? Quanto costa un pagamento? Possono essere rubate? Ogni domanda riceve una risposta breve.

Il volantino non nasconde i punti scomodi. Dice che il prezzo è volatile, e che i pagos Bitcoin possono essere tracciati mentre i pagos Monero no. Sottolinea anche la [[Seed|frase di recupero]], da scrivere su carta o incidere nel metallo, e mai conservare su un telefono o computer.

## Accettare un primo pagamento

La seconda metà è pratica, in quattro passi: scarica Cake Wallet, crea un [[Wallet|wallet]], scrivi le sue parole, poi impara come un cliente può ottenere i suoi primi monero. Per seguire questi passi schermo per schermo, leggi il tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

L'opuscolo suggerisce poi posti dove spendere ciò che hai ricevuto, iniziando dalla [mappa](<%= maps_path %>) e <%= link_to "Freedom Grocers", project_path("grocery") %>. Menziona anche strumenti più avanzati, per un'attività con dipendenti o un negozio online.

## Cosa viene dopo

L'ultimo pannello è per i commercianti che hanno appena fatto il salto. Suggerisce di mettere un logo in vetrina, dare al commercialista una lista delle transazioni una volta al mese, farsi elencare sulla mappa e farcelo sapere, così possiamo aiutare.

La contabilità è spesso ciò che preoccupa di più le persone. Il tutorial <%= article_link_to(Tutorial, "accounting") %> viene con un foglio di calcolo gratuito. È stato scritto pensando alle imprese francesi, come anche il consiglio contabilistico nel volantino, quindi controlla le regole del tuo paese.

## Una guida dedicata a Monero

Per i commercianti che vogliono sapere di più su Monero, Schmidt1024 ha realizzato un libretto illustrato. Si abbina bene al volantino.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_en.jpg", alt: "Guida Monero per i Commercianti" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet", target: :_blank do %>
      <strong>Monero per i Commercianti</strong> — guida illustrata di
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## Cosa il volantino non fa

Sei pagine non sostituiscono una formazione adeguata, e l'opuscolo non è consiglio di investimento, come dice lui stesso. La versione inglese risale a marzo 2025, quindi le commissioni e i servizi che menziona potrebbero essere cambiati. Per prenderti il tempo di capire tutto, il tutorial <%= article_link_to(Tutorial, "crash-course") %> inizia dall'inizio.

## Link utili

- [Il volantino in formato PDF](/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf)
- [Il libretto di Schmidt1024](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
