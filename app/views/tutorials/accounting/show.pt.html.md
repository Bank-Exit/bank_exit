Aceitar Bitcoin ou Monero no seu negócio tornou-se simples; registar estes pagamentos nas suas contas muito menos. A que valor deve ser registado um pagamento recebido em [[XMR]]? O que deve ser declarado quando o preço mudou no final do exercício fiscal? Para responder a estas questões, o coletivo fornisce uma folha de cálculo gratuita e de código aberto, revista por um contabilista certificado e um revisor legal, que calcula os valores a dar ao seu contabilista.

> [!NOTE]
> A folha de cálculo é concebida para empresas francesas: SAS, SARL, associações, microempresas e empresas em nome individual, e está escrita em francês. Facilita o trabalho do seu contabilista, mas não substitui o seu conselho.

<%= render partial: "tutorials/accounting/accounting_download" %>

{{toc}}

## Os princípios contabilísticos aplicados

Em França, as criptomoedas detidas por uma empresa são registadas na conta 522, "tokens digitais". Cada pagamento recebido é inscrito pelo seu valor em euros no dia em que é recebido, e o total destes registos constitui a sua receita em criptomoedas.

Enquanto guardar as suas criptomoedas, não se realiza qualquer mais-valia: uma subida de preço não tem efeito no seu rendimento tributável. Uma mais-valia, ou uma menos-valia, só aparece quando as vende ou gasta. Por defeito, a folha de cálculo calcula-a pelo método do custo médio ponderado (CUMP em francês), o mais simples e prudente; o método FIFO, "first in, first out", também está disponível.

No final do exercício fiscal, as participações em criptomoedas são avaliadas pelo menor entre o seu custo de aquisição e o seu valor de mercado em 31 de dezembro, em conformidade com o princípio da prudência.

## Preencha as definições

O primeiro separador, **01_Parametres**, descreve a sua situação: o tipo de empresa, o exercício fiscal, o método de cálculo e os preços do Monero e Bitcoin em 31 de dezembro, que encontrará num site como o CoinGecko. Se já detinha criptomoedas em 1 de janeiro, introduza também estas participações iniciais.

![Definições e explicações](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025.jpg") %>)
_O separador de definições e as explicações para o contabilista_

## Introduza as suas transações

Se cobra os seus pagamentos com Bitrequest, importe simplesmente a exportação CSV da app no separador **02_Bitrequest_import**. Para qualquer outra carteira, como a Cake Wallet, copie as suas transações linha a linha no separador **03_Tout_autre_wallet**: a direção da transação (recebida ou enviada), o montante, a criptomoeda, o seu valor em euros na data da transação e, se quiser, as taxas, o cliente e uma descrição.

Introduza as transações por ordem cronológica, a partir de uma carteira dedicada ao seu negócio. Se esta introdução manual se tornar tediosa, é antes uma boa notícia: tem clientes suficientes para mudar para Bitrequest e a sua exportação contabilística.

![Importação manual de transações](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_03.jpg") %>)
_Introdução manual das transações de uma carteira Cake Wallet_

## Envie os resultados ao seu contabilista

O último separador, **04_Resultats_Comptables**, preenche-se sozinho. Traça os movimentos da conta 522, as mais-valias e menos-valias do ano e as suas participações em criptomoedas. Mostra também se a sua receita em criptomoedas supera o limiar de isenção de IVA, fixado em 85.800€ em 2025.

Três montantes são tudo o que o seu contabilista precisa para a declaração de impostos: a receita em criptomoedas, as mais-valias tributáveis e o valor das participações de fecho no balanço.

![Resultados contabilísticos](<%= image_path("tutorials/accountings/Compta_fisca_crypto_libre_V1.2_2025_04.jpg") %>)
_Os resultados do ano, calculados automaticamente_

## Limites da versão atual

A versão 1.2 calcula completamente os resultados para Monero; o suporte completo para Bitcoin, incluindo participações iniciais, está a ser adicionado. Se se deparar com um caso que a folha de cálculo não cobre, ou se quiser melhorá-la, não hesite em contactar o coletivo.

<%= render partial: "tutorials/accounting/accounting_download" %>
