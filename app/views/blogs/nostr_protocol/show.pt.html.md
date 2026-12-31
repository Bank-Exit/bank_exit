Grande parte da nossa comunicação online passa agora por uma mão-cheia de plataformas: redes sociais, apps de mensagens, espaços de publicação. Elas estabelece as regras, guardam os nossos dados e podem fechar uma conta de um dia para o outro. [[Nostr]] parte de outra ideia: em vez de mais uma plataforma, um protocolo aberto que lhe permite publicar e trocar sem depender de um servidor ou de uma empresa. Este artigo explica como funciona, o que traz e o que ainda lhe falta.

{{toc}}

## Um protocolo, não uma app

Nostr significa _Notes and Other Stuff Transmitted by Relays_. Não é uma rede social, mas um conjunto de regras partilhadas que permitem a diferentes apps entenderem-se entre si, como o [[HTTP]] faz para a web ou o [[SMTP]] para o email. Pode escrever a partir de uma app Android e ser lido por alguém que usa um cliente web, sem que nenhum dos dois controle o conjunto.

Esta separação entre o protocolo e as apps está no coração do projeto. A sua identidade e a sua rede já não estão ligadas a uma ferramenta: pode mudar de app sem perder os seus seguidores ou as suas publicações.

## Porque um novo protocolo

Numa rede social tradicional, tudo passa pelo servidor de uma única empresa. Ela armazena os dados, decide através dos seus algoritmos o que todos veem, e pode mudar as suas regras, restringir uma conta ou mudar como o conteúdo circula a qualquer momento.

```mermaid
flowchart LR
    You["👤 Você"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    subgraph PLATFORM["🏢 Rede social"]
    direction TB

    P(("Servidor central"))

    DATA["💾 Dados"]
    ALGO["🤖 Algoritmos"]

    P --> DATA
    P --> ALGO
    end

    You --> P
    Alice --> P
    Bob --> P
```

O Nostr substitui este servidor único por muitos **[[Relay|relays]]** independentes. Cada um escolhe a sua app e os relays a que se liga; enquanto duas pessoas partilharem pelo menos um relay, podem ler-se.

```mermaid
flowchart TB
    You["👤 Você"]
    Alice["👩 Alice"]
    Bob["👨 Bob"]

    AppYou["🤖 App Android <br> (Amethyst)"]
    AppAlice["🍎 App iOS <br> (Damus)"]
    AppBob["🕸️ App web <br> (Snort)"]

    You --> AppYou
    Alice --> AppAlice
    Bob --> AppBob

    subgraph NOSTR["🌐 Rede Nostr"]
    direction LR
        R1["Relay A"]
        R2["Relay B"]
        R3["Relay C"]
    end

    AppYou --> R1
    AppYou --> R2

    AppAlice --> R2

    AppBob --> R2
    AppBob --> R3

    R1 --- R2
    R2 --- R3
```

## Uma identidade baseada em criptografia

O Nostr não pede nem endereço de email nem palavra-passe. A sua identidade é um par de chaves. A [[nsec|chave privada]] é o seu segredo: permanece no seu dispositivo e é usada para assinar tudo o que publica. A [[npub|chave pública]] é o seu identificador: partilha-a livremente para que outros possam encontrar o seu perfil e verificar que as suas mensagens vêm realmente de si.

Quando publica, a sua app assina a mensagem com a sua chave privada, depois envia-a para os seus relays. Eles nunca conhecem esta chave: apenas armazenam e reenviam mensagens já assinadas. A app do seu leitor verifica a assinatura com a sua chave pública, o que garante que ninguém se pôde fazer passar por si ou alterar o seu texto pelo caminho.

```mermaid
sequenceDiagram
    participant You as 👤 Você
    participant YourApp as 📱 A sua app
    participant Relay as 🌐 Relay
    participant AliceApp as 📱 App da Alice
    participant Alice as 👩 Alice

    You->>YourApp: Escrever uma mensagem
    Note over YourApp: 🔐 Chave privada<br/>Armazenada só no seu dispositivo
    YourApp->>YourApp: Assinar a mensagem
    YourApp->>Relay: Publicar a mensagem assinada
    Relay-->>AliceApp: Reencaminhar a mensagem
    AliceApp-->>Alice: Mostrar a mensagem
```

## Eventos e relays

Tudo o que acontece no Nostr toma a forma de um **evento**: uma publicação, uma reação, um follow, uma atualização de perfil. Cada evento reúne um autor, um conteúdo, uma data e uma assinatura, para que permaneça verificável onde quer que seja copiado.

Os relays são os servidores que recebem, guardam e redistribuem estes eventos. Qualquer pessoa pode executar um, público, privado ou reservado a uma comunidade, e cada utilizador conta geralmente com vários ao mesmo tempo: se um fechar ou os censurar, as suas mensagens permanecem disponíveis noutro lado.

## O que o Nostr traz

O primeiro benefício é a portabilidade. Como a sua identidade é uma chave e não uma conta, acompanha-o de uma app para outra, junto com os seus follows e o seu histórico.

O protocolo é também totalmente aberto: qualquer pessoa pode construir uma app, um relay ou um serviço complementar sem pedir permissão. Esta liberdade já produziu muito mais do que redes sociais: ferramentas de publicação de formato longo, apps de mensagens, mercados, e até pagamentos Bitcoin integrados nas publicações. Finalmente, a ausência de um servidor central torna a rede no seu conjunto difícil de encerrar ou censurar.

## Limites atuais

Esta autonomia tem um preço. Tudo assenta na chave privada: se a perder, perde a sua identidade, e se alguém a roubar, pode publicar em seu nome, sem serviço de apoio ao cliente que lha devolva.

> [!WARNING]
> Nunca partilhe a sua chave privada, que começa com `nsec`, e faça backup offline. Nenhum relay ou app a poderá recuperar por si.

A experiência permanece também mais técnica do que uma rede social tradicional: compreender as chaves e escolher relays requer alguma aprendizagem. Quanto à moderação, não há autoridade central que trate disso; as apps e os relays oferecem os seus próprios filtros, e cada utilizador escolhe os que lhe convêm.

## O Nostr entre as tecnologias abertas

O Nostr pertence a uma longa tradição de ferramentas construídas sobre padrões partilhados em vez de sobre uma empresa:

| Tecnologia                  | Abordagem                                                |
| --------------------------- | ------------------------------------------------------ |
| Email                       | Vários fornecedores compatíveis com um protocolo comum     |
| Web                         | Sites independentes ligados por padrões abertos           |
| Nostr                       | Identidades e mensagens trocadas através de um protocolo aberto  |
| Redes sociais tradicionais | Uma plataforma geralmente controla as contas      |

O seu futuro dependerá da sua capacidade de se tornar acessível ao público em geral sem abdicar do que o torna forte: abertura, portabilidade e o controlo deixado ao utilizador.

## Ir mais longe

Para colocar isto em prática, o tutorial <%= article_link_to(Tutorial, "nostr-social-network") %> guia-o passo a passo: crie a sua identidade, faça backup da sua chave privada, escolha os seus primeiros relays e publique uma primeira mensagem. Pode depois experimentar outras apps e descobrir um ecossistema em rápida evolução.

## Links úteis

- [Site oficial do Nostr](https://nostr.com/)
- [Recursos Nostr](https://nostr.net/)
- [Especificações do protocolo (NIPs)](https://github.com/nostr-protocol/nips)
- [Encontre os seus contactos do Twitter no Nostr](https://nostr.directory/)
- Apps: [Primal](https://primal.net/) (web), [Amethyst](https://amethyst.social/) (Android), [Damus](https://damus.io/) (iPhone)
