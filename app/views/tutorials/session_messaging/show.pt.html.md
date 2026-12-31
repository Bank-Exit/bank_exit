WhatsApp, Telegram ou Signal requerem um número de telemóvel para criar uma conta, e esse número muitas vezes basta para ligar uma conta de mensagens a uma identidade real. **Session** funciona de forma diferente: a app não pede nem número de telemóvel nem endereço de email, [[E2EE|encripta as mensagens de ponta a ponta]] e encaminha-as através de uma rede descentralizada que esconde o seu [[IP|endereço IP]]. É a app de mensagens que o coletivo recomenda para uso quotidiano; este tutorial mostra-lhe como a instalar e enviar a sua primeira mensagem.

<%= video_embed(
url: "https://youtube.com/embed/OHnuD3m45SY",
title: "Tutorial de mensagens SESSION incensurável! - 12 min - stop Telegram censorship #paveldurov",
created_at: "2024-08-28"
) %>

{{toc}}

## Porque escolher o Session?

As apps de mensagens convencionais dependem dos servidores de uma única empresa, sujeita às leis de um único país. Podem ser forçadas a entregar metadados, como quem fala com quem e quando, ou ser bloqueadas de um dia para o outro. O Session funciona numa rede de [[Node|nós]] distribuídos por todo o mundo, sem servidor central: não há diretório de utilizadores para apreender nem ponto único para cortar.

O site [PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps) compara as apps de mensagens em detalhe segundo o quão bem respeitam a privacidade, se quiser ver onde o Session se posiciona entre as outras.

## Instale o Session

O Session está disponível em telemóveis e computadores. Descarregue a versão que corresponde ao seu dispositivo:

<%= render "tutorials/session_messaging/session_download" %>

As capturas de ecrã deste tutorial foram tiradas no Windows, mas os passos são os mesmos nas outras plataformas.

## Crie a sua conta

No primeiro arranque, clique em **Criar conta**. O Session dá-lhe imediatamente um identificador público, o ID da conta: uma longa cadeia de caracteres que começa com `05`. Desempenha o papel de um número de telemóvel sem revelar nada sobre si, e é o que vai partilhar com os seus contactos.

![Criar conta](<%= image_path("tutorials/messaging/1_create_account.jpg") %>)

Depois escolha um nome de exibição. É o nome que os seus contactos verão; não precisa de ser único nem corresponder ao seu nome real.

![Escolher um nome de exibição](<%= image_path("tutorials/messaging/2_choose_username.jpg") %>)

Chega então ao ecrã inicial do Session, que listará as suas conversas.

![Aceder ao painel de mensagens](<%= image_path("tutorials/messaging/3_session_dashboard.jpg") %>)

## Adicione um contacto e envie uma mensagem

Para escrever a alguém, clique em **Nova mensagem**, depois cole o ID da conta do seu contacto ou scanneie o seu código QR.

![Criar uma nova mensagem](<%= image_path("tutorials/messaging/4_new_message.jpg") %>)

![Adicionar um contacto](<%= image_path("tutorials/messaging/5_add_contact.jpg") %>)

Só resta escrever a sua primeira mensagem. O Session também lhe permite enviar ficheiros e mensagens de voz, e fazer chamadas.

![Envio da primeira mensagem](<%= image_path("tutorials/messaging/6_send_message.jpg") %>)

## Faça backup da sua palavra-passe de recuperação

Como o Session não conhece nem o seu número de telemóvel nem o seu endereço de email, não existe procedimento de "palavra-passe esquecida". A sua conta assenta inteiramente na sua **palavra-passe de recuperação**, uma série de palavras que encontrará nas definições da app. Permite-lhe recuperar a sua conta e contactos num novo dispositivo, ou usar o Session tanto no seu telemóvel como no seu computador: basta instalar a app e escolher restaurar uma conta existente.

![Backup da palavra-passe de recuperação](<%= image_path("tutorials/messaging/7_backup_seed.jpg") %>)

> [!CAUTION]
> Copie a sua palavra-passe de recuperação à mão, ou guarde-a num gestor de palavras-passe seguro. Nunca lhe tire uma captura de ecrã e nunca a partilhe com ninguém: quem a conhecer pode fazer-se passar por si. Sem ela, um dispositivo perdido significa uma conta perdida.

## Links úteis

- [Site oficial do Session](https://getsession.org/)
- [Comparação de apps de mensagens no PrivacySpreadsheet](https://privacyspreadsheet.com/messaging-apps)
