As classificações habituais ordenam as criptomoedas pelo seu valor nos mercados. Dizem-lhe quanto dinheiro está investido nelas, mas nada sobre como são usadas: quantas empresas as aceitam realmente? Essa é a pergunta a que responde [CoinAdoptionScore](https://coinadoptionscore.com), o indicador criado pela Bank-Exit. Compara o número de empresas que aceitam uma moeda com o valor que o mercado lhe dá. Este artigo explica como o score é calculado, como o ler e onde estão os seus limites.

<p class="text-center"><%= link_to "Ver a classificação", "https://coinadoptionscore.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## O preço não conta toda a história

A capitalização de mercado de uma criptomoeda é o seu preço multiplicado pelo número de unidades em circulação. Mostra o que os compradores estão dispostos a pagar, não o que fazem com as suas moedas. Uma moeda pode valer milhares de milhões e não ser aceite em lado nenhum.

As empresas dizem-nos outra coisa. Um dono de restaurante que põe Monero na montra configurou uma carteira e aceita ser pago dessa forma. Isso pode ser contado, e é isso que o CoinAdoptionScore faz.

## Como o score é calculado

A fórmula cabe numa linha: o número de empresas, dividido pela capitalização de mercado em milhares de milhões de dólares. Pegue numa moeda aceite por 500 empresas e valutada em 10 mil milhões de dólares. O seu score é 50, ou seja, 50 empresas por cada mil milhões.

Quanto mais alto o score, mais a moeda é usada em relação ao seu preço. Uma moeda pequena popular entre os comerciantes pode portanto classificar-se à frente de um gigante.

As empresas são contadas usando [[OSM|OpenStreetMap]], o mapa livre sobre o qual também é construído [o nosso mapa](<%= maps_path %>). As [[ATM|máquinas multibanco]] são deixadas de fora, porque são usadas para comprar ou vender criptomoedas, não para pagar uma compra. As capitalizações de mercado vêm da CoinMarketCap.

<%= image_tag @record.figure, alt: "Exemplo de cálculo: 500 empresas dividido por 10 mil milhões de dólares dão um score de 50" %>

## O que a tabela mostra

Seguimos cerca de quinze criptomoedas. Ao lado do score, a tabela dá o número de empresas, como mudou em três meses e a capitalização de mercado. Um gráfico traça o seu progresso ao longo do tempo.

Outras colunas classificam a privacidade e a soberania de cada moeda. Aquelas que protegem a privacidade por defeito distinguem-se daquelas em que se tem de ativar uma opção.

Todos os dados podem ser descarregados em formatos [[CSV]] e [[JSON]], para que possa refazer os cálculos você mesmo ou desenhar os seus próprios gráficos.

## Porque só estas moedas

Existem milhares de criptomoedas, e fizemos uma seleção. Mantemos projetos com código de código aberto e um lançamento justo, cuja rede assenta pelo menos em parte em [[PoW|prova de trabalho]]. Esta é uma escolha deliberada, e explica porque faltam alguns nomes familiares.

## Ler o score com cautela

O resultado depende de dois números que se movem ambos. Se o preço de uma moeda diminuir para metade, o seu score duplica sem que uma única empresa adicional a aceite. Olhe portanto sempre para o número de empresas e como está a mudar, não só para a classificação.

Os dados também podem faltar. Em dezembro de 2026, por exemplo, a capitalização de mercado de várias moedas, incluindo Bitcoin, não estava disponível, e o seu score era mostrado como zero, mesmo que o Bitcoin tivesse mais de 30.000 empresas. Um zero nem sempre significa que ninguém use a moeda.

Finalmente, o score depende das empresas listadas no OpenStreetMap. Aquelas que ninguém reportou não contam, e o score não diz nada sobre quantos pagamentos são realmente efetuados.

> [!WARNING]
> Um bom score não significa que uma moeda vá ganhar valor. Mede o uso, e não é conselho de compra.

## Melhorar a medição

Se uma empresa perto de si aceita Bitcoin ou Monero e não está no mapa, pode reportá-la com o formulário <%= link_to "Sugerir um comerciante", new_merchant_proposal_path %>. Uma vez adicionada ao OpenStreetMap, também pode ser contada.

A nossa app <%= article_link_to(Project, "open-crypto-portfolio") %> também acompanha esta adoção: o seu separador "Notícias" mostra como o número de empresas está a crescer, baseado em dados do OpenStreetMap.

## Links úteis

- [CoinAdoptionScore](https://coinadoptionscore.com)
- [OpenStreetMap](https://www.openstreetmap.org)
