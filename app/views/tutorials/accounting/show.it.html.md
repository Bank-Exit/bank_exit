Accettare Bitcoin o Monero nella tua attività è diventato semplice; registrare questi pagos nei tuoi conti molto meno. A quale valore dovrebbe essere registrata una pagamento ricevuto in [[XMR]]? Cosa dovrebbe essere dichiarato quando il prezzo è cambiato alla fine dell'esercizio fiscale? Per rispondere a queste domande, il collettivo fornisce un foglio di calcolo gratuito e open source, revisionato da un commercialista e un revisore legale, che calcola le cifre da dare al tuo commercialista.

> [!NOTE]
> Il foglio di calcolo è progettato per le imprese francesi: SAS, SARL, associazioni, micro-imprese e ditte individuali, ed è scritto in francese. Facilita il lavoro del tuo commercialista, ma non sostituisce il suo consiglio.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## I principi contabilistici applicati

In Francia, le criptovalute detenute da un'impresa sono registrate nel conto 522, "token digitali". Ogni pagamento ricevuto viene inserito al suo valore in euro il giorno in cui è ricevuto, e il totale di queste voci costituisce il tuo ricavo in criptovalute.

Finché conservi le tue criptovalute, non si realizza alcuna plusvalenza: un aumento di prezzo non ha effetto sul tuo reddito imponibile. Una plusvalenza, o una minusvalenza, appare solo quando le vendi o le spendi. Di default, il foglio di calcolo la calcola con il metodo del costo medio ponderato (CUMP in francese), il più semplice e prudente; il metodo FIFO, "first in, first out", è anche disponibile.

Alla fine dell'esercizio fiscale, le disponibilità in criptovalute sono valutate al minore tra il loro costo di acquisizione e il loro valore di mercato al 31 dicembre, in linea con il principio di prudenza.

## Compila le impostazioni

La prima scheda, **01_Parametres**, descrive la tua situazione: il tipo di impresa, l'esercizio fiscale, il metodo di calcolo e i prezzi di Monero e Bitcoin al 31 dicembre, che troverai su un sito web come CoinGecko. Se detenevi già criptovalute al 1° gennaio, inserisci anche queste disponibilità iniziali.

![Impostazioni e spiegazioni](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_La scheda delle impostazioni e le spiegazioni per il commercialista_

## Inserisci le tue transazioni

Se riscuoti i tuoi pagos con Bitrequest, importa semplicemente l'esportazione CSV dell'app nella scheda **02_Bitrequest_import**. Per qualsiasi altro wallet, come Cake Wallet, copia le tue transazioni riga per riga nella scheda **03_Tout_autre_wallet**: la direzione della transazione (ricevuta o inviata), l'importo, la criptovaluta, il suo valore in euro alla data della transazione e, se vuoi, le commissioni, il cliente e una descrizione.

Inserisci le transazioni in ordine cronologico, da un wallet dedicato alla tua attività. Se questa inserimento manuale diventa tedioso, è piuttosto una buona notizia: hai abbastanza clienti per passare a Bitrequest e alla sua esportazione contabilistica.

![Importazione manuale delle transazioni](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_Inserimento manuale delle transazioni di un wallet Cake Wallet_

## Invia i risultati al tuo commercialista

L'ultima scheda, **04_Resultats_Comptables**, si compila da sola. Traccia i movimenti del conto 522, le plusvalenze e minusvalenze dell'anno e le tue disponibilità in criptovalute. Mostra anche se il tuo ricavo in criptovalute supera la soglia di esenzione IVA, fissata a €85.800 nel 2025.

Tre importi sono tutto ciò di cui il tuo commercialista ha bisogno per la dichiarazione dei redditi: il ricavo in criptovalute, le plusvalenze imponibili e il valore delle disponibilità di chiusura nel bilancio.

![Risultati contabilistici](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_I risultati dell'anno, calcolati automaticamente_

## Limiti della versione attuale

La versione 1.2 calcola completamente i risultati per Monero; il supporto completo per Bitcoin, incluse le disponibilità iniziali, è in fase di aggiunta. Se ti imbatti in un caso che il foglio di calcolo non copre, o se vuoi migliorarlo, non esitare a contattare il collettivo.

<%= render partial: "tutorials/accounting/accounting_download" %>
