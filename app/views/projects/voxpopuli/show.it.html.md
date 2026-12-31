Un'associazione deve scegliere il suo prossimo progetto, i proprietari di un edificio sono divisi tra due preventivi, un team vuole fissare la data della sua prossima riunione. Le persone spesso finiscono per votare a_show di mani, davanti a tutti, o con un sondaggio online senza sapere cosa registra. Con [Vox Populi](https://vote.libre-market.com), lo strumento di votação di Bank-Exit, puoi organizzare una ভোটazione anonima in cui tutti partecipano dal proprio telefono, senza creare un account. Questo articolo copre come funziona, cosa garantisce e quando un'urna di cartone è ancora la scelta migliore.

<p class="text-center"><%= link_to "Apri Vox Populi", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Nella stanza o a distanza

In una riunione, l'organizzatore proietta la domanda su uno schermo. I partecipanti scansionano un codice QR, votano sul loro telefono, e i risultati appear in diretta. Non c'è app da installare.

A distanza, basta un link. Tutti votano quando possono, finché la votação si chiude. Funziona bene per le questioni quotidiane, quando riunire tutti sarebbe troppo.

L'abbiamo progettato per associazioni, condomini, consigli locali, cooperative, sindacati e scuole, ma nulla ti impedisce di usarlo per scegliere un ristorante.

<%= image_tag @record.figure, alt: "Un tablet mostra i risultati in diretta di una votação, accanto ai telefoni di due partecipanti" %>

## Organizzare una votação

Solo l'organizzatore ha bisogno di un account. Un soprannome, un indirizzo email e una password bastano. Scrive la domanda, sceglie il metodo di votação, poi condivide il link o il codice QR. Per controllare chi partecipa, può distribuire codici di invito che funzionano solo una volta.

Quando la votação si chiude, Vox Populi produce un rapporto insieme alla sua [[Hash|impronta digitale]]. Se qualcuno cambia il documento più tardi, l'impronta digitale non corrisponde più.

## Scegliere il modo giusto di votare

Come vengono contati i voti a volte cambia il risultato. Vox Populi offre quindi quattro metodi:

- Il **voto di maggioranza** è il più noto: una persona, una scelta.
- Il **voto di approvazione** ti permette di spuntare ogni opzione che ti conviene. È pratico per concordare una data.
- Il **giudizio di maggioranza** significa dare un voto a ogni proposta.
- Il **voto a punteggio** significa dare punti a ogni proposta.

Gli ultimi due aiutano a trovare la proposta che soddisfa il maggior numero di persone quando le opinioni sono divise.

In ogni caso, i voti in bianco vengono contati separatamente.

## Come viene protetta l'anonimato

Una votação online deve risolvere una contraddizione: verificare che hai diritto di votare, senza sapere come hai votato. Vox Populi usa le firme cieche per farlo. Immagina una busta foderata con carta carbone: viene timbrata senza essere aperta, e il timbro si stampa sulla scheda. Il server convalida la tua scheda allo stesso modo, senza poterla collegare a te. La tecnica segue uno standard pubblico, [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Non registriamo nemmeno gli indirizzi [[IP]], e il sito non usa tracker.

## Codice aperto

Il [codice sorgente](https://gitlab.com/bank_exit/vox-populi) è pubblico, sotto la licenza libera AGPL-3.0. Un'organizzazione che non vuole dipendere da nessuno può [[Self-hosting|installare Vox Populi sul proprio server]].

Il servizio è gratuito e finanziato da donazioni in criptovaluta. Il numero di posti disponibili è tuttavia limitato.

## Cosa sapere prima di usarlo

Vox Populi è ancora una versione di test. In una votação aperta a chiunque abbia il link, nulla garantisce ancora che una persona voti solo una volta. Se questo ti importa, usa i codici di invito. Un registro pubblico delle schede, che permetterebbe a chiunque di ricontare i voti, è previsto ma non ancora disponibile.

> [!WARNING]
> Per una decisione cruciale, raccomandiamo noi stessi un'urna fisica e un conteggio a mano.

## Andare oltre

Il modo migliore per iniziare è con una votação in cui non c'è nulla in gioco, come dove prendere il prossimo pasto. Vedrai soon se lo strumento si adatta al tuo gruppo, e il tuo feedback ci aiuterà mentre il progetto è in fase di test.

## Link utili

- [Vox Populi](https://vote.libre-market.com)
- [I principi del progetto](https://vote.libre-market.com/principes)
- [Per chi è?](https://vote.libre-market.com/pour-qui)
- [Sostieni il progetto](https://vote.libre-market.com/soutenir)
- [Codice sorgente](https://gitlab.com/bank_exit/vox-populi)
