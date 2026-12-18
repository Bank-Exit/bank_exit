# Text of the header search, split into a free text and the merchants
# filters written as `key:value` words. Each filter takes several values
# separated by commas: the coins by name or ticker, the countries, the
# continents, the categories and the states (`is:`) by code or translated
# name.
#
# @example In French
#   query = MerchantSearchQuery.new('bio coins:xmr,btc country:allemagne,fr is:open')
#   query.text    #=> "bio"
#   query.filters #=> { coins: ["monero", "bitcoin"], country: ["DE", "FR"], is: ["open"] }
#   query.merchant_filters
#   #=> { coins: ["monero", "bitcoin"], country: ["DE", "FR"], open_now: true }
class MerchantSearchQuery
  # Also highlighted in the search field by the `research` controller.
  FILTER_KEYS = %w[coins country continent category is].freeze
  FILTER_WORD = /\A(#{FILTER_KEYS.join('|')}):(\S+)\z/i

  # A filter without value yet, e.g. `continent:` or `coins:,`.
  EMPTY_FILTER_WORD = /\A(#{FILTER_KEYS.join('|')}):,*\z/i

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

  # Option of {FilterMerchants} of each value of the `is:` filter, whose
  # labels are translated in `merchant_states`.
  STATE_OPTIONS = {
    'open' => :open_now,
    'new' => :recently_added,
    'delivery' => :delivery,
    'nokyc' => :no_kyc,
    'onchain' => :onchain_only
  }.freeze

  attr_reader :text, :filters

  # Empty filters are left out: they are neither filters nor searched words.
  #
  # @param query [String, nil]
  def initialize(query)
    words = query.to_s.split.grep_v(EMPTY_FILTER_WORD)
    filter_words, text_words = words.partition { FILTER_WORD.match?(it) }

    @text = text_words.join(' ')
    @filters = parse_filters(filter_words)
  end

  # @return [Boolean] true when there is a text or a filter to search
  def present?
    text.present? || filters.any?
  end

  # @return [Hash{Symbol => Array<String>, true}] arguments of {FilterMerchants}
  def merchant_filters
    states = filters.fetch(:is, [])
    state_options = states.to_h { [STATE_OPTIONS.fetch(it), true] }

    filters.except(:is).merge(state_options)
  end

  # Parameters of the map (`MapsController`) listing the same merchants. Its
  # form selects a single country, continent and category.
  #
  # @example
  #   MerchantSearchQuery.new('bio coins:xmr is:open').map_params
  #   #=> { search: "bio", coins: ["monero"], open_now: "1" }
  #
  # @return [Hash, nil] nil without filter, or with several values for a
  #   filter the map selects once
  def map_params
    return if filters.empty?

    single_filters = filters.slice(:country, :continent, :category)
    return if single_filters.values.any? { it.size > 1 }

    states = merchant_filters.select { |_key, value| value == true }

    {
      search: text.presence,
      coins: filters[:coins],
      **single_filters.transform_values(&:first),
      **states.transform_values { '1' }
    }.compact
  end

  # {FilterMerchants} ignores an empty coins list or no state: the search
  # must rather list no merchant, as with an unknown country.
  #
  # @return [Boolean] true when the coins or the states filter names no
  #   known value
  def only_unknown_values?
    filters[:coins] == [] || filters[:is] == []
  end

  private

  # The last value of a filter given twice wins.
  #
  # @return [Hash{Symbol => Array<String>}]
  def parse_filters(words)
    words.to_h do |word|
      key, value = FILTER_WORD.match(word).captures
      key = key.downcase.to_sym

      [key, cast(key, value)]
    end
  end

  # An unknown value is kept as a key: it then lists no merchant, unless
  # it is a category of the merchants without translation.
  def cast(key, value)
    values = value.split(',')

    case key
    when :coins
      values.filter_map { COINS[it.downcase] }.uniq
    when :category
      values.flat_map { translated_keys(it, category_names) || [it.downcase] }.uniq
    when :country
      values.flat_map { translated_keys(it, country_names) || [it.upcase] }.uniq
    when :continent
      values.flat_map { translated_keys(it, continent_names) || [it.upcase] }.uniq
    when :is
      values.flat_map { translated_keys(it, state_names) || [] }.uniq
    end
  end

  # Keys named by the value, as a key or a label of the current locale,
  # whatever the case and the accents: the exact ones, else the ones
  # starting with the value.
  #
  # @example In French
  #   translated_keys('Sage-femme', category_names) #=> ["midwife"]
  #   translated_keys('allem', country_names)       #=> ["DE"]
  #
  # @param names [Hash{String => Array<String>}] see {names_by_key}
  # @return [Array<String>, nil] nil when no key matches
  def translated_keys(value, names)
    name = normalize_name(value)
    return if name.empty?

    exact_keys = names.filter_map { |key, key_names| key if key_names.include?(name) }
    return exact_keys if exact_keys.any?

    prefixed_keys = names.filter_map do |key, key_names|
      key if key_names.any? { it.start_with?(name) }
    end

    prefixed_keys.presence
  end

  def category_names
    @category_names ||= names_by_key(I18n.t('categories'))
  end

  # Country names come from the `countries` gem, as {CountryPresenter#name}.
  def country_names
    @country_names ||= names_by_key(ISO3166::Country.translations(I18n.locale))
  end

  def continent_names
    @continent_names ||= names_by_key(I18n.t('continents'))
  end

  def state_names
    @state_names ||= names_by_key(I18n.t('merchant_states'))
  end

  # A key without label is still found by itself, e.g. Kosovo, added by
  # `config/initializers/country_select.rb`, has no label in the
  # translations of the `countries` gem.
  #
  # @param labels [Hash{Symbol, String => String, nil}] label of each key
  # @return [Hash{String => Array<String>}] normalized key and label of
  #   each key
  def names_by_key(labels)
    labels.to_h do |key, label|
      names = [key.to_s, label].compact_blank

      [key.to_s, names.map { normalize_name(it) }]
    end
  end

  # @example
  #   normalize_name('Médecin généraliste') #=> "medecin-generaliste"
  #   normalize_name('mobile_phone')        #=> "mobile-phone"
  def normalize_name(name)
    name.parameterize.tr('_', '-')
  end
end
