Uma associação tem de escolher o seu próximo projeto, os proprietários de um edifício estão divididos entre dois orçamentos, uma equipa quer fixar a data da sua próxima reunião. As pessoas muitas vezes acabam por votar à mostra de mãos, diante de todos, ou com uma sondagem online sem saber o que regista. Com [Vox Populi](https://vote.libre-market.com), a ferramenta de votação da Bank-Exit, pode organizar uma votação anónima em que todos participem a partir do seu telemóvel, sem criar uma conta. Este artigo cobre como funciona, o que garante e quando uma urna de cartão continua a ser a melhor escolha.

<p class="text-center"><%= link_to "Abrir Vox Populi", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Na sala ou à distância

Numa reunião, o organizador projeta a pergunta num ecrã. Os participantes scanneiam um código QR, votam no seu telemóvel, e os resultados aparecem em direto. Não há app a instalar.

À distância, basta um link. Todos votam quando podem, até a votação fechar. Isto funciona bem para assuntos quotidianos, quando reunir todos seria demasiado.

Concebemo-lo para associações, condomínios, conselhos locais, cooperativas, sindicatos e escolas, mas nada o impede de o usar para escolher um restaurante.

<%= image_tag @record.figure, alt: "Um tablet mostra os resultados em direto de uma votação, ao lado dos telemóveis de dois participantes" %>

## Organizar uma votação

Só o organizador precisa de uma conta. Uma alcunha, um endereço de email e uma palavra-passe bastam. Escreve a pergunta, escolhe o método de votação, depois partilha o link ou o código QR. Para controlar quem participa, pode distribuir códigos de convite que só funcionam uma vez.

Quando a votação fecha, o Vox Populi produz um relatório juntamente com a sua [[Hash|impressão digital]]. Se alguém mudar o documento mais tarde, a impressão digital já não corresponde.

## Escolher a forma certa de votar

Como os votos são contados muitas vezes muda o resultado. O Vox Populi oferece portanto quatro métodos:

- A **votação por maioria** é a mais conhecida: uma pessoa, uma escolha.
- A **votação por aprovação** permite assinalar cada opção que lhe convier. É prática para acordar uma data.
- O **julgamento por maioria** significa dar uma nota a cada proposta.
- A **votação por score** significa dar pontos a cada proposta.

Os dois últimos ajudam a encontrar a proposta que satisfaz mais pessoas quando as opiniões estão divididas.

Em todos os casos, os votos em branco são contados separadamente.

## Como o anonimato é protegido

Uma votação online tem de resolver uma contradição: verificar que tem direito a votar, sem saber como votou. O Vox Populi usa assinaturas cegas para o fazer. Imagine um envelope forrado com papel carbono: é carimbado sem ser aberto, e o carimbo imprime-se através do papel na cédula. O servidor valida a sua cédula da mesma forma, sem a poder ligar a si. A técnica segue um padrão público, [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Também não registamos endereços [[IP]], e o site não usa rastreadores.

## Código aberto

O [código fonte](https://gitlab.com/bank_exit/vox-populi) é público, sob a licença livre AGPL-3.0. Uma organização que não quer depender de ninguém pode [[Self-hosting|instalar o Vox Populi no seu próprio servidor]].

O serviço é gratuito e financiado por doações em criptomoeda. O número de lugares disponíveis é no entanto limitado.

## O que saber antes de o usar

O Vox Populi ainda é uma versão de teste. Numa votação aberta a qualquer pessoa com o link, nada garante ainda que uma pessoa vote apenas uma vez. Se isto lhe importa, use os códigos de convite. Um registo público de cédulas, que permitiria a qualquer pessoa recontar os votos, está previsto mas ainda não disponível.

> [!WARNING]
> Para uma decisão crucial, recomendamos nós próprios uma urna física e uma contagem à mão.

## Ir mais longe

A melhor forma de começar é com uma votação em que nada está em jogo, como onde tomar a próxima refeição. Verá em breve se a ferramenta se adequa ao seu grupo, e o seu feedback ajudar-nos-á enquanto o projeto está a ser testado.

## Links úteis

- [Vox Populi](https://vote.libre-market.com)
- [Os princípios do projeto](https://vote.libre-market.com/principes)
- [Para quem é?](https://vote.libre-market.com/pour-qui)
- [Apoie o projeto](https://vote.libre-market.com/soutenir)
- [Código fonte](https://gitlab.com/bank_exit/vox-populi)
