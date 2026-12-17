# Text of the header search, split into a free text and the merchants
# filters written as `key:value` words. The coins, by name or ticker, and
# the categories, by key or translated label, take several values
# separated by commas.
#
# @example
#   query = MerchantSearchQuery.new('bakery coins:xmr,btc country:fr')
#   query.text    #=> "bakery"
#   query.filters #=> { coins: ["monero", "bitcoin"], country: "FR" }
class MerchantSearchQuery
  # Also highlighted in the search field by the `research` controller.
  FILTER_KEYS = %w[coins country continent category].freeze
  FILTER_WORD = /\A(#{FILTER_KEYS.join('|')}):(\S+)\z/i

  # Coins handled by {FilterMerchants}, with their tickers.
  COIN_ALIASES = {
    'bitcoin' => %w[btc xbt],
    'lightning' => %w[ln],
    'monero' => %w[xmr],
    'june' => %w[g1 xg1],
    'gold' => %w[xau],
    'silver' => %w[xag]
  }.freeze

  # Coin of each name and alias, e.g. `"xmr" => "monero"`.
  COINS = COIN_ALIASES.each_with_object({}) do |(coin, aliases), coins|
    [coin, *aliases].each { coins[it] = coin }
  end.freeze
  private_constant :COINS

  attr_reader :text, :filters

  # @param query [String, nil]
  def initialize(query)
    filter_words, text_words = query.to_s.split.partition { FILTER_WORD.match?(it) }

    @text = text_words.join(' ')
    @filters = parse_filters(filter_words)
  end

  # @return [Boolean] true when there is a text or a filter to search
  def present?
    text.present? || filters.any?
  end

  # {FilterMerchants} ignores an empty coins list: the search must
  # rather list no merchant, as with an unknown country.
  #
  # @return [Boolean] true when the coins filter names no known coin
  def only_unknown_coins?
    filters[:coins] == []
  end

  private

  # The last value of a filter given twice wins.
  #
  # @return [Hash{Symbol => String, Array<String>}] arguments of {FilterMerchants}
  def parse_filters(words)
    words.to_h do |word|
      key, value = FILTER_WORD.match(word).captures
      key = key.downcase.to_sym

      [key, cast(key, value)]
    end
  end

  def cast(key, value)
    case key
    when :coins
      coins = value.downcase.split(',')
      coins.filter_map { COINS[it] }.uniq
    when :category
      categories = value.split(',')
      categories.flat_map { category_keys(it) }.uniq
    when :country, :continent
      value.upcase
    end
  end

  # Keys of the categories named by a key or a label of the current locale,
  # whatever the case and the accents: the exact ones, else the ones
  # starting with the value. An unknown value is kept as a key, as some
  # categories of the merchants have no translation.
  #
  # @example In French
  #   category_keys('Sage-femme') #=> ["midwife"]
  #   category_keys('boulang')    #=> ["bakery"]
  #
  # @return [Array<String>]
  def category_keys(value)
    name = normalize_category(value)
    return [value.downcase] if name.empty?

    exact_keys = category_names.filter_map { |key, names| key if names.include?(name) }
    return exact_keys if exact_keys.any?

    prefixed_keys = category_names.filter_map do |key, names|
      key if names.any? { it.start_with?(name) }
    end

    prefixed_keys.presence || [value.downcase]
  end

  # @return [Hash{String => Array<String>}] normalized key and label of
  #   each category key
  def category_names
    @category_names ||= I18n.t('categories').to_h do |key, label|
      [key.to_s, [normalize_category(key.to_s), normalize_category(label)]]
    end
  end

  # @example
  #   normalize_category('Médecin généraliste') #=> "medecin-generaliste"
  #   normalize_category('mobile_phone')        #=> "mobile-phone"
  def normalize_category(name)
    name.parameterize.tr('_', '-')
  end
end
