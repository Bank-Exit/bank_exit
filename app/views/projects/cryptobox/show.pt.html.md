Para receber uma doação ou um pagamento em criptomoeda, tudo o que precisa é de um endereço. Ainda tem de o mostrar: quase cem caracteres colados no fundo de uma página não inspiram confiança, e ninguém os digitará à mão. [CryptoBox](https://monero-map.org/crypto_box), a nossa ferramenta gratuita, transforma esse endereço num banner limpo com um código QR, para colar na montra de uma loja ou colocar num site. Este artigo mostra como criar o seu e usá-lo.

<p class="text-center"><%= link_to "Criar o meu banner", "https://monero-map.org/crypto_box", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Autocolante ou banner de doação

O CryptoBox faz dois tipos de visuais. O primeiro é um autocolante para comerciantes, para colocar na porta ou junto à caixa, para que os clientes saibam que podem pagar assim. O segundo é um banner de doação, para uma associação, um criador ou um projeto de software livre.

Em ambos os casos, escolhe entre Monero, Bitcoin e [[G1|June]]. Cada banner cobre uma única moeda. Se aceitar várias, crie um para cada.

[![Três autocolantes CryptoBox para Monero, Bitcoin e June](<%= image_path(@record.figure) %>)](https://monero-map.org/crypto_box)

## Criar o seu

Selecione a moeda, depois cole o seu endereço de receção. Vai encontrá-lo na sua [[Wallet|carteira]], no ecrã usado para receber um pagamento. Se ainda não tem uma, comece com o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

Pode depois adicionar um nome ou alcunha, junto com um endereço de site ou um email de contacto. O banner aparece com o seu código QR, e pode imprimi-lo ou guardá-lo como imagem.

> [!TIP]
> Antes de imprimir, scanneie o código com outro telemóvel e envie para si mesmo um montante minúsculo. Um erro no endereço é fácil de corrigir no ecrã, muito menos em cinquenta autocolantes.

## Exibi-lo num site

Para um site, o CryptoBox fornece código HTML para copiar e colar, junto com a imagem. Uma versão mais simples contém apenas a imagem e o endereço. Uma vez colocado, o banner já não depende do CryptoBox: se a ferramenta desaparecesse, o banner continuaria a funcionar.

O dinheiro vai diretamente para a sua carteira. O CryptoBox não cobra nada e não toma comissão, uma vez que tudo o que faz é diagramar o seu endereço.

## Um endereço que todos podem ver

Qualquer pessoa pode ler um endereço exibido publicamente, e as três moedas não se comportam da mesma forma. Com Bitcoin e June, as transações podem ser rastreadas: quem conhecer o endereço pode procurar os montantes recebidos. Com Monero, essa informação permanece ilegível. Se preferir não revelar o seu total de doações, escolha Monero.

## Usar a ferramenta offline

O [código fonte](https://github.com/Bank-Exit/Crypto_Box_sticker) é público, sob a licença livre AGPL-3.0. Pode descarregar o arquivo, descompactá-lo e abrir o ficheiro `index.html` no seu browser: o CryptoBox funciona então a partir do seu próprio computador.

## O que não faz

O CryptoBox mostra um endereço, nada mais. Não calcula um montante, não lhe diz quando chega um pagamento e não pode dizer qual cliente pagou. Para uma loja online, esse rastreamento é o trabalho do <%= article_link_to(Project, "libremonero") %>. Para uma loja física, o tutorial <%= article_link_to(Tutorial, "cryptopayment-for-business") %> apresenta as ferramentas para aceitar pagamentos.

Por enquanto, a interface está disponível apenas em francês. Prevemos traduzi-la para inglês.

## Links úteis

- [CryptoBox](https://monero-map.org/crypto_box)
- [Código fonte](https://github.com/Bank-Exit/Crypto_Box_sticker)
