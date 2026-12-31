Os nossos emails, fotos, documentos, viagens e conversas passam principalmente por uma mão-cheia de empresas americanas, os [[GAFAM]]. Os seus serviços são convenientes e muitas vezes gratuitos, mas este conforto tem um preço: os nossos dados alimentam o seu modelo de negócio, os nossos hábitos dependem dos seus termos, e uma conta pode ser fechada de um dia para o outro, sem recurso. O coletivo incentiva as pessoas a sair dos bancos para retomar o controlo do seu dinheiro; a mesma lógica aplica-se à vida digital. Des-GAFAMizar significa substituir estes serviços, um a um, por alternativas que respeitam a sua privacidade e o deixam no comando das suas ferramentas.

{{toc}}

## Porque retomar o controlo

O primeiro problema é a **privacidade**. Um serviço gratuito geralmente ganha o seu dinheiro explorando os dados dos seus utilizadores: conteúdo de email analisado, histórico de navegação, localização, agenda. Esta informação é usada para visar publicidade, mas também pode ser entregue às autoridades. Nos Estados Unidos, o Cloud Act permite ao governo exigir a uma empresa americana os dados que aloja, mesmo em servidores localizados na Europa.

O segundo é a **dependência**. Quando todos os seus ficheiros, os seus contactos e o seu acesso a outros serviços dependem de uma única conta, a sua suspensão basta para o cortar de uma grande parte da sua vida. Os termos de utilização podem mudar, um serviço pode tornar-se pago ou desaparecer, e não tem voz no assunto.

O terceiro é coletivo: **soberania**. Um país, uma empresa ou uma associação cujas ferramentas dependem de poucas firmas estrangeiras não controla nem a disponibilidade dessas ferramentas nem o destino dos seus dados. Escolher [[FOSS|software livre]] e fornecedores de alojamento independentes ajuda a construir um mundo digital mais diversificado e resiliente.

## Software livre, código aberto, gratuito: o que os diferencia

Estas palavras aparecem constantemente quando se procura uma alternativa, e são muitas vezes confundidas. Em inglês, "free" sozinho é ambíguo: pode significar liberdade ou preço.

O **software livre** garante quatro liberdades aos seus utilizadores: usá-lo para qualquer propósito, estudar o seu código, modificá-lo e redistribuí-lo, mesmo para ganhar dinheiro com isso. Estas liberdades impedem que um editor o enclausure: se o projeto mudar de rumo, outros podem pegar no seu código e levá-lo em frente. Firefox, LibreOffice ou Signal são software livre.

O **código aberto** refere-se na prática ao mesmo software, sob as mesmas licenças. O termo destaca um método de desenvolvimento aberto, onde "software livre" enfatiza a liberdade dos utilizadores. No entanto, é muitas vezes mal usado: código que é simplesmente publicado não é de código aberto se a sua licença proibir reutilizá-lo.

**Gratuito** fala apenas do preço. Chrome, Gmail ou WhatsApp não custam nada mas são fechados: não há forma de verificar o que fazem com os seus dados, que é precisamente como os paga. Inversamente, o software livre pode ser pago ou oferecer um plano pago, como Bitwarden ou Proton.

**Não comercial** descreve uma licença que torna o código legível e modificável, mas proíbe o uso comercial sem o consentimento do editor. O software não é então nem software livre nem de código aberto, uma vez que falta uma das liberdades: este é o caso de [Anytype](https://anytype.io), uma app encriptada para notas pessoais e bases de dados.

| Tipo | <div class="text-center">Usar para qualquer propósito</div> | <div class="text-center">Estudar o código</div> | <div class="text-center">Modificar</div> | <div class="text-center">Redistribuir</div> | Preço | Exemplos |
| --- | --- | --- | --- | --- | --- | --- |
| Software livre | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | Gratuito ou pago | Firefox, LibreOffice, Signal |
| Código aberto | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | Gratuito ou pago | Brave, Bitwarden, Proton Mail |
| Não comercial | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Não,</span> sem uso comercial</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim,</span> sem fins lucrativos</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:success) %><span class="sr-only">Sim,</span> sem fins lucrativos</div> | Gratuito ou pago | Anytype |
| Proprietário gratuito | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Não,</span> nos termos do editor</div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Não</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Não</span></div> | <div class="flex flex-col items-center gap-1 text-center"><%= status_icon(:error) %><span class="sr-only">Não</span></div> | Gratuito | Chrome, WhatsApp, Gmail |

## As alternativas, da mais simples à mais avançada

Não é necessário mudar tudo num fim de semana: uma transição demasiado abrupta desanima rapidamente. As alternativas abaixo estão ordenadas da mais simples à mais avançada, e para cada uso, a mais acessível vem primeiro. Os primeiros passos levam alguns minutos, sem perder nada; os últimos levam algum tempo e habilidade técnica.

| Dificuldade                                                 | Serviço GAFAM                  | Alternativas                                 |
| ---------------------------------------------------------- | ------------------------------ | -------------------------------------------- |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Search                  | DuckDuckGo, Startpage, SearXNG               |
| <span class="badge badge-soft badge-success">Fácil</span>   | Chrome, Edge, Safari           | Brave, Firefox, LibreWolf, Tor Browser       |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Translate               | Tradução Firefox, LibreTranslate          |
| <span class="badge badge-soft badge-success">Fácil</span>   | WhatsApp, Messenger            | Signal, Session, Matrix                      |
| <span class="badge badge-soft badge-success">Fácil</span>   | Facebook, X, Instagram         | Mastodon, Nostr                              |
| <span class="badge badge-soft badge-success">Fácil</span>   | Google Maps, YouTube           | CoMaps, OsmAnd, NewPipe, FreeTube            |
| <span class="badge badge-soft badge-warning">Médio</span> | Gmail, Outlook                 | Proton Mail, Tuta                            |
| <span class="badge badge-soft badge-warning">Médio</span> | Um endereço de email em todo o lado   | Aliases Proton ou Tuta, SimpleLogin, addy.io |
| <span class="badge badge-soft badge-warning">Médio</span> | O gestor da Google ou Apple    | Bitwarden, KeePassXC                         |
| <span class="badge badge-soft badge-warning">Médio</span> | Google Drive, OneDrive, iCloud | Proton Drive, Nextcloud                      |
| <span class="badge badge-soft badge-warning">Médio</span> | Google Docs, Microsoft 365     | CryptPad, OnlyOffice, LibreOffice            |
| <span class="badge badge-soft badge-warning">Médio</span> | ChatGPT, Gemini, Copilot       | LM Studio, Ollama, com Mistral ou Qwen      |
| <span class="badge badge-soft badge-error">Avançado</span> | O Android da Google, iOS          | /e/OS, GrapheneOS, LineageOS                 |
| <span class="badge badge-soft badge-error">Avançado</span> | Windows, macOS                 | Linux Mint, Ubuntu, Fedora, Omarchy          |
| <span class="badge badge-soft badge-error">Avançado</span> | A cloud dos GAFAM                    | Nextcloud, Immich, Vaultwarden               |

### O motor de busca

<span class="badge badge-soft badge-success">Fácil</span>

Esta é a mudança mais simples: uma definição no seu browser. A Google regista cada uma das suas pesquisas e usa-as para o perfilar. [DuckDuckGo](https://duckduckgo.com) não guarda o seu histórico e funciona tal como a Google. [Startpage](https://www.startpage.com) mostra resultados da Google sem transmitir a sua identidade, e o Brave Search assenta no seu próprio índice. Os mais curiosos podem experimentar o SearXNG, um meta-motor de busca livre que pode mesmo alojar você mesmo.

### O browser web

<span class="badge badge-soft badge-success">Fácil</span>

O browser vê tudo o que faz online: os sites visitados, os formulários preenchidos, as palavras-passe digitadas. No entanto, o Chrome é construído pela maior empresa de publicidade do mundo, e o Edge pela Microsoft; ambos estão ligados à conta do seu editor.

O mais simples é o [Brave](https://brave.com): construído sobre a base livre do Chrome, mantém o seu aspeto e importa os seus marcadores, mas bloqueia anúncios e rastreadores pronto a usar. Pode desativar as suas funções de criptomoeda e inteligência artificial se não as usar. [Firefox](https://www.mozilla.org/firefox/) é o principal browser livre que não assenta no motor da Google; precisa de alguma configuração, como ativar a proteção melhorada contra rastreamento e adicionar a extensão uBlock Origin. [LibreWolf](https://librewolf.net) é uma sua versão já configurada para a privacidade. Finalmente, o browser [[Tor]] encaminha a sua ligação através de vários relays para esconder o seu endereço IP; mais lento, é melhor reservá-lo para usos que requerem anonimato.

O Firefox e o LibreWolf também traduzem páginas diretamente no seu computador, sem as enviar para um servidor. Para um texto, [LibreTranslate](https://libretranslate.com) substitui o Google Translate: este tradutor de software livre pode ser usado online ou auto-alojado.

### Conversas e redes sociais

<span class="badge badge-soft badge-success">Fácil</span>

O WhatsApp encripta o conteúdo das mensagens, mas a Meta recolhe os metadados: quem fala com quem, quando e com que frequência. O Signal é a alternativa mais fácil de adotar: funciona como o WhatsApp, com o seu número de telemóvel. [Session](<%= tutorial_path("session-messaging") %>) vai mais longe ao nem sequer pedir um número, e o Matrix adequa-se a grandes grupos, ou a um coletivo que quer o seu próprio servidor. Os três são [[E2EE|encriptação de ponta a ponta]].

Uma app de mensagens só é útil se os seus amigos e família a usarem: sugira-lhes que instalem a mesma app e ajude-os a dar o passo.

Para publicar e seguir notícias, o Mastodon parece-se com o X e funciona com uma conta simples. [[Nostr]] requer gerir uma chave privada, mas nenhuma plataforma pode eliminar a sua conta lá. O artigo sobre o [workshop #KipInTouche](<%= blog_path("workshop-kipintouche") %>) compara estas ferramentas em detalhe.

### Mapas e vídeo

<span class="badge badge-soft badge-success">Fácil</span>

Basta instalar uma app. Os mapas livres do [[OSM|OpenStreetMap]] são muitas vezes mais detalhados do que os da Google, especialmente para caminhos e lojas locais. [CoMaps](<%= tutorial_path("import-merchants-in-comaps") %>), muito simples, e OsmAnd, mais completo, usam-nos offline, sem o localizar em nome de terceiros.

Para ver YouTube sem conta nem rastreamento, o NewPipe no Android e o FreeTube no computador agem como clientes. O PeerTube, uma plataforma de vídeo federada que qualquer pessoa pode alojar, também lhe permite publicar os seus próprios vídeos.

### Email

<span class="badge badge-soft badge-warning">Médio</span>

Mudar o seu endereço de email requer um pouco mais de organização, uma vez que é o que lhe permite recuperar as palavras-passe de quase todas as suas contas. [Proton Mail](https://proton.me/mail), com sede na Suíça, e [Tuta](https://tuta.com), com sede na Alemanha, encriptam as suas mensagens e não leem o seu conteúdo. Ambos oferecem também um calendário e contactos encriptados, que substituem o Google Calendar.

Para mudar sem perder nada, conserve o seu antigo endereço durante algum tempo e reencaminhe-o para o novo, enquanto atualiza as suas contas e avisa os seus contactos.

Aproveite a oportunidade para deixar de dar o mesmo endereço a todos. Usado em todo o lado, permite que as suas contas sejam cruzadas de um serviço para outro, e a menor fuga de dados entrega-o aos spammers. Um alias é um endereço substituto que reencaminha mensagens para a sua caixa de correio real: cria um por site, e desativa-o se começar a receber spam, sem tocar no resto. O mais simples é usar os aliases integrados no Proton ou no Tuta; serviços especializados como [SimpleLogin](https://simplelogin.io), parte do Proton, ou [addy.io](https://addy.io), que é de código aberto, geram-nos com um clique a partir do browser.

### Palavras-passe

<span class="badge badge-soft badge-warning">Médio</span>

Confiar as suas palavras-passe ao browser da Google ou ao porta-chaves da Apple aprofunda a sua dependência da sua conta. [Bitwarden](https://bitwarden.com), software livre, sincroniza as suas palavras-passe em todos os seus dispositivos e importa as do Chrome com alguns cliques. [KeePassXC](https://keepassxc.org) armazena tudo num ficheiro encriptado que conserva você mesmo; é você quem sincroniza e faz backups.

### Armazenamento e documentos

<span class="badge badge-soft badge-warning">Médio</span>

Mover os seus ficheiros leva tempo, especialmente se forem muitos. O Proton Drive é a opção mais simples, encriptada de ponta a ponta, na mesma conta que o Proton Mail. [Nextcloud](https://nextcloud.com) substitui o Google Drive, mas também o calendário, contactos e galeria de fotos: abra uma conta com um anfitrião de confiança ou instale-o no seu próprio servidor se estiver à vontade com a parte técnica.

Para documentos, [CryptPad](https://cryptpad.org) permite a várias pessoas escrever textos e folhas de cálculo encriptados online, sem nada a instalar, tal como o Google Docs. No computador, [OnlyOffice](https://www.onlyoffice.com), próximo do Microsoft Office, e [LibreOffice](https://www.libreoffice.org) substituem-no sem subscrição.

### Inteligência artificial

<span class="badge badge-soft badge-warning">Médio</span>

Cada pergunta feita ao ChatGPT, Gemini ou Copilot vai para os servidores do seu editor, junto com o que revela sobre a sua saúde, o seu trabalho ou os seus planos. A única forma de manter estas trocas para si é executar o modelo na sua própria máquina: nada sai de sua casa, e o assistente funciona mesmo offline.

O mais simples é instalar [LM Studio](https://lmstudio.ai), que descarrega um modelo e o usa como o ChatGPT, sem conta e sem linha de comandos. Os chamados modelos abertos publicam os seus pesos, muitas vezes sob uma licença livre, mas raramente os dados usados para os treinar: os da Mistral, uma empresa francesa, ou Qwen, da Alibaba, mais capaz mas discreto em tópicos sensíveis para Pequim. Conte com um computador recente com pelo menos 16 GB de memória; uma boa placa gráfica torna as respostas muito mais rápidas, e os modelos pequenos continuam a ser menos relevantes do que os grandes serviços online.

Para aceder a partir de todos os seus dispositivos, [Ollama](https://ollama.com) executa o modelo num servidor, em casa ou num [[VPS]], e [Open WebUI](https://openwebui.com) dá-lhe uma interface web ao estilo do ChatGPT. Sem placa gráfica, no entanto, um VPS só pode lidar com modelos pequenos, e aqueles que a têm são caros de alugar.

### O telemóvel

<span class="badge badge-soft badge-error">Avançado</span>

O smartphone é o dispositivo que mais sabe sobre nós. Um telemóvel Android standard envia constantemente dados para a Google, e um iPhone torna-o completamente dependente das escolhas da Apple, uma vez que só ela decide quais as apps permitidas. Mudar o sistema de um telemóvel é um passo mais técnico: apaga o seu conteúdo, e é melhor fazê-lo num dispositivo com backup, ou mesmo de reserva.

O mais simples é comprar um telemóvel vendido com [/e/OS](https://e.foundation), um Android de origem francesa privado dos serviços Google. [GrapheneOS](https://grapheneos.org), mais seguro, instala-se a partir de um simples browser web, mas principalmente em telemóveis Pixel, o que é algo irónico: uma vez instalado, a Google já não tem acesso a ele. O artigo <%= article_link_to(Blog, "grapheneos-private-phone") %> detalha as suas proteções, a escolha do telemóvel e a sua instalação. [LineageOS](https://lineageos.org) funciona em muitos modelos, mas a sua instalação leva mais passos.

As apps são depois instaladas a partir da Aurora Store, que dá acesso ao catálogo da Play Store sem uma conta Google, ou a partir do [F-Droid](https://f-droid.org), que só oferece software livre.

### O computador

<span class="badge badge-soft badge-error">Avançado</span>

O Windows e o macOS podem dar lugar ao Linux. [Linux Mint](https://linuxmint.com), cuja interface se assemelha à do Windows, é a distribuição mais acolhedora para principiantes; Ubuntu e Fedora são outras escolhas comuns. Pode primeiro experimentar o Linux Mint a partir de uma pen USB, sem instalar nada. Para quem está à vontade com o teclado, [Omarchy](https://omarchy.org) oferece um desktop moderno, completamente configurado, impulsionado por atalhos em vez do rato. O Linux também dá uma segunda vida aos computadores que o Windows considera demasiado velhos.

### O servidor doméstico

<span class="badge badge-soft badge-error">Avançado</span>

Como último passo, pode alojar os seus próprios serviços: os seus ficheiros, as suas fotos ou o seu assistente de IA ficam então fisicamente em casa. Num pequeno computador dedicado, como um mini PC, pode instalar apps como Nextcloud para ficheiros, Immich para fotos, Vaultwarden para palavras-passe, Ollama e Open WebUI para IA, ou um [[Node|nó]] Bitcoin.

Um servidor doméstico permanece ligado todo o tempo e depende da sua ligação: planeie um backup dos seus dados noutro suporte.

## Adotar uma boa higiene digital

Mudar de ferramentas não basta se continuar a espalhar os seus dados por todo o lado. Alguns hábitos, válidos qualquer que seja o software, reduzem bastante os rastos que deixa: criar um alias de email por site, fechar as contas que já não usa, evitar serviços que requerem um documento de identidade, fazer entregar as encomendas num ponto de recolha, ou cortar o acesso das apps ao microfone, à câmara e à sua localização.

O artigo <%= article_link_to(Blog, "digital-hygiene") %> detalha estes hábitos e mostra por onde começar.

## Os limites a conhecer

Des-GAFAMizar requer esforço. Algumas alternativas são menos polidas do que os serviços dos GAFAM, e o auto-alojamento significa manter o seu servidor, fazer backups e aplicar atualizações. Passar por um anfitrião sem fins lucrativos ou um serviço pago mas respeitoso é muitas vezes um bom compromisso. O custo é de facto um bom sinal: um serviço pelo qual paga tem menos razões para o vender.

O objetivo não é a pureza, mas a autonomia: cada serviço substituído reduz a sua exposição e a sua dependência. Manter uma conta Google para um uso específico, enquanto retomou o controlo do resto, é muito melhor do que não mudar nada.

## Ir mais longe

Sair dos GAFAM e sair dos bancos fazem parte do mesmo movimento: retomar o controlo das ferramentas de que dependemos todos os dias. Para continuar, saiba como [comunicar em privado com o Session](<%= tutorial_path("session-messaging") %>), [começar no Nostr](<%= tutorial_path("nostr-social-network") %>) ou [usar uma carteira Monero](<%= tutorial_path("cakewallet-monero") %>).

## Links úteis

- [Dégooglisons Internet, da Framasoft](https://degooglisons-internet.org) (em francês)
- [Privacy Guides, uma comparação de ferramentas que respeitam a privacidade](https://www.privacyguides.org/en/)
- [AlternativeTo, para encontrar uma alternativa a um software](https://alternativeto.net)
