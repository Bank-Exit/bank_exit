# The guided journeys of the website: each audience (individual,
# professional, association or creator) is given objectives, themselves
# split into ordered steps linking to the articles of the collective.
#
# A step offers one or several alternatives ("au choix"), and an
# alternative can chain several articles. A link targeting a precise
# section of an article carries the anchors of that section, keyed by
# locale: only the locales having their own template are listed, the
# others render the template of the default locale (see
# {JourneysHelper#journey_anchor}). A link can also carry a `coin` to
# illustrate the currency its article serves.
class JourneyPresenter < ApplicationPresenter
  MAP_CONSUMERS_ANCHORS = {
    fr: 'trouver-un-commerce',
    en: 'finding-a-business',
    es: 'encontrar-un-comercio',
    de: 'ein-unternehmen-finden',
    it: 'trovare-un-attività',
    pt: 'encontrar-uma-empresa'
  }.freeze
  MAP_MERCHANTS_ANCHORS = {
    fr: 'vous-êtes-commerçant',
    en: 'if-you-run-a-business',
    es: 'si-tienes-un-comercio',
    de: 'wenn-du-ein-unternehmen-führst',
    it: 'se-gestisci-un-attività',
    pt: 'se-gere-uma-empresa'
  }.freeze
  GROCERY_ORDER_ANCHORS = {
    fr: 'passer-une-commande',
    en: 'placing-an-order',
    es: 'realizando-un-pedido',
    de: 'eine-bestellung-aufgeben',
    it: 'effettuare-un-ordine',
    pt: 'fazer-uma-encomenda'
  }.freeze
  GROCERY_SHOP_ANCHORS = {
    fr: 'ouvrir-sa-boutique',
    en: 'opening-your-own-shop',
    es: 'abriendo-tu-propia-tienda',
    de: 'eröffne-deinen-eigenen-laden',
    it: 'aprire-il-tuo-negozio',
    pt: 'abrir-a-sua-própria-loja'
  }.freeze
  CRYPTOBOX_ANCHORS = {
    fr: 'autocollant-ou-bannière-de-don',
    en: 'sticker-or-donation-banner',
    es: 'sticker-o-banner-de-donación',
    de: 'aufkleber-oder-spendenbanner',
    it: 'adesivo-o-banner-di-donazione',
    pt: 'autocolante-ou-banner-de-doação'
  }.freeze
  CRASH_COURSE_ANCHORS = {
    fr: 'créer-vos-portefeuilles',
    en: 'create-your-wallets',
    es: 'crea-tus-wallets',
    de: 'erstelle-deine-wallets',
    it: 'crea-i-tuoi-wallet',
    pt: 'crie-as-suas-carteiras'
  }.freeze

  # @return [Array<Hash>] the audiences, with their article references
  #   replaced by the decorated records
  def audiences
    @audiences ||= resolve(build_audiences)
  end

  # @return [Array<Hash>] the groups of common resources, with their
  #   article references replaced by the decorated records
  def resource_groups
    @resource_groups ||= resolve(build_resource_groups)
  end

  private

  def build_resource_groups
    [
      {
        key: :context,
        links: [
          blog('presentation-bank-exit'),
          blog('cbdc-digital-euro'),
          blog('france-debt')
        ]
      },
      {
        key: :news,
        links: [
          project('coinadoptionscore'),
          blog('bank-exit-assembly-2025'),
          blog('bank-exit-assembly-2026')
        ]
      }
    ]
  end

  def build_audiences
    [
      {
        key: :individual, icon: 'user-round', objectives: [
          {
            key: :pay,
            steps: [
              step(:wallet,
                   tutorial('cakewallet-monero', coin: 'monero'),
                   tutorial('crash-course',
                            anchors: CRASH_COURSE_ANCHORS,
                            hint: :crash_course_sections),
                   choice: true),
              step(:get_coins,
                   tutorial('monero-nokyc', hint: :buy_no_kyc, coin: 'monero'),
                   tutorial('bitcoin-nokyc', hint: :buy_no_kyc, coin: 'bitcoin'),
                   project('cheque', hint: :receive_cheque),
                   choice: true),
              step(:spend,
                   project('map', anchors: MAP_CONSUMERS_ANCHORS, hint: :find_merchant),
                   project('grocery', anchors: GROCERY_ORDER_ANCHORS, hint: :place_order),
                   route('directories_path', :directory, icon: 'book-open'),
                   choice: true),
              step(:after_first_payment,
                   project('open-crypto-portfolio', hint: :track_savings),
                   tutorial('import-merchants-in-comaps', hint: :offline_merchants),
                   project('flyer', hint: :flyer_supports),
                   choice: true, optional: true)
            ]
          },
          {
            key: :digital_life,
            steps: [
              step(:hygiene, blog('digital-hygiene')),
              step(:degafamisation, blog('degafamisation')),
              step(:workshop, blog('workshop-kipintouche')),
              step(:communicate,
                   tutorial('session-messaging'),
                   [blog('nostr-protocol'), tutorial('nostr-social-network')],
                   blog('grapheneos-private-phone', hint: :go_further),
                   choice: true)
            ]
          },
          {
            key: :tech,
            steps: [
              step(:node, tutorial('monero-node-easymonerod')),
              step(:qubic, blog('qubic-vs-monero-08-2025'), optional: true)
            ]
          }
        ]
      },
      {
        key: :professional, icon: 'store', objectives: [
          {
            key: :in_store,
            steps: [
              step(:wallet_prereq, tutorial('cakewallet-monero'), prerequisite: true),
              step(:setup, tutorial('cryptopayment-for-business')),
              step(:inform_customers,
                   project('cryptobox', anchors: CRYPTOBOX_ANCHORS, hint: :sticker),
                   project('flyer', hint: :flyer_supports),
                   choice: true),
              step(:be_found,
                   [project('map', anchors: MAP_MERCHANTS_ANCHORS, hint: :merchant_section),
                    route('new_merchant_proposal_path', :propose_merchant)]),
              step(:accounting, tutorial('accounting')),
              step(:tools, tutorial('documentation-embed-map'), optional: true)
            ]
          },
          {
            key: :online,
            steps: [
              step(:wallet_prereq, tutorial('cakewallet-monero'), prerequisite: true),
              step(:choose_solution,
                   project('libremonero', hint: :online_shop),
                   project('grocery', anchors: GROCERY_SHOP_ANCHORS, hint: :marketplace),
                   choice: true),
              step(:be_found,
                   [route('directories_path', :directory, icon: 'book-open'),
                    route('new_directory_path', :propose_directory, icon: 'circle-plus')]),
              step(:accounting, tutorial('accounting'))
            ]
          },
          {
            key: :visibility,
            steps: [
              step(:be_found,
                   [project('map', anchors: MAP_MERCHANTS_ANCHORS, hint: :merchant_section),
                    route('new_merchant_proposal_path', :propose_merchant)],
                   [route('directories_path', :directory, icon: 'book-open'),
                    route('new_directory_path', :propose_directory, icon: 'circle-plus')],
                   choice: true),
              step(:embed_map, tutorial('documentation-embed-map'), optional: true),
              step(:distribute,
                   project('flyer', hint: :flyer_supports),
                   optional: true),
              step(:accounting, tutorial('accounting'))
            ]
          }
        ]
      },
      {
        key: :association, icon: 'heart-handshake', objectives: [
          {
            key: :donations,
            steps: [
              step(:wallet, tutorial('cakewallet-monero')),
              step(:funding, tutorial('funding-monero')),
              step(:banner,
                   project('cryptobox', anchors: CRYPTOBOX_ANCHORS, hint: :donation_banner))
            ]
          },
          {
            key: :vote,
            steps: [
              step(:voxpopuli, project('voxpopuli'))
            ]
          }
        ]
      }
    ]
  end

  # A step of a journey. Each alternative is a link or a chain of links;
  # several alternatives are presented as a choice.
  def step(key, *alternatives, **options)
    {
      key: key,
      alternatives: alternatives.map { |alternative| Array.wrap(alternative) },
      **options
    }
  end

  def tutorial(identifier, **options)
    { article: Tutorial, identifier: identifier, **options }
  end

  def project(identifier, **options)
    { article: Project, identifier: identifier, **options }
  end

  def blog(identifier, **options)
    { article: Blog, identifier: identifier, **options }
  end

  # A link to a page of the website which is not an article.
  def route(path, hint, **options)
    { route: path, hint: hint, **options }
  end

  # Replaces the article references of the structure with their decorated
  # record, so that the views only manipulate ready-to-display links. An
  # unknown identifier raises here rather than rendering a broken link.
  def resolve(node)
    case node
    when Array
      node.map { |child| resolve(child) }
    when Hash
      if node[:article]
        record = node[:article].find(node[:identifier]).decorate
        node.except(:article, :identifier).merge(record: record)
      else
        node.transform_values { |value| resolve(value) }
      end
    else
      node
    end
  end
end
