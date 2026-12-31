As plataformas de crowdfunding como Leetchi ou GoFundMe pertencem a empresas privadas. Podem suspender uma angariação de fundos de que não gostem, exigir documentos comprovativos ou bloquear o acesso aos fundos, e já o fizeram por causas parfaitement legais. Uma angariação de fundos em Monero evita este risco: as doações vão diretamente para a sua carteira, sem qualquer intermediário financeiro capaz de as reter. Este tutorial mostra-lhe como criar uma com **Kuno**, uma plataforma dedicada de código aberto.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "Crie uma angariação de fundos IMPARÁVEL em 10 minutos com Monero e KUNO!",
created_at: "2024-08-07"
) %>

{{toc}}

## Porque uma angariação de fundos em Monero?

Com uma angariação de fundos em Monero, cada doação é uma transação enviada diretamente para o seu endereço. Uma vez confirmada, não pode ser nem revertida nem bloqueada, e nenhuma empresa detém o dinheiro em seu nome. O Kuno apenas apresenta o projeto e mostra as doações recebidas: se o site ficasse em baixo, os fundos já angariados permaneceriam na sua carteira, e os seus apoiantes poderiam continuar a enviar doações para o mesmo endereço.

Além desta resistência à censura, o Monero mantém as suas transações privadas. Os doadores permanecem anónimos, mas pode provar os montantes recebidos e as suas datas, o que lhe permite prestar contas sem expor ninguém.

## Descubra o Kuno

[O Kuno](https://kuno.anne.media) aloja todo o tipo de angariações de fundos: documentários, projetos artísticos, iniciativas cidadãs, ajuda humanitária, traduções ou projetos comunitários. Cada página apresenta o projeto e o seu organizador, o objetivo de financiamento, o endereço de receção Monero com o seu código QR, e o histórico de doações. Para contribuir, um doador só tem de scannear o código QR ou copiar o endereço a partir da sua própria carteira.

A primeira angariação de fundos do coletivo, criada para apoiar os agricultores, é um bom exemplo. Angariou mais de 5,65 [[XMR]] de cerca de trinta contribuintes, vários centenas de euros na altura. A sua página detalha como se destina a usar os fundos, com fotos, e qualquer pessoa pode seguir o histórico de doações lá.

## Prepare a sua carteira Monero

O Kuno precisa de duas informações da sua carteira: o seu endereço primário, para receber as doações, e a sua chave de visualização privada, para as mostrar. Se ainda não tem uma carteira, siga primeiro o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>. Idealmente, crie uma carteira dedicada à angariação de fundos, separada daquela que usa todos os dias.

### Obtenha o seu endereço primário

Na Cake Wallet, toque em **Receber** no ecrã principal e copie o seu endereço. Certifique-se de que é o endereço primário, que começa com `4`, e não um subendereço, que começa com `8`: o Kuno só pode rastrear doações com o endereço primário.

### Obtenha a sua chave de visualização privada

A chave de visualização privada permite ver os pagamentos recebidos por uma carteira, mas não gastá-los. É o que permite ao Kuno detetar doações e calcular o montante angariado, sem nunca poder tocar nos seus fundos.

Para a mostrar na Cake Wallet, abra as definições, vá a **Segurança e backup**, escolha **Mostrar seed e chaves** e introduza o seu código PIN. Desça até à linha `Secret view key` e copie apenas esta chave.

> [!CAUTION]
> Nunca partilhe a sua [[Seed|frase de recuperação]] nem a sua chave de gasto privada (`Secret spend key`), com o Kuno ou com qualquer outra pessoa: dão acesso total aos seus fundos.

## Crie a angariação de fundos

Vá a [Kuno](https://kuno.anne.media) e clique em **Iniciar um Kuno**. Comece pelo título, depois a descrição, que lhe granjeará a maior parte da confiança dos doadores. Explique quem é, porque está a lançar esta angariação de fundos, como o dinheiro será usado e o que espera alcançar. Diga também como o contactar ou verificar a sua identidade, por exemplo ligando ao seu site ou redes sociais se já tem uma comunidade. Imagens, etiquetas e links de contacto completam a página.

Depois defina o objetivo, em Monero. Um montante realista é melhor: uma primeira angariação de fundos que atinge o seu objetivo tranquiliza os contribuintes e dá impulso às seguintes.

Finalmente, introduza o seu endereço Monero, a sua chave de visualização privada e uma palavra-passe. O endereço de email é opcional, mas permitir-lhe-á editar a angariação de fundos mais tarde e receber uma notificação por cada doação. Clique em **Iniciar**: a sua angariação de fundos está online.

## Receba e acompanhe as doações

A sua página mostra agora o código QR, o endereço, o objetivo e o progresso da angariação de fundos. Para doar, os seus apoiantes abrem a sua carteira Monero, scanneiam o código QR, escolhem um montante e enviam a transação. Graças à chave de visualização privada, cada doação aparece automaticamente na angariação de fundos.

O Kuno, no entanto, vê apenas os pagamentos recebidos: o que gasta desta carteira permanece privado. Se quiser reportar como os fundos são usados, publique você mesmo atualizações sobre o projeto na descrição.

## Boas práticas

Uma angariação de fundos bem-sucedida assenta na confiança. Guarde a sua frase de recuperação offline, use uma carteira dedicada à angariação de fundos, explique claramente como os fundos serão usados e dê aos contribuintes formas de verificar quem é. Retoma o controlo de como os seus projetos são financiados, sem qualquer intermediário capaz de os travar.
