module CoinsHelper
  # `Coin` identifier or `Merchant` column => `Merchant#coins` name sharing
  # the same logo.
  COIN_LOGO_ALIASES = {
    'bitcoin-lightning-network' => 'lightning',
    'bitcoin-lightning-network-companion-app' => 'lightning_companion_app',
    'bitcoin-lightning-network-contactless' => 'lightning_contactless',
    'contact_less' => 'lightning_contactless'
  }.freeze

  def icon_by_coin(coin)
    "coins/logo-#{COIN_LOGO_ALIASES.fetch(coin.to_s, coin)}.svg"
  end

  # Label of a coin variant, e.g. "LN sans contact" for the contactless
  # Lightning, from the merchant attribute translations.
  def coin_variant_label(coin)
    name = COIN_LOGO_ALIASES.fetch(coin.identifier, coin.identifier)
    Merchant.human_attribute_name(name, default: coin.display_name)
  end

  # Logos of the coins suggested by the header search. Not in the cached
  # suggestions: their path changes with the assets of each deployment.
  #
  # @return [Hash{String => String}] logo path by coin
  def search_filter_coin_logos
    MerchantSearchQuery::COIN_ALIASES.keys.index_with { image_path(icon_by_coin(it)) }
  end

  # Map filtered by one of the `Merchant#coins` or by a `Coin` identifier.
  # Lightning has no filter of its own on the map: it is included in the Bitcoin
  # one, unless `onchain_only`.
  def map_path_for_coin(coin)
    case COIN_LOGO_ALIASES.fetch(coin.to_s, coin.to_s)
    when 'bitcoin' then maps_path(coins: ['bitcoin'], onchain_only: '1')
    when 'lightning', 'lightning_companion_app', 'lightning_contactless' then maps_path(coins: ['bitcoin'])
    else maps_path(coins: [coin])
    end
  end

  # @param html_options [Hash] extra HTML attributes, `class:` is merged
  def group_coins_list(coins, with_logo: true, size: 'w-12', **html_options, &)
    items = coins.map do |coin|
      name = Merchant.human_attribute_name(coin.to_s, default: coin.to_s.capitalize)

      tag.div(class: 'avatar', title: name) do
        tag.div(class: size) do
          with_logo ? image_tag(icon_by_coin(coin), alt: name) : name
        end
      end
    end

    # The block content (e.g. a KYC badge) is appended as is to the list.
    items << capture(&) if block_given?

    tag.div(
      safe_join(items),
      **html_options,
      class: class_names('avatar-group -space-x-2', html_options[:class])
    )
  end

  def highlight_address(address)
    chars_to_highlight = 7

    return address if address.length <= chars_to_highlight * 2

    safe_join([
                tag.span(address[0, chars_to_highlight], class: 'text-primary mr-1'),
                address[chars_to_highlight...-chars_to_highlight],
                tag.span(address[-chars_to_highlight, chars_to_highlight], class: 'text-primary ml-1')
              ])
  end

  # @return [String] e.g. "bc1qw508d6...xw7kv8fq5l"
  def reduced_address(address)
    "#{address.first(10)}...#{address.last(10)}"
  end

  def coin_link_address_with_protocol(coin, address)
    protocol = coin
    protocol = 'g1' if coin == 'june'

    "#{protocol}://#{address}"
  end

  def qr_code_for_coin_wallet(coin_wallet, show_logo: false)
    return unless coin_wallet&.public_address

    qr = RQRCode::QRCode.new(coin_wallet.public_address)
    svg = qr.as_svg(
      fill: :white,
      offset: 10,
      color: '000',
      shape_rendering: 'crispEdges',
      module_size: 6,
      standalone: true,
      use_path: true,
      svg_attributes: { class: 'max-w-xl mx-auto rounded-lg border' }
    )

    if show_logo
      tag.div(class: 'relative') do
        concat raw(svg) # rubocop:disable Rails/OutputSafety
        concat image_tag(icon_by_coin(coin_wallet.coin), class: 'absolute-center size-12')
      end
    else
      raw(svg) # rubocop:disable Rails/OutputSafety
    end
  end

  def lightning_logo(size: 'w-8', striped: false)
    tag.div(class: 'avatar') do
      tag.div(class: "#{size} relative", title: striped ? I18n.t('no_ln') : 'Lightning Network') do
        elements = [image_tag('coins/logo-lightning.svg', alt: 'Logo Lightning')]

        if striped
          elements << tag.span(
            class: 'absolute top-[44%] -left-[20%] h-[12%] w-[140%] -rotate-45 bg-error'
          )
        end

        safe_join(elements)
      end
    end
  end
end
