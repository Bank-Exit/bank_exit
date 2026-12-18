Accepting Bitcoin or Monero in your business has become simple; recording these payments in your accounts much less so. At what value should a payment received in [[XMR]] be recorded? What should be declared when the price has changed by the end of the financial year? To answer these questions, the collective provides a free, open source spreadsheet, reviewed by a chartered accountant and a statutory auditor, which calculates the figures to give to your accountant.

> [!NOTE]
> The spreadsheet is designed for French businesses: SAS, SARL, associations, micro-enterprises and sole proprietorships, and is written in French. It makes your accountant's work easier, but does not replace their advice.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## The accounting principles applied

In France, the cryptocurrencies held by a business are recorded in account 522, "digital tokens". Each payment received is entered at its value in euros on the day it is received, and the total of these entries makes up your cryptocurrency revenue.

As long as you keep your cryptocurrencies, no capital gain is realized: a rise in price has no effect on your taxable income. A gain, or a loss, only appears when you sell or spend them. By default, the spreadsheet calculates it with the weighted average cost method (CUMP in French), the simplest and most prudent one; the FIFO method, "first in, first out", is also available.

At the end of the financial year, the cryptocurrency holdings are valued at the lower of their acquisition cost and their market value on December 31, in line with the prudence principle.

## Fill in the settings

The first tab, **01_Parametres**, describes your situation: the type of business, the tax year, the calculation method and the Monero and Bitcoin prices on December 31, which you will find on a website such as CoinGecko. If you already held cryptocurrencies on January 1, also enter these opening holdings.

![Settings and explanations](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_The settings tab and the explanations for the accountant_

## Enter your transactions

If you collect your payments with Bitrequest, simply import the app's CSV export into the **02_Bitrequest_import** tab. For any other wallet, such as Cake Wallet, copy your transactions line by line into the **03_Tout_autre_wallet** tab: the direction of the transaction (received or sent), the amount, the cryptocurrency, its value in euros on the transaction date and, if you wish, the fees, the customer and a description.

Enter the transactions in chronological order, from a wallet dedicated to your business. If this manual entry becomes tedious, that is rather good news: you have enough customers to switch to Bitrequest and its accounting export.

![Manual transaction import](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_Manual entry of the transactions of a Cake Wallet wallet_

## Send the results to your accountant

The last tab, **04_Resultats_Comptables**, fills itself in. It traces the movements of account 522, the gains and losses of the year and your cryptocurrency holdings. It also shows whether your cryptocurrency revenue exceeds the VAT exemption threshold, set at €85,800 in 2025.

Three amounts are all your accountant needs for the tax return: the cryptocurrency revenue, the taxable gains and the value of the closing holdings on the balance sheet.

![Accounting results](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_The results of the year, calculated automatically_

## Limits of the current version

Version 1.2 fully calculates the results for Monero; full Bitcoin support, including opening holdings, is being added. If you come across a case the spreadsheet does not cover, or if you would like to improve it, feel free to contact the collective.

<%= render partial: "tutorials/accounting/accounting_download" %>
