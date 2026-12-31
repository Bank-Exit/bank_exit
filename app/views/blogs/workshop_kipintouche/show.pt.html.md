Os projetos europeus de "Controlo de Conversas" que permitiriam às instituições ler mensagens privadas, os controlos de identidade anunciados em França para abrir uma conta nas redes sociais, a crescente pressão sobre as plataformas: as nossas comunicações estão cada vez mais expostas. Em julho de 2026, o workshop #KipInTouche apresentou ferramentas livres para retomar o controlo delas, sejam conversas privadas, grupos ou publicações públicas, sem depender de uma única jurisdição ou ator que possa ser forçado a entregar os seus dados.

Foram abordadas duas famílias de ferramentas: mensagens encriptadas, com Session e Matrix, e redes sociais descentralizadas, com Nostr e Mastodon. Este artigo resume o essencial.

<%= video_embed(
url: "https://www.youtube.com/embed/OWYkYrSJuck",
title: "Workshop Anti-censura #KipInTouche - Session Matrix Nostr Mastodon 07-2026",
created_at: "2026-07-25"
) %>

{{toc}}

## Descentralizado ou federado

Antes de escolher uma ferramenta, precisa de compreender como a sua rede está organizada, porque é daí que vem a sua resistência à censura.

Numa rede **descentralizada**, como o Session ou o Nostr, nenhum servidor tem um papel especial: a sua conta existe independentemente de cada um deles e sobrevive se um encerrar. Não há nada a administrar, mas a força do conjunto depende da vitalidade da rede: se não restar ninguém para executar nós, ela extingue-se.

Numa rede **federada**, como o Matrix ou o Mastodon, servidores independentes falam entre si. A sua conta é criada num deles e desaparece com ele se este falhar. Em troca, pode executar o seu próprio servidor e manter o controlo total sobre ele: a resiliência assenta então na pessoa ou coletivo que o administra.

| Critério                | Descentralizado         | Federado                  |
| ------------------------ | --------------------- | -------------------------- |
| Dependência de um servidor   | Nenhuma                  | Ligada ao servidor escolhido  |
| Primeiros passos          | Nada a gerir     | Um servidor a administrar     |
| Se um nó/servidor falhar   | A conta sobrevive  | A conta pode desaparecer  |
| Auto-alojamento             | Não necessário         | Possível e recomendado   |

## Mensagens encriptadas

### Session

O Session retoma os princípios de encriptação do Signal, mas sem o seu ponto fraco: o Signal é centralizado e alojado pela Amazon nos Estados Unidos, onde o Cloud Act permite às autoridades exigir acesso aos dados. O Session em vez disso aplica [[E2EE|encriptação de ponta a ponta]] sobre uma rede mundial de nós, sem servidor central, sem nome de domínio único e sem jurisdição de que dependa. Encerrá-lo seria extremamente difícil para um censor.

O registo não requer nem número de telemóvel nem endereço de email. A app funciona em telemóveis e computadores, suporta chamadas de áudio e encripta grupos de até 50 pessoas. O [tutorial do Session](<%= tutorial_path("session-messaging") %>) detalha a sua instalação.

> [!NOTE]
> A fundação que mantém o Session teve dificuldades de financiamento, mas assegurou o suficiente para continuar durante mais seis a doze meses. Mesmo que parasse, a rede continuaria a funcionar enquanto restarem nós ativos, tal como o Bitcoin funciona sem depender de uma organização.

### Matrix e Element

O Matrix é um protocolo de mensagens federado e encriptado de ponta a ponta, cujo cliente mais conhecido é o Element. A sua principal força é o tamanho dos grupos: um servidor bem dimensionado pode alojar salas de várias dezenas de milhares de pessoas. O Element está disponível na web sem instalação em [app.element.io](https://app.element.io), como app de desktop para Windows, macOS e Linux, e em mobile como Element X.

Para criar uma conta, escolhe primeiro o seu **homeserver**, depois um nome de utilizador e uma palavra-passe forte, antes de confirmar o seu endereço de email. Ao configurar as preferências, é melhor recusar a partilha de dados para limitar os metadados.

> [!IMPORTANT]
> O servidor pré-definido, matrix.org, tem sede no Reino Unido: se tivesse de cumprir uma ordem judicial, todos os seus utilizadores seriam afetados. Prefira um servidor independente gerido por um coletivo ou uma associação, como o [matrix.bank-exit.org](https://matrix.to/#/#go:matrix.bank-exit.org) da comunidade, ou execute o seu.

Uma vez registado, pode juntar-se a salas públicas, criar o seu próprio espaço público ou privado, e partilhar o seu link de perfil para que as pessoas o possam contactar. O Matrix também lhe pede que crie uma chave de recuperação: guarde-a bem, pois permite recuperar as suas mensagens num novo dispositivo e revogar uma sessão comprometida, por exemplo num telemóvel roubado.

Para alojar o seu próprio servidor, a comunidade fornisce um script de instalação automática: só precisa de introduzir o nome do servidor. Uma máquina modesta, com cerca de 100 GB de disco e 4 GB de memória, pode alojar vários milhares de utilizadores, e um simples backup dos ficheiros basta para mudar para outra máquina.

## Redes sociais descentralizadas

### Nostr

[[Nostr]] é um protocolo de rede social descentralizado. Oferece as utilizações do Twitter, perfis, reações, reposts e comentários, mas sem servidor central: uma vez publicado e copiado para vários [[Relay|relays]], uma mensagem torna-se praticamente impossível de remover, mesmo para o seu autor. Esta é a sua principal força contra a censura.

Como com o email, onde o Thunderbird e o Outlook leem o mesmo protocolo, o Nostr é usado através de apps chamadas clientes:

| Plataforma | Cliente recomendado                       | Nota                                                                    |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| Web      | [phoenix.social](https://phoenix.social) | Acesso direto, não requer conta                                      |
| iPhone   | Damus ou Primal                          | Primal = mais fluido, Damus = mais resiliente                               |
| Android  | Amethyst ou Primal                       | Amethyst = mais lento mas resiliente, Primal = fluido mas depende de uma cache  |

O Primal oferece a experiência quotidiana mais fluida, mas depende de um servidor de cache; o Amethyst é preferível quando a resiliência vem primeiro. Para começar, leia a [apresentação do protocolo Nostr](<%= blog_path("nostr-protocol") %>), depois siga o tutorial <%= article_link_to(Tutorial, "nostr-social-network") %>.

O Nostr também suporta _zaps_, micropagamentos Bitcoin através da [[LN|Lightning Network]] para apoiar diretamente um autor ou um meio de comunicação, sem cartão bancário. A comunidade prefere Monero por razões de privacidade, e os clientes que aceitam zaps Monero estão em desenvolvimento. Finalmente, as bridges retransmitem as publicações de muitos meios de comunicação para o Nostr: mesmo que o Twitter fosse bloqueado, poderia continuar a seguir as notícias.

Para encontrar a comunidade, procure a hashtag [#KipInTouche](https://phoenix.social/t/Kipintouche) no seu cliente.

### Mastodon

O Mastodon funciona no mesmo modelo federado que o Matrix, com uma interface próxima da do Twitter. Cria a sua conta em [mastodon.social](https://mastodon.social) ou noutro servidor, depois escolhe uma app entre os muitos clientes disponíveis em telemóvel, computador ou web.

Ao contrário de uma crença comum, o Mastodon não é um espaço sem regras: cada servidor tem os seus administradores, moderadores e código de conduta, e pode excluir contas abusivas. Os grupos podem ser públicos, só por convite ou restritos.

> [!IMPORTANT]
> Como com o Matrix, a escolha do servidor é decisiva: o mastodon.social depende de uma jurisdição, e a pressão legal sobre ele afetaria todos os seus utilizadores. O ideal continua a ser um servidor gerido pelo seu coletivo.

### SimpleX, como bónus

O SimpleX, uma app de mensagens avançada que lhe permite gerir várias identidades, foi mencionado no final do workshop. A comunidade não o promove por uma razão simples: multiplicar ferramentas dispersa os utilizadores e impede que cada plataforma alcance uma massa crítica.

## Resumo das ferramentas

| Ferramenta                  | Tipo                                                      | Arquitetura                                        | Uso                           | Tutorial                                             |
| --------------------- | --------------------------------------------------------- | --------------------------------------------------- | ----------------------------- | ---------------------------------------------------- |
| **Session**           | <span class="badge badge-primary">Mensagens</span>        | <span class="badge badge-info">Descentralizado</span> | 1-a-1 e grupos ≤ 50        | [Link](<%= tutorial_path("session-messaging") %>)    |
| **Matrix / Element**  | <span class="badge badge-primary">Mensagens</span>        | <span class="badge badge-success">Federado</span>  | Grupos grandes, escalável        | /                                                    |
| **Nostr**             | <span class="badge badge-secondary">Rede social</span> | <span class="badge badge-info">Descentralizado</span> | Publicações resistentes à censura    | [Link](<%= tutorial_path("nostr-social-network") %>) |
| **Mastodon**          | <span class="badge badge-secondary">Rede social</span> | <span class="badge badge-success">Federado</span>  | Alternativa ao Twitter moderada | /                                                    |
| **SimpleX** _(bónus)_ | <span class="badge badge-primary">Mensagens</span>        | <span class="badge badge-info">Descentralizado</span> | Identidades múltiplas           | /                                                    |

## Por onde começar

O mais simples é começar com o Session para as conversas quotidianas, uma vez que não há nada a administrar, e com o Nostr para seguir e publicar notícias sem medo da censura. O Matrix faz todo o sentido se o seu coletivo puder executar o seu próprio servidor, e o Mastodon se quiser uma presença pública com moderação.

A escolha do telemóvel também importa. No iPhone, a Apple decide sozinha quais as apps permitidas, o que o torna um beco sem saída para quem procura resiliência. O Android é mais aberto, embora a Google esteja a começar a restringir a instalação de apps fora da Play Store; o computador continua a ser a plataforma mais livre. No mesmo espírito, o workshop mencionou [OnlyOffice](https://www.onlyoffice.com), uma alternativa livre ao Microsoft Office, ou LibreOffice, com uma interface mais datada.

> [!IMPORTANT]
> O objetivo não é usar todas estas ferramentas ao mesmo tempo, mas convergir para algumas. Se o Pedro está no Session, o Paulo no SimpleX e o João no Matrix, ninguém se encontra: escolham em conjunto.
