Dar um pouco de Monero, Bitcoin ou June a alguém que não tem carteira torna-se rapidamente uma lição de informática. O nosso [gerador de cheques](https://monero-map.org/cheque) contorna o problema: imprime um cheque de papel, enfia-o num envelope, e a pessoa levantá-lo quando estiver pronta, scanneando um código QR. Este artigo explica como preparar um, como levantá-lo e que precauções tomar.

<p class="text-center"><%= link_to "Criar um cheque", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Uma carteira impressa em papel

A palavra "cheque" descreve bem o objeto, mas não como funciona. Um cheque bancário é uma promessa: o banco levantará o dinheiro da sua conta mais tarde. Aqui, o dinheiro já lá está. Cada cheque é uma [[Wallet|carteira]] completamente nova (Monero, Bitcoin ou June), para a qual envia o montante antes de o oferecer.

O código QR impresso à direita contém a [[Seed|frase de recuperação]] desta carteira. As palavras também estão escritas por baixo, caso o código se torne ilegível. À esquerda estão o montante, a data de criação e uma linha "usado em" para preencher. O texto no cheque está em francês.

<figure>
  <%= image_tag @record.figure, alt: "Três cheques de papel numa mesa: Monero, Bitcoin e June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Ilustração com códigos fictícios.
  </figcaption>
</figure>

## Preparar um cheque

Na página do gerador, escolha um design: França, Suíça, Arménia, Estados Unidos e México têm cada um o seu, e França tem várias versões regionais. Depois escolha a moeda (Monero, Bitcoin ou June) e introduza o montante, nessa moeda ou em euros. A conversão usa a taxa atual.

Clique em "Générer les chèques", depois envie o montante a partir da sua própria carteira. Para praticar sem gastar nada, pode criar cheques de teste vazios. Só resta imprimir a página numa folha A4 comum e recortá-la.

Este vídeo, em francês, mostra todo o processo:

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "CHEQUE CRIPTO MONERO - Acelerar a adoção, tangível e sem telemóvel #MoneroCheque",
created_at: "2024-10-26"
) %>

## Levantá-lo

A pessoa que recebe o cheque instala uma carteira para a moeda do cheque no seu telemóvel, depois restaura a carteira do cheque usando o código QR ou as palavras impressas. O montante aparece uma vez que a carteira tenha sincronizado.

Aconselhe-a a mover os fundos imediatamente para uma carteira que ela própria criou. Enquanto o dinheiro permanecer na carteira do cheque, qualquer pessoa que tenha visto as palavras pode gastá-lo. Para criar a sua própria: <%= article_link_to(Tutorial, "cakewallet-monero") %> (para Monero) e <%= article_link_to(Tutorial, "crash-course") %> (para Bitcoin).

> [!WARNING]
> Trate um cheque como uma nota: quem o detiver, ou lhe tiver tirado uma foto, pode levantá-lo. Nunca o publique online nem o envie através de uma app de mensagens.

## Quando o usar

O cheque adequa-se a montantes pequenos e primeiras vezes: um aniversário, um workshop de introdução, um agradecimento a um voluntário. Há algo para pegar, e a parte técnica pode esperar até amanhã.

Para um pagamento quotidiano entre duas pessoas que já têm carteiras, não acrescenta nada. Uma transferência direta é mais rápida e segura.

## De onde vem a ideia

Não inventámos o princípio. Emprestámo-lo dos G-cheques, os cheques de papel com códigos QR feitos pela comunidade [[G1|June]], e adaptámo-lo ao Monero e Bitcoin.

Também não cria dinheiro nem notas. O cheque transporta simplesmente dinheiro que já existe.

## Links úteis

- [O gerador de cheques](https://monero-map.org/cheque)
- [O vídeo de demonstração](https://www.youtube.com/watch?v=mK3AaPkwxSk)
