# NOTE: Kosovo does not have an ISO 3166-1 alpha-2 code yet and as such
# is not included in the "countries" gem.
ISO3166::Data.register(
  alpha2: 'XK',
  alpha3: 'XKX',
  name: 'Kosovo',
  currency: 'EUR',
  translations: {
    'en' => 'Kosovo'
  }
)

# NOTE: country_select (11.0.0) merges all the form builder options into the
# HTML options, so `skip_default_ids` and `allow_method_names_outside_object`
# end up as attributes of the `<select>`. Use the HTML options of the builder,
# like the `select` helpers of Rails do. Remove once fixed upstream.
module CountrySelectDefaultHTMLOptions
  def country_select(method, options = {}, html_options = {})
    raise ArgumentError, 'Invalid syntax for country_select method. options must be a hash' unless options.is_a?(Hash)

    @template.country_select(@object_name, method, objectify_options(options),
                             @default_html_options.merge(html_options))
  end
end

ActionView::Helpers::FormBuilder.prepend(CountrySelectDefaultHTMLOptions)

CountrySelect::FORMATS[:with_flag] = lambda do |country|
  label = country.translations&.send(:[], I18n.locale.to_s) || country.common_name || country.iso_short_name

  "#{country.emoji_flag} #{label}"
end
