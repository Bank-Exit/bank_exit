Deixar as suas criptomoedas numa exchange significa entregá-las a um terceiro, que pode congelar a sua conta, falir ou transmitir os seus dados. Este tutorial mostra-lhe como retomar o controlo com **Cake Wallet**, uma [[Wallet|carteira não-custodial]] gratuita e de código aberto: cria a sua própria carteira Monero, faz backup da sua [[Seed|frase de recuperação]], depois aprende a receber, enviar, comprar e gastar os seus [[XMR]].

> [!IMPORTANT]
> Este tutorial segue o vídeo "Viver sem banco" do coletivo. Preveja cerca de um quarto de hora, seguindo os passos no seu telemóvel.

<%= video_embed(
url: "https://youtube.com/embed/e7dywiZIpWg",
title: 'Tutorial de 15 minutos "Viver sem banco" - Cake Wallet e Monero',
created_at: "2024-05-12"
) %>

{{toc}}

## Porque uma carteira não-custodial?

Uma carteira não-custodial é uma carteira cujas chaves privadas são detidas só por si. Ninguém mais pode congelar os seus fundos ou pedir-lhe que justifique um pagamento: a app simplesmente assina, no seu telemóvel, as transações que decide enviar. Este é todo o sentido do dito "not your keys, not your coins".

Esta liberdade tem um preço: a segurança dos seus fundos assenta em si. Não há serviço de apoio ao cliente para repor uma palavra-passe, razão pela qual o backup da sua frase de recuperação, descrito abaixo, é o passo mais importante deste tutorial.

Quatro apps são usadas no vídeo:

| App         | Finalidade                                             |
| ----------- | --------------------------------------------------- |
| Cake Wallet | Carteira Monero e Bitcoin                           |
| Relai       | Compra de Bitcoin para uma carteira não-custodial            |
| BTC Map     | Mapa de empresas que aceitam Bitcoin                 |
| Bitrefill   | Cartões-presente de lojas convencionais, pagos com cripto |

## Instale a Cake Wallet

Descarregue a app a partir do site oficial, [cakewallet.com](https://cakewallet.com), que liga às várias fontes de instalação. No Android, pode escolher entre Google Play, F-Droid e o ficheiro APK descarregado diretamente: os dois últimos poupam-lhe de depender da loja de apps da Google. A Cake Wallet também está disponível em iPhone e desktop.

> [!WARNING]
> Instale a Cake Wallet apenas a partir dos links do seu site oficial. Apps de carteira falsas aparecem regularmente nas lojas de apps para roubar os fundos dos seus utilizadores.

## Crie a sua carteira Monero

Quando abre a app, aceite os termos de utilização, escolha **Criar uma nova carteira**, depois defina um código PIN. Este código protege apenas o acesso à app no seu telemóvel: não pode restaurar a carteira. Escolha um que difira do código de desbloqueio do seu telemóvel, para que alguém que o tenha visto digitar não possa abrir também a sua carteira.

A Cake Wallet suporta várias criptomoedas. Selecione **Monero (XMR)**, dê um nome à sua carteira, depois escolha o formato da frase de recuperação. O vídeo usa o formato **Legacy de 25 palavras**, o mais difundido entre as carteiras Monero.

## Faça backup da sua frase de recuperação

A Cake Wallet mostra depois a sua frase de recuperação de 25 palavras. Estas palavras são a sua carteira: permitem restaurá-la num novo telemóvel após uma perda, um roubo ou uma avaria. Inversamente, qualquer pessoa que as conheça pode esvaziar os seus fundos sem nunca tocar no seu telemóvel.

Copie-as à mão, em papel, por ordem, e verifique cada palavra. Para montantes grandes, uma placa de metal gravada resiste melhor ao fogo e à água, e várias cópias guardadas em lugares diferentes protegem-no de um desastre.

> [!CAUTION]
> Nunca tire uma foto ou uma captura de ecrã da sua frase de recuperação, nunca a guarde numa cloud ou numa app de notas, e nunca a dê a ninguém, nem mesmo a alguém que afirme ser o suporte da Cake Wallet.

## Mostre os montantes em euros

Por defeito, a Cake Wallet pode mostrar o valor do seu saldo em dólares. Para mudar para euros, abra as definições, vá a **Ecrã** e selecione **EUR** como moeda.

## Receba Monero

Para receber um pagamento, toque em **Receber**: a app mostra o seu endereço Monero como texto e como código QR. Ambos representam o mesmo endereço; dê um deles à pessoa que lhe está a pagar, copiando o endereço ou deixando-a scannear o código QR.

O pagamento aparece na app logo após ser enviado, mas ainda tem de ser confirmado pela rede Monero. O saldo correspondente permanece indisponível durante cerca de vinte minutos, enquanto a transação é incluída em vários blocos.

## Envie Monero

Para pagar, toque em **Enviar**, depois introduza o endereço do destinatário ou, melhor, scanneie o seu código QR: um endereço Monero tem quase cem caracteres, e um erro de digitação é facilmente cometido. Depois introduza o montante, adicione uma nota se quiser, e confirme.

As taxas de transação do Monero são baixas, geralmente alguns cêntimos. A Cake Wallet permite aumentar a prioridade da transação, e portanto as suas taxas, se tiver pressa.

> [!TIP]
> Antes de enviar um pagamento, verifique que a app está sincronizada com a rede. Uma carteira não atualizada pode mostrar um saldo errado ou falhar ao enviar a transação.

## Compre Monero com euros

A Cake Wallet permite comprar Monero sem sair da app. Toque em **Comprar**, escolha um dos fornecedores oferecidos e o montante que quer, depois efetue a transferência bancária solicitada. O seu endereço Monero é preenchido automaticamente: os XMR chegam diretamente à sua carteira.

Estes fornecedores cobram geralmente entre 1 e 3% de taxas, e podem requerer verificação de identidade ([[KYC]]) dependendo do montante. Se preferir evitá-la, o tutorial <%= article_link_to(Tutorial, "monero-nokyc") %> apresenta outro método.

## Gaste os seus Monero

A forma mais simples de gastar os seus XMR é pagar a um comerciante que os aceite diretamente. O [mapa Bank-Exit](<%= maps_path %>) lista as empresas que aceitam Monero ou Bitcoin, perto de si e online.

Se nenhuma empresa estiver ao seu alcance ainda, serviços como a Bitrefill vendem cartões-presente e recargas para muitas lojas convencionais, pagáveis em criptomoedas.

## Boas práticas de segurança

Uma vez a sua carteira configurada, alguns hábitos bastam para a manter segura: guarde a sua frase de recuperação offline, verifique o endereço do destinatário antes de cada pagamento, e atualize a app regularmente. Guarde no seu telemóvel apenas o que poderia permitir-se perder, como o dinheiro numa carteira, e nunca use uma carteira cujas chaves não detém.

Tem agora uma carteira Monero pessoal, com a qual pode receber, enviar, comprar e gastar XMR sem depender de qualquer intermediário. A soberania financeira começa aí: com o controlo das suas próprias chaves.
