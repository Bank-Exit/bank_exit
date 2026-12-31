Explicar Bitcoin e Monero ao seu padeiro entre dois clientes não é fácil. Criámos o nosso folheto para momentos como estes: um folheto de seis pages para imprimir e deixar no balcão, que responde às primeiras perguntas e mostra como aceitar um pagamento. Este artigo apresenta o que lá está, depois outro guia que pode distribuir.

<p class="text-center"><%= link_to "Abrir o folheto (PDF)", "/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank, class: "btn btn-primary btn-lg" %></p>

{{toc}}

<figure class="print:hidden">
  <iframe
    src="/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf"
    class="w-full rounded-lg lg:h-200"
    title="Folheto Bitcoin e Monero do coletivo Bank-Exit"
  ></iframe>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://github.com/Unbanked0/Sortie_De_Banque/blob/main/flyers/Flyers_EN_English/Flyers_SDB_2025_V4_8_ENG.pdf", target: :_blank do %>
      Descarregue o folheto <strong>Bitcoin & Monero</strong> completo a partir do
      <strong>GitHub</strong>
    <% end %>
  </figcaption>
</figure>

## As perguntas que todos fazem

A primeira metade do folheto lê-se como uma conversa. Porque estas duas moedas em vez de outras? O preço é estável? Quem as usa já? Quanto custa um pagamento? Podem ser roubadas? Cada pergunta recebe uma resposta curta.

O folheto não esconde os pontos delicados. Diz que o preço é volátil, e que os pagamentos Bitcoin podem ser rastreados enquanto os pagamentos Monero não. Enfatiza também a [[Seed|frase de recuperação]], a escrever em papel ou gravar em metal, e nunca guardar num telemóvel ou computador.

## Aceitar um primeiro pagamento

A segunda metade é prática, em quatro passos: descarregue a Cake Wallet, crie uma [[Wallet|carteira]], escreva as suas palavras, depois aprenda como um cliente pode obter os seus primeiros moneros. Para seguir estes passos ecrã a ecrã, leia o tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>.

O folheto sugere depois lugares para gastar o que recebeu, começando pelo [mapa](<%= maps_path %>) e <%= link_to "Mercearia da Liberdade", project_path("grocery") %>. Menciona também ferramentas mais avançadas, para uma empresa com funcionários ou uma loja online.

## O que vem a seguir

O último painel é para comerciantes que acabaram de dar o salto. Sugere colocar um logótipo na montra, dar ao contabilista uma lista das transações uma vez por mês, ser listado no mapa e fazer-no saber, para que possamos ajudar.

A contabilidade é muitas vezes o que mais preocupa as pessoas. O tutorial <%= article_link_to(Tutorial, "accounting") %> vem com uma folha de cálculo gratuita. Foi escrita a pensar em empresas francesas, como também o conselho contabilístico no folheto, portanto verifique as regras do seu próprio país.

## Um guia dedicado ao Monero

Para comerciantes que querem saber mais sobre Monero, Schmidt1024 fez um livreto ilustrado. Combina bem com o folheto.

<figure>
  <%= image_tag "projects/flyer/flyer_schmidt1024_poster_en.jpg", alt: "Guia Monero para Comerciantes" %>

  <figcaption class="text-xs text-center italic mt-2">
    <%= link_to "https://gitea.pro/schmidt1024/monero-for-merchants-booklet", target: :_blank do %>
      <strong>Monero para Comerciantes</strong> — guia ilustrado de
      <strong>Schmidt1024</strong>
    <% end %>
  </figcaption>
</figure>

## O que o folheto não faz

Seis pages não substituem uma formação adequada, e o folheto não é conselho de investimento, como ele próprio diz. A versão inglesa data de março de 2025, portanto as taxas e os serviços que menciona podem ter mudado. Para tomar o tempo de compreender tudo, o tutorial <%= article_link_to(Tutorial, "crash-course") %> começa do início.

## Links úteis

- [O folheto em formato PDF](/pdfs/Flyers_SDB_2025_V4_8_ENG.pdf)
- [O livreto de Schmidt1024](https://gitea.pro/schmidt1024/monero-for-merchants-booklet)
