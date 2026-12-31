Esta formação de hora e meia, gravada pelo coletivo em janeiro de 2024, começa com uma avaliação económica e termina com ações concretas. Explica porque preparar soluções de recurso ao sistema bancário, compara os meios de troca disponíveis, depois mostra passo a passo como criar uma carteira Bitcoin e uma carteira Monero, financiá-las, pagar com elas e protegê-las. Este resumo segue os seus passos principais, na ordem do vídeo.

> [!CAUTION]
> Esta formação apresenta a análise e as escolhas do coletivo. Não constitui conselho financeiro ou de investimento.

<%= video_embed(
url: "https://www.youtube.com/embed/hESmJ9Amq7w",
title: "Workshop de formação Bitcoin Monero - Coletivo Bank-Exit",
created_at: "2024-01-30"
) %>

{{toc}}

## O contexto económico

Os oradores começam com uma avaliação que consideram preocupante: alta dívida pública, uma indústria enfraquecida que torna o país dependente dos outros, e um risco de inflação que erodiria o poder de compra. Acrescentam a possível fragilidade do sistema bancário.

O desenvolvimento das [[CBDC|moedas digitais de banco central]], como o projeto de euro digital, atrai grande parte das suas críticas. Uma moeda completamente digital emitida por uma instituição central tornaria cada pagamento rastreável, eliminaria o anonimato que o dinheiro ainda permite e aumentaria a dependência dos cidadãos das instituições que a controlam.

## O que faz um bom meio de troca

Para comparar as alternativas, o coletivo estabelece seis critérios. Um bom meio de troca não deveria ser uma nova moeda oficial, mas permanecer descentralizado e controlado pelos seus utilizadores, sem que ninguém o possa censurar. Deveria também ser simples e rápido de usar todos os dias, e capaz de funcionar em larga escala.

## Dinheiro, metais preciosos e moedas locais

O dinheiro continua a ser a solução mais simples: é anónimo e utilizável imediatamente. Mas o seu uso diminue ano após ano, e não pode ser usado para pagar à distância.

O ouro e a prata provaram ser reservas de valor ao longo dos séculos. São no entanto impráticos para as compras diárias, e tanto transportá-los como armazená-los é um problema.

O troco e as moedas locais criam laços entre as pessoas de uma zona. São no entanto muitas vezes geridos centralmente e têm dificuldade em crescer além da escala local.

## Bitcoin, uma reserva de valor digital

O Bitcoin satisfaz muitos dos critérios. Baseia-se numa [[Blockchain|blockchain]] pública, que se pode imaginar como um grande livro de contas partilhado entre milhares de computadores: cada transação adiciona uma linha, copiada em todo o lado. Nenhuma autoridade central o controla, funciona dia e noite, resiste à censura, e o seu código limita o número de bitcoins que existirão.

O seu limite principal é a sua transparência: todas as transações são publicamente visíveis. O coletivo vê-o portanto principalmente como uma reserva de valor, menos adequado para pagamentos privados quotidianos.

## Monero, a moeda dos pagamentos privados

O Monero foi concebido para a privacidade: o remetente, o destinatário e o montante de cada transação estão ocultos. Na visão do coletivo, isto faz dele o meio de troca mais adequado para pagamentos quotidianos.

| Bitcoin                  | Monero                  |
| ------------------------ | ----------------------- |
| Antes uma reserva de valor  | Antes um meio de comércio |
| Transações visíveis     | Transações privadas    |
| Mais conhecido             | Mais orientado para a privacidade   |

## Crie as suas carteiras

A formação usa duas apps. Para Bitcoin, [Relai](https://relai.app): instala-a, cria uma carteira, escolhe um código PIN diferente do do seu telemóvel, depois faz backup das palavras de recuperação. Para Monero, [Cake Wallet](https://cakewallet.com) segue os mesmos passos, com uma [[Seed|frase de recuperação]] de 25 palavras; o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> detalha-as.

Estas palavras de recuperação dão acesso aos fundos: nunca devem ser partilhadas ou enviadas por email, e conservam-se offline, em papel ou numa placa de metal gravada.

## Comprar, receber e enviar

O Bitcoin pode ser comprado com cartão ou transferência bancária. O conselho dado é começar com montantes pequenos e fazer alguns testes antes de os aumentar. Para Monero, a formação apresenta um serviço intermediário como [DFX](https://dfx.swiss), que envia os fundos diretamente para a sua carteira: uma vez lá, só o detentor das palavras de recuperação os controla.

Receber um pagamento funciona da mesma forma nas duas apps: toque em **Receber**, depois copie o endereço ou mostre o código QR à pessoa que paga. Para enviar, toque em **Enviar**, scanneie o código QR do destinatário ou cole o seu endereço, escolha o montante e confirme. Com Monero, o pagamento é rápido, barato e privado.

## Faça crescer uma rede de comerciantes

Ter criptomoedas só faz sentido se as puder usar. A formação convida portanto todos a desenvolver, à sua volta, empresas que as aceitem. A abordagem é simples: pergunte "Aceitam Bitcoin?". Diante de uma recusa categorica, não vale a pena insistir; diante da curiosidade, explique simplesmente; e se o interesse for real, mostre uma app.

Até esta rede crescer, serviços como [Bitrefill](https://www.bitrefill.com) permitem comprar cartões-presente de lojas convencionais com as suas criptomoedas, utilizáveis online.

## Boas práticas de segurança

Assim que os montantes se tornarem significativos, é melhor separar os usos: guarde uma pequena quantia no seu telemóvel quotidiano, como numa carteira, e o resto num dispositivo separado. As palavras de recuperação conservam-se em papel ou metal, em várias cópias guardadas em lugares seguros, e evita levar todas as suas poupanças consigo.

## Em resumo

A estratégia apresentada assenta em cinco pilares: manter uma reserva de dinheiro, usar Bitcoin como reserva de valor digital, pagar em Monero para proteger a sua privacidade, desenvolver o comércio local e deter as suas próprias chaves. O objetivo não é apenas possuir criptomoedas, mas aprender a viver com ferramentas financeiras mais autónomas.
