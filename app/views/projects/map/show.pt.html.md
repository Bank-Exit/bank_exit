Ter bitcoins ou moneros no seu telemóvel é uma coisa. Saber onde os gastar é outra. O mapa Bank-Exit lista empresas em todo o mundo que aceitam [[BTC|Bitcoin]], [[XMR|Monero]] ou [[G1|June]]: restaurantes, alojamentos, artesãos, profissionais de saúde e muitos mais. Este artigo explica como encontrar um endereço, de onde vêm as informações e como adicionar uma empresa.

<p class="text-center"><%= link_to t("application.header.access_map"), maps_path, class: "btn btn-primary btn-lg" %></p>

{{toc}}

[![O mapa dos comerciantes](/pwa/screenshot-wide-en.jpg)](<%= maps_path %>)

## Encontrar uma empresa

Se sabe o que procura, escreva um nome, um endereço ou uma palavra-chave na caixa de pesquisa. Caso contrário, comece pelos filtros: escolha um país, um tipo de empresa e a moeda com que quer pagar. O mapa cobre Bitcoin, Monero e June, bem como ouro e prata.

Outras opções restringem a lista. Pode manter apenas as empresas abertas agora, as que fazem entregas, as adicionadas recentemente ou as que não pedem [[KYC|verificação de identidade]]. Outra opção exclui as empresas que só aceitam Bitcoin na rede [[LN|Lightning]].

Clicar numa empresa abre a sua página, com as moedas que aceita e tudo o que se sabe sobre ela, como o seu endereço ou horário de abertura. Se preferir não usar um mapa, os mesmos resultados podem ser mostrados como grelha ou tabela.

> [!TIP]
> Ligue antes de uma longa viagem. Uma mudança de proprietário ou de hábitos nem sempre é comunicada imediatamente.

## Levar o mapa consigo

Quando viaja, a rede tende a falhar no pior momento. Pode exportar as empresas exibidas para um ficheiro [[GPX]], depois abri-lo numa app de mapas que funciona offline. O tutorial <%= article_link_to(Tutorial, "import-merchants-in-comaps") %> cobre cada passo.

O mapa também pode ser exibido noutro site, como o de uma associação local, e limitado a um país ou uma moeda. Veja o tutorial <%= article_link_to(Tutorial, "documentation-embed-map") %>.

## De onde vêm as informações

O mapa é construído sobre [[OSM|OpenStreetMap]], um mapa gratuito do mundo a que qualquer pessoa pode adicionar, um pouco como a Wikipedia. Não mantemos portanto nenhuma lista privada de comerciantes: lemos os dados públicos do OpenStreetMap quatro vezes por dia para atualizar o mapa.

Isto tem um efeito secundário agradable. Uma empresa adicionada para o nosso mapa beneficia todas as apps que usam OpenStreetMap, e uma correção feita noutro lado acaba por chegar até nós.

## Adicionar uma empresa

O seu padeiro acabou de aceitar um primeiro pagamento em Monero? O formulário <%= link_to "Sugerir um comerciante", new_merchant_proposal_path %> permite comunicá-lo, mesmo que não saiba nada sobre OpenStreetMap. Cada sugestão é revista antes de ser adicionada. Uma vez que a empresa esteja no OpenStreetMap, aparece no mapa na próxima atualização.

O OpenStreetMap só aceita lugares reais. Uma empresa que existe puramente online não pode ser listada lá: pertence ao nosso diretório em vez do mapa.

## Se gere uma empresa

Estar no mapa significa ser encontrado por clientes que procurama exatamente esta forma de pagamento. Primeiro precisa de poder aceitar pagamentos: o tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> percorre os passos um a um, da carteira às contas. Depois sugira a sua empresa usando o mesmo formulário que todos os outros.

Lembre-se de o dizer aos clientes que já entram pela sua porta. Com <%= link_to "CryptoBox", project_path("cryptobox") %>, pode imprimir um autocolante para a sua montra ou caixa.

## O que ter em mente

O mapa é tão bom quanto as suas contribuições. Algumas regiões estão bem cobertas, outras quase vazias, e uma entrada pode estar desatualizada. Se detetar um erro, comunique-o a partir da página da empresa: poupará à próxima pessoa uma viagem desperdiçada.

## Links úteis

- [O mapa dos comerciantes](<%= maps_path %>)
- [Sugerir um comerciante](<%= new_merchant_proposal_path %>)
- [OpenStreetMap](https://www.openstreetmap.org)
