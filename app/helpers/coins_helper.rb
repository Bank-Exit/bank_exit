module CoinsHelper
  def name_with_ticker(coin)
    value = image_tag(icon_by_coin(coin.identifier),
                      title: coin.name,
                      alt: "Logo for #{coin.name}",
                      loading: :lazy,
                      class: 'w-10 rounded-full inline-flex mr-2')
    value += coin.name

    return value unless coin.ticker?

    value + tag.span(" (#{coin.ticker})", class: 'opacity-70')
  end

  # `Coin` identifier or `Merchant` column => `Merchant#coins` name sharing
  # the same logo.
  COIN_LOGO_ALIASES = {
    'bitcoin-lightning-network' => 'lightning',
    'bitcoin-lightning-network-contactless' => 'lightning_contactless',
    'contact_less' => 'lightning_contactless'
  }.freeze

  def icon_by_coin(coin)
    case coin.to_sym
    when :gold then 'coins/logo-gold.webp'
    when :silver then 'coins/logo-silver.jpg'
    else
      "coins/logo-#{COIN_LOGO_ALIASES.fetch(coin.to_s, coin)}.svg"
    end
  end

  # Map filtered by one of the `Merchant#coins`. Lightning has no filter of its
  # own on the map: it is included in the Bitcoin one, unless `onchain_only`.
  def map_path_for_coin(coin)
    case coin.to_s
    when 'bitcoin' then maps_path(coins: ['bitcoin'], onchain_only: '1')
    when 'lightning', 'lightning_contactless' then maps_path(coins: ['bitcoin'])
    else maps_path(coins: [coin])
    end
  end

  # @param html_options [Hash] extra HTML attributes, `class:` is merged
  def group_coins_list(coins, with_logo: true, size: 'w-12', **html_options, &)
    items = coins.map do |coin|
      name = coin.to_s.capitalize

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
        concat image_tag(icon_by_coin(coin_wallet.coin), class: 'absolute-center w-12 h-12')
      end
    else
      raw(svg) # rubocop:disable Rails/OutputSafety
    end
  end

  def lightning_logo(size: 'w-8', contact_less: false, striped: false)
    tag.div(class: 'avatar') do
      tag.div(class: "#{size} relative", title: striped ? I18n.t('no_ln') : 'Lightning Network') do
        elements = if contact_less
                     [
                       image_tag('coins/logo-lightning_contactless.svg', alt: 'Logo Lightning Contactless')
                     ]
                   else
                     [
                       image_tag('coins/logo-lightning.svg', alt: 'Logo Lightning')
                     ]
                   end

        if striped
          elements << tag.span(
            class: 'absolute top-[44%] -left-[20%] h-[12%] w-[140%] -rotate-45 bg-error'
          )
        end

        safe_join(elements)
      end
    end
  end

  # @return [Array<String>] known coins the map is filtered by
  def selected_map_coins
    Setting::MERCHANTS_FILTER_COINS.map(&:to_s) & Array(params[:coins])
  end

  # Other active filters of the map, to keep when the coins change.
  def hidden_coins_filter_params
    filters = params.slice(
      :search, :country, :continent, :category,
      :delivery, :order_by_survey, :onchain_only, :no_kyc
    ).to_unsafe_h.compact_blank

    # Remembered in session, but reset by a search without this param.
    filters[:include_atms] = '1' if include_atms?
    filters
  end
end
