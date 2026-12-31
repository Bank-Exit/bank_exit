[[Nostr]] é um protocolo aberto sobre o qual se constroem redes sociais descentralizadas. As suas publicações não são armazenadas por uma empresa mas transmitidas para [[Relay|relays]], servidores que qualquer pessoa pode executar: se um deles as eliminar, permanecem disponíveis nos outros. A sua conta, por sua vez, é apenas um par de chaves criptográficas que só você controla. Este tutorial guia-o nos seus primeiros passos com **Snort**, um cliente Nostr que funciona diretamente no browser.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - twitter decentralizado, incensurável!",
created_at: "2024-08-17"
) %>

{{toc}}

## Crie a sua conta no Snort

Vá a [snort.social](https://snort.social) e clique em **Registar**. O registo leva alguns ecrãs, e os passos são muito semelhantes na maioria dos outros clientes Nostr.

![Página inicial do Snort](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Comece por escolher um nome de utilizador, depois um avatar.

![Criar conta](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Escolher foto](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

O Snort sugere depois selecionar os seus interesses e algumas contas a seguir, para que o seu feed não esteja vazio quando chegar.

![Selecionar interesses](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Seguir amigos](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Finalmente, pode esconder alguns tipos de conteúdo do seu feed, como conteúdo para adultos ou política. Todas estas escolhas podem ser alteradas mais tarde.

## Uma identidade que lhe pertence

Pode ter notado: o Snort não pediu nem endereço de email nem número de telemóvel. No Nostr, a sua identidade reduz-se a duas chaves geradas quando se regista. A chave pública, chamada [[npub]] pelas suas primeiras letras, é o seu identificador: permite que outros o encontrem e verifiquem que as suas publicações vêm realmente de si. A chave privada, chamada [[nsec]], assina essas publicações e deve permanecer secreta.

Esta identidade não depende do Snort. Pode importar a sua chave privada para outra app Nostr a qualquer momento e encontrar lá o seu perfil e os seus follows.

![Feed limpo](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Explore o seu feed e siga perfis

Aqui está o seu feed de notícias. Para encontrar pessoas ou tópicos, use **Pesquisar** no menu, depois clique em **Seguir** nos perfis que lhe interessam: as suas publicações aparecerão agora no seu feed.

![Pesquisar conteúdo](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Seguir perfis](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Faça backup da sua chave privada

Antes de ir mais longe, faça backup da sua chave privada: é a única forma de recuperar a sua conta se mudar de dispositivo ou limpar o seu browser. Nas definições, clique em **Exportar chaves** e escreva a chave mostrada, ou a frase de recuperação se o Snort oferecer uma.

![Exportar chaves](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Confirmação de exportação de chaves](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Ninguém pode repor uma chave privada perdida: sem ela, a sua conta, contactos e mensagens desaparecem. Inversamente, qualquer pessoa que a conheça pode publicar em seu nome. Guarde-a offline e nunca a partilhe.

## Edite o seu perfil

Pode completar o seu perfil a qualquer momento alterando a sua foto, banner ou descrição.

![Editar perfil](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Publique a sua primeira nota

No Nostr, uma publicação chama-se nota. Clique no botão **Nova nota** no canto inferior esquerdo, escreva a sua mensagem na janela que se abre, depois confirme.

![Publicar mensagem](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Confirmação de publicação de mensagem](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

A sua nota é transmitida imediatamente para os relays a que o Snort está ligado, e é visível a partir de qualquer cliente Nostr.

![Mensagem transmitida](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Assuma que qualquer coisa que publique no Nostr pode permanecer online para sempre. Existe um pedido de eliminação, mas nada obriga os relays a honrá-lo, e uma nota pode ser copiada para relays que não conhece. É isso que torna o Nostr tão resistente à censura: tenha-o em mente antes de publicar.

## Ir mais longe

Para compreender em detalhe como funcionam as chaves, os relays e os eventos, leia o artigo <%= article_link_to(Blog, "nostr-protocol") %>. Pode depois experimentar outros clientes com a mesma identidade, como Amethyst no Android, Damus no iPhone ou Primal na web e mobile.

## Links úteis

- [Snort](https://snort.social)
- [Site oficial do Nostr](https://nostr.com/)
