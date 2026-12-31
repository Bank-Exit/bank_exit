Receber um pagamento em Monero é simples. Saber qual dos vinte clientes de hoje acabou de pagar é muito menos, porque o Monero não mostra quem envia o dinheiro. [LibreMonero](https://libremonero.com), o serviço de deteção de pagamentos da Bank-Exit, trata disso para as lojas online: deteta cada pagamento, associa-o à encomenda certa e diz ao seu site, sem nunca tocar nos fundos. Este artigo explica como funciona, o que nos confia e quanto custa.

<p class="text-center"><%= link_to "Descobrir o LibreMonero", "https://libremonero.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Um endereço por encomenda

Uma carteira Monero pode criar quantos endereços de receção quiser. Chamam-se subendereços: são todos diferentes, mas o dinheiro acaba no mesmo lugar.

O LibreMonero atribui um a cada encomenda. Se a Alice e o Bruno comprarem o mesmo artigo ao mesmo tempo, cada um vê um endereço diferente no checkout. Quando um pagamento chega ao endereço da Alice, não há dúvida: a sua encomenda é aquela que foi paga.

<%= image_tag @record.figure, alt: "Um tablet lista três encomendas, cada uma com o seu próprio endereço e estado de pagamento" %>

## Vê os pagamentos, mas não os pode gastar

Uma [[Wallet|carteira]] Monero tem duas chaves. A chave de visualização mostra os montantes que entram. A chave de gasto envia-os. O LibreMonero só pede a primeira, e armazena-a encriptada.

Os seus clientes portanto pagam diretamente na sua carteira. O LibreMonero nunca detém o dinheiro e não o pode nem bloquear nem mover.

> [!WARNING]
> O LibreMonero não precisa da sua chave de gasto nem da sua [[Seed|frase de recuperação]]. Não as dê a ninguém, nem mesmo a alguém que afirme ser o nosso suporte técnico.

## O percurso de um pagamento

O seu cliente confirma o seu carrinho e recebe o endereço e o montante a enviar. Tem uma hora para pagar. Assim que a transação é detetada, em segundos, a encomenda é marcada como "detetada".

A rede confirma depois o pagamento. O LibreMonero trata-o como final após dez confirmações, ou cerca de vinte minutos. Para um café, a deteção pode bastar. Para um computador, espere pela confirmação antes de enviar.

Se o cliente não tiver enviado o suficiente, a encomenda é marcada como mal paga e é vigiada durante vinte e quatro horas, dando-lhe tempo para enviar a diferença.

## Instalá-lo no seu site

Preveja cerca de dez minutos para a configuração, sem servidor a gerir. Cria uma conta, para a qual basta uma alcunha, depois introduz o endereço e a chave de visualização da sua carteira. Um dashboard mostra depois os pagamentos recebidos.

A opção mais simples é adicionar um botão de pagamento à sua página. Os desenvolvedores também têm uma [[API]] e webhooks, que são mensagens enviadas automaticamente para o seu site quando um pagamento muda de estado. Tudo está descrito na [documentação](https://libremonero.com/docs), e uma [demo](https://libremonero.com/demo) permite ver o resultado antes de se registar.

O BTCPay Server, a outra solução livre bem conhecida, requer que instale e mantenha o seu próprio servidor. Torna-o mais independente, mas requer mais trabalho.

## Preços

O LibreMonero não toma comissão sobre as suas vendas. Paga segundo o número de pagamentos a detetar. Estes são os nossos planos em dezembro de 2026:

|                   | Gratuito            | Pro                         |
| ----------------- | --------------- | --------------------------- |
| Preço             | $0              | $10 por mês ou $80 por ano |
| Pagamentos detetados | 100 por mês   | 100.000 por mês           |
| Tempo de deteção    | 5 a 10 segundos | 3 segundos                   |

O plano gratuito permite um extra de 50% se ultrapassar. Para além disso, os seus clientes ainda podem pagar e o dinheiro chega à sua carteira, mas a deteção automática para até ao primeiro do mês seguinte. Um plano personalizado está disponível para volumes maiores.

## O que sabemos sobre si

Não pedimos [[KYC|verificação de identidade]] e não guardamos endereços [[IP]]. O serviço também pode ser acedido através de [[Tor]].

Deve no entanto estar ciente do que a chave de visualização permite. Quem a detiver sabe os montantes que recebe e quando. Para limitar o que nos confia, crie uma carteira reservada para a sua loja, separada das suas poupanças.

## Quem o usa

O nosso marketplace, <%= link_to "Mercearia da Liberdade", project_path("grocery") %>, aceita os seus pagamentos com o LibreMonero. O Monero Feeder também o usa. A nossa app <%= article_link_to(Project, "open-crypto-portfolio") %> conta com o seu serviço de preços gratuito para mostrar quanto valem as suas poupanças.

## O que ainda não está pronto

Estamos a trabalhar num terminal para lojas físicas e em extensões para construtores de sites. Também publicaremos uma edição comunitária de código aberto. Até lá, tem de confiar em nós sobre como as chaves de visualización são armazenadas.

Se aceita pagamentos ao balcão, o tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> apresenta soluções que pode usar hoje.

## Links úteis

- [LibreMonero](https://libremonero.com)
- [Demo](https://libremonero.com/demo)
- [Documentação](https://libremonero.com/docs)
- [Preços](https://libremonero.com/pricing)
- [Ajuda](https://libremonero.com/help)
