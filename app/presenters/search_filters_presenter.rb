# Values suggested for each filter of {MerchantSearchQuery} while typing
# in the header search, in the current locale. The countries and the
# categories are the ones of the available merchants.
#
# @example
#   SearchFiltersPresenter.new.suggestions['country']
#   #=> [{ value: "FR", label: "France", flag: "🇫🇷" }, ...]
class SearchFiltersPresenter < ApplicationPresenter
  # @return [Hash{String => Array<Hash>}] by filter key, the suggestions
  #   with the `value` inserted in the field, its `label`, and optionally
  #   its `flag` and the `aliases` also matched
  def suggestions
    {
      'coins' => coins,
      'country' => countries,
      'continent' => continents,
      'category' => categories,
      'is' => states
    }
  end

  private

  # In the order of the `merchant_states` translations.
  def states
    I18n.t('merchant_states').map do |state, label|
      { value: state.to_s, label: label }
    end
  end

  def coins
    MerchantSearchQuery::COIN_ALIASES.map do |coin, aliases|
      { value: coin, label: coin.capitalize, aliases: aliases }
    end
  end

  def countries
    countries = Merchant.available_countries.map do |code|
      country = CountryPresenter.new(code)

      # Kosovo, added by `config/initializers/country_select.rb`, can have
      # no name.
      { value: code, label: country.name || code, flag: country.flag }
    end

    sorted_by_label(countries)
  end

  def continents
    continents = I18n.t('continents').map do |code, name|
      { value: code.to_s, label: name }
    end

    sorted_by_label(continents)
  end

  def categories
    keys = Merchant.available.where.not(category: [nil, '']).distinct.pluck(:category)

    categories = keys.map do |key|
      { value: key, label: MerchantDecorator.friendly_category(key) }
    end

    sorted_by_label(categories)
  end

  # Accented labels are sorted with their unaccented letter.
  def sorted_by_label(suggestions)
    suggestions.sort_by { I18n.transliterate(it[:label]).downcase }
  end
end
