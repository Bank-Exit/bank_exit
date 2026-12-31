O seu telemóvel sabe onde dorme, para quem liga, o que compra e a que horas se levanta. Num telemóvel Android normal, grande parte desta informação vai para a Google; num iPhone, a Apple decide sozinha o que lhe é permitido instalar. [GrapheneOS](https://grapheneos.org) oferece uma terceira via: um [[FOSS]] Android, privado da Google e endurecido para a segurança, que se instala a partir de um simples browser web. Este artigo explica o que muda, em que telemóveis funciona, como o instalar e a que tem de renunciar. Aprofunda o passo do telemóvel, o mais avançado do artigo <%= article_link_to(Blog, "degafamisation") %>.

{{toc}}

## O seu telemóvel sabe demasiado

Um telemóvel Android comprado numa loja não é apenas um telemóvel: é também um sensor que trabalha para a Google. Os serviços Google, pré-instalados e impossíveis de desinstalar, têm acesso privilegiado ao sistema. Enviam regularmente a sua localização, a lista das suas apps, as suas pesquisas ou os seus contactos, mesmo quando não usa nenhuma app Google. O fabricante do telemóvel adiciona muitas vezes as suas próprias apps, que também recolhem dados.

O GrapheneOS substitui todo este software por um sistema que não contém nenhum serviço Google e não envia nada sem o seu consentimento.

```mermaid
---
title: 📱 Android normal
---
flowchart LR
    P["📱 O seu telemóvel"]
    G["🏢 Serviços<br/>Google pré-instalados"]
    D1["📍 Localização"]
    D2["📇 Contactos"]
    D3["📦 Apps<br/>usadas"]

    P --> G
    G --> D1
    G --> D2
    G --> D3
```

```mermaid
---
title: 🛡️ Com GrapheneOS
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "O seu telemóvel", pos: "b", w: 70, h: 70, constraint: "on" }
    A["🔒 Apps isoladas,<br/>permitidas uma a uma"]
    N["🌐 Só o que<br/>tu permitires"]

    P --> A
    A --> N
```

## GrapheneOS em poucas palavras

O GrapheneOS é um sistema operativo para smartphone, construído a partir da versão de código aberto do Android publicada pela Google. Os seus desenvolvedores removem tudo o que pertence à Google, depois endurecem-no: corrigem vulnerabilidades, reforçam as proteções do sistema e adicionam definições de privacidade que o Android não oferece.

O projeto é gerido por uma fundação sem fins lucrativos com sede no Canadá e financiado por doações. O seu código é público e de código aberto: qualquer pessoa pode verificar o que faz. A interface continua a ser a do Android: encontra um ecrã inicial, notificações e definições familiares, e a maioria das apps funciona como antes.

> [!NOTE]
> O GrapheneOS não é um telemóvel, mas software que substitui o sistema original. Instala-se num telemóvel compatível, hoje um Google Pixel: uma ironia que faz sorrir, mas uma vez instalado o GrapheneOS, a Google já não tem acesso ao dispositivo.

## O que o GrapheneOS muda no dia a dia

### Privacidade sob o seu controlo

O GrapheneOS adiciona permissões que o Android não oferece, para decidir precisamente o que cada app pode fazer:

- **Rede**: pode negar a uma app qualquer acesso à internet. Um teclado, uma calculadora ou uma app de notas não precisa dela.
- **Sensores**: o acelerómetro ou a bússola, muitas vezes acessíveis sem perguntar, podem ser bloqueados.
- **Contactos e ficheiros limitados**: em vez de dar acesso a toda a sua agenda ou a todas as suas fotos, escolhe alguns contactos ou algumas pastas. A app pensa que tem acesso a tudo, mas só vê o que escolheu mostrar-lhe.

### Perfis para compartimentalizar a sua vida

Um telemóvel GrapheneOS pode conter vários **perfis**, como vários telemóveis num só. Cada perfil tem as suas próprias apps, ficheiros e contas, sem acesso aos outros. Pode por exemplo manter um perfil principal sem qualquer app Google, e um segundo perfil para as poucas apps que precisam dela.

```mermaid
---
title: Um telemóvel, dois perfis separados
---
flowchart LR
    P@{ img: "<%= image_path("blogs/grapheneos-private-phone/grapheneos-logo.svg") %>", label: "O seu telemóvel GrapheneOS", pos: "b", w: 70, h: 70, constraint: "on" }
    MAIN["🏠 Perfil<br/>principal"]
    SECOND["🧳 Segundo<br/>perfil"]
    M1["💬 Signal"]
    M2["🪙 Carteira<br/>Monero"]
    M3["🗺️ CoMaps"]
    S1["🧩 Google Play<br/>sandboxed"]
    S2["🏦 App<br/>bancária"]
    S3["🚆 App de<br/>transporte"]

    P --> MAIN
    P --> SECOND
    MAIN --> M1
    MAIN --> M2
    MAIN --> M3
    SECOND --> S1
    SECOND --> S2
    SECOND --> S3
```

Os dois perfis não partilham nada: uma app no segundo perfil não pode ler as suas mensagens nem conhecer os seus contactos do perfil principal.

### Segurança mais forte

O GrapheneOS também protege o telemóvel contra ataques e acesso físico:

- as **atualizações de segurança** são lançadas rapidamente e instalam-se automaticamente em segundo plano;
- o telemóvel **reinicia sozinho** após 18 horas sem ser desbloqueado, por defeito: os seus dados voltam então ao seu estado mais protegido, o que torna muito mais difícil extrair dados de um telemóvel roubado ou apreendido;
- a **porta USB-C** pode recusar qualquer ligação de dados quando o ecrã está bloqueado;
- um **PIN de coação** opcional apaga todo o telemóvel se for introduzido em vez do código habitual;
- no Pixel 8 e posteriores, uma proteção de memória hardware bloqueia toda uma família de vulnerabilidades usadas por spyware.

## E as apps?

A pergunta surge sempre: "As minhas apps funcionarão?" A resposta é sim para a grande maioria, com algumas exceções que vale a pena conhecer.

### Onde encontrar as suas apps

- A **GrapheneOS App Store** fornece algumas apps essenciais, incluindo o Google Play sandboxed, descrito abaixo.
- [F-Droid](https://f-droid.org) só oferece software livre e de código aberto, sem anúncios nem rastreamento.
- [Accrescent](https://accrescent.app), a loja recomendada pelo GrapheneOS e disponível na própria, verifica a assinatura e a origem de cada app. Ainda em alpha, só oferece um pequeno catálogo por agora.
- [Zapstore](https://zapstore.dev) é uma loja descentralizada, construída sobre [[Nostr]]: cada app é assinada pelo seu desenvolvedor, com a sua chave Nostr.
- **Aurora Store** dá acesso ao catálogo da Play Store sem uma conta Google.

### Google Play, mas sandboxed

Algumas apps não funcionam sem os serviços Google, para receber notificações por exemplo. O GrapheneOS permite instalar o Google Play numa [[Sandbox|sandbox]], como uma **app ordinária**, sem qualquer privilégio: só tem acesso ao que permitir, como qualquer outra app. Instalado num segundo perfil, o Google Play nem sequer vê nada do seu perfil principal.

### Apps bancárias e pagamento sem contacto

Este é o limite principal, e diz diretamente respeito a sair dos bancos. A maioria das apps bancárias funciona, mas algumas verificam que o telemóvel execute o sistema certificado pela Google, e recusam-se a abrir no GrapheneOS. A comunidade mantém uma [lista atualizada de apps bancárias compatíveis](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/): verifique-a antes de começar.

O pagamento sem contacto com o Google Wallet não funciona, porque a Google o reserva para os sistemas que certifica. Um cartão bancário, dinheiro ou um pagamento em criptomoeda continuam a ser alternativas simples.

> [!TIP]
> Para as suas criptomoedas, o GrapheneOS é uma excelente escolha: uma carteira como a Cake Wallet instala-se a partir da Accrescent ou do seu próprio repositório F-Droid, e pode remover-lhe qualquer permissão desnecessária. Também a pode ligar ao seu próprio [[Node|nó]], como explicado no tutorial <%= article_link_to(Tutorial, "monero-node-easymonerod") %>.

## Que telemóvel escolher

O GrapheneOS atualmente só funciona em telemóveis **Google Pixel**. Esta escolha não tem nada de ideológica: são os únicos telemóveis no mercado que permitem instalar outro sistema mantendo todas as proteções de hardware, especialmente o bootloader bloqueado e o chip de segurança.

O GrapheneOS segue o calendário de atualizações da Google. É portanto melhor escolher um modelo recente, ainda suportado durante vários anos:

| Modelo              | Atualizações até | Conselho                                  |
| ------------------ | ------------- | --------------------------------------- |
| Pixel 6, 6 Pro     | Terminado         | Evitar, exceto para testes               |
| Pixel 6a           | 2027          | Evitar, suporte a terminar em breve              |
| Pixel 7, 7 Pro, 7a | 2027 a 2028  | Bom em segunda mão, mas suporte mais curto   |
| Pixel 8, 8 Pro, 8a | 2030 a 2031  | Bom compromisso, proteção de memória      |
| Pixel 9, 9 Pro, 9a | 2031 a 2032  | Recomendado, o 9a para um orçamento pequeno  |
| Pixel 10, 10 Pro   | 2032          | Recomendado, o suporte mais longo        |

Os modelos "a" são os mais baratos, e um Pixel em segunda mão em bom estado é perfeitamente adequado. Evite no entanto os telemóveis vendidos por alguns operadores, especialmente nos Estados Unidos, cujo bootloader está bloqueado e impede a instalação.

O Pixel 10a também é suportado. Os modelos Pixel 11 já o são, mas ainda experimentalmente.

A escolha vai alargar-se: em março de 2026, a Motorola anunciou uma parceria com o GrapheneOS. Os primeiros modelos compatíveis são esperados em 2027, com sete anos de atualizações.

## Instalação, passo a passo

O GrapheneOS instala-se a partir do site oficial, com um **instalador web** que funciona em Chrome, Chromium, Edge ou Brave, e um cabo USB. O Firefox não funciona, porque não pode comunicar com um dispositivo ligado por USB. Não há linha de comandos a digitar: a página guia-o através de cada passo.

> [!WARNING]
> A instalação apaga todo o conteúdo do telemóvel. Faça backup das suas fotos, contactos e ficheiros, e sobretudo da [[Seed|frase seed]] das suas carteiras, antes de começar.

```mermaid
flowchart TB
    subgraph PREPARE["1️⃣ Preparar o telemóvel"]
    direction LR
        A["⚙️ Ativar<br/>desbloqueio OEM"]
        B["🔌 Ligar o telemóvel<br/>ao computador"]
        C["🔓 Desbloquear o<br/>bootloader"]

        A --> B --> C
    end

    subgraph INSTALL["2️⃣ Instalar o GrapheneOS"]
    direction LR
        D["💾 Instalar o GrapheneOS<br/>a partir do browser"]
        E["🔒 Bloquear de novo<br/>o bootloader"]
        F["📱 Configurar<br/>o telemóvel"]

        D --> E --> F
    end

    PREPARE ~~~ INSTALL

    style PREPARE fill:none,stroke:none,font-size:18px
    style INSTALL fill:none,stroke:none,font-size:18px
```

O [[Bootloader|bootloader]] é o programa que inicia o sistema quando o telemóvel é ligado. Desbloqueá-lo permite instalar o GrapheneOS; **bloqueá-lo de novo depois é essencial**: é o que garante, a cada arranque, que o sistema não foi modificado. O [guia oficial](https://grapheneos.org/install/web) detalha cada passo.

Uma vez instalado, o GrapheneOS atualiza-se sozinho, como um telemóvel ordinário. Só resta instalar as suas apps e configurar as suas permissões.

## Uma questão francesa

Em novembro de 2025, dois artigos do jornal francês _Le Parisien_ apresentaram o GrapheneOS como uma ferramenta favorecida por trafficantes de droga, e um procurador sugeriu que o projeto poderia ser processado se não cooperasse com a justiça. Os desenvolvedores responderam removendo todos os seus servidores de França.

Este episódio recorda um velho debate: uma ferramenta que protege a privacidade de todos pode também ajudar alguns a fugir à lei, como o dinheiro, a encriptação ou o segredo da correspondência. O GrapheneOS não oferece acesso privilegiado à polícia, nem a ninguém mais, e é precisamente isso que o torna fiável para um jornalista, um ativista, uma vítima de assédio ou simplesmente alguém que se recusa a ser rastreado. Usar o GrapheneOS é perfeitamente legal.

## Limites a conhecer

O GrapheneOS protege melhor, mas requer alguns compromissos.

- **Só Pixels.** Tem de comprar um telemóvel Google, enquanto espera pelos modelos Motorola.
- **Algumas apps recusam-se a funcionar**, especialmente apps bancárias ou de pagamento, e o pagamento sem contacto com o Google Wallet é impossível.
- **Tem de fazer escolhas.** As permissões e os perfis são poderosos, mas requerem pensar no que cada app deveria poder fazer.
- **Sem suporte comercial.** A ajuda vem da documentação e do [fórum](https://discuss.grapheneos.org) da comunidade.

## Alternativas ao GrapheneOS

O GrapheneOS não é o único Android sem Google. As alternativas são mais simples ou funcionam em mais telemóveis, mas protegem menos bem contra ataques. O /e/OS e o iodéOS são construídas a partir do LineageOS, e substituem os serviços Google por **microG**, uma reescrita livre que é suficiente para a maioria das apps receber as suas notificações ou obter uma localização, sem uma conta Google.

### /e/OS, o Android pronto a usar

Criado pelo francês Gaël Duval, fundador da distribuição Mandrake Linux, [/e/OS](https://e.foundation) visa antes de tudo a simplicidade. A sua empresa, Murena, vende telemóveis com ele já instalado, incluindo Fairphones, que a Fairphone também oferece na sua própria loja: liga-o e usa-o, como um telemóvel ordinário. A Murena também oferece uma conta opcional, com email, calendário e armazenamento online, para substituir o Gmail e o Google Drive de uma vez.

A sua função **Advanced Privacy** bloqueia rastreadores nas apps, pode esconder o seu endereço IP passando por [[Tor]] e dar uma localização falsa às apps que a pedem sem razão. Por outro lado, o bootloader só pode ser bloqueado de novo em alguns modelos, com as versões oficiais do sistema.

### iodéOS, o bloqueador de rastreadores integrado

Desenvolvido pela iodé, uma empresa francesa, [iodéOS](https://iode.tech) é semelhante ao /e/OS. O seu ponto forte é um **bloqueador de anúncios e rastreadores** integrado no sistema: funciona em todas as apps e mostra, app a app, as ligações que bloqueou. Percebe rapidamente quanto um telemóvel ordinário comunica em segundo plano.

A iodé também vende telemóveis com ele pré-instalado, novos ou recondicionados, incluindo Fairphones. A empresa bloqueia o bootloader de novo sempre que o modelo o permite, o que não é o caso de todos.

### LineageOS, para estender a vida de um telemóvel velho

[LineageOS](https://lineageos.org) é o projeto comunitário em que os dois anteriores se baseiam, sucessor do CyanogenMod. Funciona em centenas de modelos, incluindo telemóveis que o seu fabricante deixou de atualizar há muito tempo: é a melhor forma de dar uma segunda vida a um dispositivo que dorme numa gaveta.

Não contém nenhum serviço Google, nem microG por defeito, e a sua instalação envolve linhas de comandos. Sobretudo, o bootloader permanece desbloqueado na maioria dos modelos: o LineageOS protege bem a sua privacidade da Google, muito menos de alguém que tivesse o telemóvel nas mãos.

### Como escolher

- Para a **melhor proteção**, mesmo em caso de roubo ou apreensão, escolha o GrapheneOS num Pixel.
- Para um telemóvel **pronto a usar**, sem instalar nada, compre um dispositivo com /e/OS ou iodéOS.
- Para **reciclar um telemóvel velho** que não é um Pixel, instale o LineageOS.

| Sistema                               | Telemóveis                   | Pontos fortes                                          |
| ------------------------------------ | ------------------------ | -------------------------------------------------- |
| [GrapheneOS](https://grapheneos.org) | Pixel, em breve Motorola     | O mais seguro, perfis e permissões avançadas |
| [/e/OS](https://e.foundation)        | Fairphone, Pixel, outros | Vendido pré-instalado, de origem francesa                |
| [iodéOS](https://iode.tech)          | Fairphone, Pixel, outros | Francês, bloqueador de rastreadores integrado                   |
| [LineageOS](https://lineageos.org)   | Muitos modelos         | Estende a vida dos telemóveis velhos                     |

## Ir mais longe

O GrapheneOS é provavelmente o passo mais eficaz para proteger a sua privacidade todos os dias: o telemóvel é o dispositivo que mais sabe sobre nós, e é também aquele com que pagamos cada vez mais. Completa naturalmente a abordagem apresentada no artigo <%= article_link_to(Blog, "degafamisation") %>.

Uma vez o seu telemóvel configurado, siga o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %> para gerir os seus moneros nele, discretamente.

## Links úteis

- [Site oficial do GrapheneOS](https://grapheneos.org)
- [Guia de instalação web](https://grapheneos.org/install/web)
- [Funcionalidades do GrapheneOS](https://grapheneos.org/features)
- [Fórum da comunidade](https://discuss.grapheneos.org)
- [Compatibilidade de apps bancárias](https://privsec.dev/posts/android/banking-applications-compatibility-with-grapheneos/)
