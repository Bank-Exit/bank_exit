Quando começa a poupar em Monero ou Bitcoin, acaba por abrir uma folha de cálculo ou uma app para saber quanto possui, quanto pagou por isso e quanto vale hoje. CoinGecko e CoinMarketCap, por exemplo, ligam a lista das suas participações a uma conta, ligada ao seu endereço de email. [Open Crypto Portfolio](https://libremonero.com/portfolio), a app de rastreamento da Bank-Exit, faz o mesmo trabalho sem uma conta, e sem que os seus dados saiam do seu dispositivo. Este artigo explica o que pode fazer, como protege a sua privacidade e como a usar bem.

<p class="text-center"><%= link_to "Lançar Open Crypto Portfolio", "https://libremonero.com/portfolio/web/", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Uma lista só para os seus olhos

Acompanhar as suas poupanças parece inofensivo. No entanto, é um dos documentos mais sensíveis que pode guardar: diz exatamente o que possui. Ligada a um nome, um endereço de email ou um número de telemóvel, esta lista torna-se valiosa para um burlão, e uma fuga de dados não pode ser desfeita.

O Open Crypto Portfolio resolve o problema na fonte: a lista nunca é enviada. As suas transações, montantes e notas são armazenados no seu browser ou no seu telemóvel, e todos os cálculos ocorrem lá. A app só usa a internet para solicitar informação pública, como preços de mercado ou notícias, sem revelar nada sobre o que possui.

<%= image_tag @record.figure, alt: "Um tablet mostra o valor das poupanças em Monero, Bitcoin, ouro e prata, ao lado de um telemóvel bloqueado com um código" %>

## Como difere do CoinGecko ou CoinMarketCap

CoinGecko e CoinMarketCap também oferecem rastreamento gratuito. A diferença está no que aprendem sobre si. Aqui está o que dizem as suas páginas oficiais e políticas de privacidade, a dezembro de 2026:

<div class="comparison-table">

|                    | Open Crypto Portfolio  | CoinGecko                | CoinMarketCap          |
| ------------------ | ---------------------- | ------------------------ | ---------------------- |
| Conta            | ✅ Nenhuma                | ❌ Solicitada             | ❌ Obrigatória            |
| As suas participações      | ✅ No seu dispositivo      | ❌ Ligadas à sua conta  | ❌ Ligadas à sua conta |
| Endereço IP         | ✅ Não guardado            | ❌ Recolhido             | ❌ Recolhido           |
| Rastreamento           | ✅ Nenhum                | ❌ Medição de audiência  | ❌ Cookies publicitários |
| Vários dispositivos    | ⚠️ Backup a importar    | ✅ Automático             | ✅ Automático           |
| Seguir uma carteira | ⚠️ Manual ou ficheiro CSV  | ✅ Disponível             | ✅ Por endereço público   |

</div>

As últimas duas linhas mostram o outro lado da balança: estes serviços encontram o seu rastreamento em todos os seus dispositivos, e podem seguir uma carteira sem que tenha de introduzir tudo. Em troca, a sua lista está ligada a uma conta, e o CoinMarketCap afirma que processa o endereço público e as transações da carteira que lhe confia.

Fizemos a escolha oposta. O Open Crypto Portfolio pede um pouco mais de esforço, mas não há conta a hackear, e nenhum ficheiro de clientes que possa vazar.

## Um caderno, não uma carteira

A palavra "[[Portfolio|portefólio]]" pode ser enganadora. O Open Crypto Portfolio não é uma [[Wallet|carteira]]: não detém nenhuma criptomoeda, e não pode nem receber nem enviar nenhuma. É um caderno onde escreve as suas compras, vendas e swaps, enquanto os seus fundos ficam onde estão. Se ainda não tem uma carteira, comece com o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

> [!WARNING]
> A app nunca precisa da sua [[Seed|frase seed]] nem das suas chaves privadas. Se alguém lhe as pedir em seu nome, é uma burla.

## Acompanhar as suas poupanças dia a dia

O ecrã de preços mostra Monero, Bitcoin, ouro e prata, com gráficos que vão de uma semana ao histórico completo. Pode adicionar outras criptomoedas. A partir da primeira transação que regista, a app calcula o seu preço de compra médio e o seu ganho ou perda, e traça como evoluem as suas poupanças.

Nada o obriga a misturar tudo. Pode manter vários portefólios, por exemplo um para poupanças a longo prazo e outro para despesas quotidianas, e mover participações de um para outro. Cada um tem um espaço para notas, útil para se lembrar, dois anos depois, porque fez uma dada escolha. E se já usou o CoinMarketCap, pode importar o seu histórico em formato [[CSV]].

Os alertas podem informá-lo sobre um grande movimento de preço. O seu número é deliberadamente limitado cada semana: a app favorece o longo prazo em relação aos movimentos do dia.

A app também olha para como as criptomoedas são usadas na vida real. O seu separador "Notícias" acompanha o crescimento da sua adoção pelos comércios, baseado em dados do [[OSM|OpenStreetMap]], que também alimenta [o nosso mapa](<%= maps_path %>). Outro separador compara as formas de armazenar uma frase seed, do papel às placas de metal.

## De onde vêm os preços

Por defeito, a app contacta um único serviço: a [[API]] do nosso serviço <%= article_link_to(Project, "libremonero") %>, que não requer nem conta nem chave e não guarda registos de endereços [[IP]].

Existem outras fontes, como o CoinGecko, para as moedas que o LibreMonero não oferece ou quando deixa de responder. Nunca são usadas sem o seu consentimento, porque estes serviços vêem o seu endereço IP e as moedas que pede.

No primeiro arranque, a app pergunta como quer ligar-se, e não envia nada antes de responder. O modo automático, aquele que recomendamos, passa por [[Tor]] quando possível, e liga-se normalmente caso contrário. O modo direto não tenta Tor. O modo "Só Tor" é o mais rigoroso: se Tor não estiver disponível, nenhum preço é exibido, em vez de revelar o seu endereço.

## Instalar a app

Num computador, não há nada a instalar: abra a [web app](https://libremonero.com/portfolio/web/) no seu browser habitual ou no Tor Browser. Alguns browsers também oferecem instalá-la ou adicioná-la ao ecrã inicial. Inicia-se então como software ordinário, e abre mesmo sem ligação.

No Android, uma app dedicada adiciona notificações em segundo plano. Recomendamos instalá-la a partir da [página oficial](https://libremonero.com/portfolio) com Obtainium, que trata das atualizações, mas também pode descarregar o ficheiro [[APK]] diretamente. A app dispensa os serviços Google, portanto funciona nos telemóveis descritos no artigo <%= article_link_to(Blog, "grapheneos-private-phone") %>.

Finalmente, os mais auto-suficientes podem [[Self-hosting|alojar eles próprios a versão web]]: cabe numa simples pasta de ficheiros, sem base de dados.

## Começar com o pé direito

Antes de introduzir a sua primeira transação, defina um código de bloqueio e ative a encriptação nas definições. Ambos são opcionais, mas sem eles, qualquer pessoa que use o seu dispositivo pode abrir a app e ler os seus montantes. Lembre-se bem deste código: ninguém o pode repor por si, e sem ele, os seus dados encriptados perdem-se.

Depois introduza as suas compras, com a data, a quantidade e o preço pago por cada uma. Se tiver muitas, comece pelas maiores, e preencha o resto ao longo do tempo.

Termine com um backup encriptado, exportado a partir das definições e armazenado noutro lugar que não o mesmo dispositivo.

> [!TIP]
> Faça um novo backup após cada lote de transações. Como nada é armazenado online, um telemóvel perdido ou um browser cujos dados são apagados leva todo o seu histórico consigo.

## Software que pode verificar

Prometer respeitar a privacidade não custa nada; tem ainda de ser verificável. O [código fonte](https://gitlab.com/bank_exit/open_crypto_portfolio) do Open Crypto Portfolio é público, sob a licença de código aberto AGPL-3.0, e cada versão é publicada com o seu [[Hash|hash]]. Basta compará-lo com o hash do ficheiro que descarregou para saber se foi modificado. A secção de ajuda da app também mostra este hash, mas é melhor calculá-lo você mesmo: uma cópia modificada poderia mostrar qualquer coisa.

A app é gratuita, sem anúncios nem compras in-app, e vive de doações em Monero. O serviço de preços é financiado pelos comerciantes que usam o LibreMonero para aceitar pagamentos.

## O que tem de aceitar em troca

Esta discrição leva um pouco mais de trabalho. A app não se liga nem às suas carteiras nem às exchanges: à parte a importação CSV, é você quem tem de registar cada operação. Também não sincroniza os seus dispositivos entre si. Para encontrar o seu rastreamento no seu telemóvel, tem de exportar um backup do computador, depois importá-lo.

Este é o preço de uma ferramenta que não sabe nada sobre si.

## Ir mais longe

A forma mais fácil é experimentá-la: [abra a app](https://libremonero.com/portfolio/web/), adicione uma transação e veja se a ferramenta lhe serve. Ideias, reportes de bugs e contribuições são bem-vindos no GitLab.

E se quiser aplicar a mesma lógica ao resto da sua vida digital, o artigo <%= article_link_to(Blog, "degafamisation") %> revê as alternativas aos serviços dos gigantes da web.

## Links úteis

- [Página oficial do Open Crypto Portfolio](https://libremonero.com/portfolio)
- [Web app](https://libremonero.com/portfolio/web/)
- [Código fonte](https://gitlab.com/bank_exit/open_crypto_portfolio)
- [Lista dos servidores contactados pela app](https://gitlab.com/bank_exit/open_crypto_portfolio/-/blob/master/docs/ANONYMAT.md) (em francês)
- Rastreamento e contas: [Ajuda CoinGecko](https://support.coingecko.com/articles/7918400362-why-is-my-portfolio-watchlist-or-candies-missing), [Guia CoinMarketCap](https://coinmarketcap.com/academy/article/how-to-use-the-coinmarketcap-portfolio)
- Políticas de privacidade comparadas: [CoinGecko](https://www.coingecko.com/en/privacy), [CoinMarketCap](https://coinmarketcap.com/legal/privacy/)
