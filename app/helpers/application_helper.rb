module ApplicationHelper
  FLASH_CLASSES = {
    'notice' => 'alert-success',
    'info' => 'alert-info',
    'warning' => 'alert-warning',
    'alert' => 'alert-error'
  }.freeze
  FLASH_FALLBACK_CLASS = FLASH_CLASSES['alert']

  def render_turbo_stream_flash_messages
    turbo_stream.prepend 'flashes', partial: 'flashes'
  end

  # Alert CSS class of a flash message, by flash type. Unknown types are
  # displayed as errors.
  #
  # @return [String]
  def flash_classes(flash_type)
    FLASH_CLASSES.fetch(flash_type.to_s, FLASH_FALLBACK_CLASS)
  end

  # Number of the hero banner of the home page, see `utils/banners.css`.
  #
  # @return [Integer]
  def random_hero_banner
    rand(1..5)
  end

  def icon_for_category(category)
    MerchantIcon.call(category)
  end

  def select_options_for(klass, enum_name)
    enum = klass.public_send(enum_name)
    enum.keys.map { |k| [klass.human_enum_name(enum_name, k), k] }
  end

  def human_count(record_class, count)
    safe_join([tag.strong(number_with_delimiter(count)), record_class.model_name.human(count: count)], ' ')
  end

  def map_referer_path
    session[:map_referer_url].presence || maps_path
  end

  def logo_by_locale
    "pwa/icon-#{logo_locale}-512x512.webp"
  end

  # @return [String] "fr" or "en", the languages of the logo
  def logo_locale(locale = I18n.locale)
    locale.to_sym == :fr ? 'fr' : 'en'
  end

  def emoji_by_locale(locale)
    ISO3166::Country[country_by_locale(locale)]&.emoji_flag
  end

  # English has no country of its own: the United Kingdom is used.
  #
  # @return [String] e.g. "FR" for `:fr`, "GB" for `:en`
  def country_by_locale(locale)
    country = locale.to_s.upcase

    country == 'EN' ? 'GB' : country
  end

  def display_url(value)
    value = value.to_s
    return nil unless value.valid_encoding?

    value.split('?').first
         .delete_prefix('https://')
         .delete_prefix('http://')
         .delete_prefix('www.')
         .delete_suffix('/')
  end

  # External link on a single line: a long label is cut before the icon of the
  # external links, and shown in full on hover.
  def truncated_external_link_to(label, url)
    link_to url,
            title: label,
            target: :_blank,
            rel: 'noopener',
            class: 'flex w-fit max-w-full items-center after:shrink-0' do
      tag.span(label, class: 'truncate')
    end
  end

  def locales_select_helper
    I18n.available_locales.map do |locale|
      [
        "#{emoji_by_locale(locale)} #{Rails.configuration.i18n_human_languages[locale]}",
        locale
      ]
    end
  end

  # URL of the current page in another locale, for the language switcher.
  #
  # On a merchant or directory page, the URL holds a slug computed from the
  # localized name: it must be regenerated in the target locale, not reused
  # as-is. Other pages have locale-independent URL parameters.
  #
  # @param locale [Symbol, String] target locale
  # @return [String]
  def language_switcher_url(locale)
    case params[:controller]
    when 'merchants'
      return url_for(locale: locale.to_s, params: request.query_parameters) unless params[:action] == 'show'

      merchant = controller.instance_variable_get(:@merchant)
      I18n.with_locale(locale) { merchant_path(merchant, locale: locale.to_s, params: request.query_parameters) }
    when 'directories'
      return url_for(locale: locale.to_s, params: request.query_parameters) unless params[:action] == 'show'

      directory = controller.instance_variable_get(:@directory)
      I18n.with_locale(locale) { directory_path(directory, locale: locale.to_s, params: request.query_parameters) }
    else
      url_for(locale: locale.to_s, params: request.query_parameters)
    end
  end

  # Rails' built-in `video_tag` helper does not support a `track` option for adding subtitles or captions.
  # This helper manually builds the <track> tags and appends them inside the generated <video> element.
  def video_with_tracks_tag(source, tracks = [], **)
    sources_html = Array(source).map do |src|
      tag.source(src: asset_path(src), type: "video/#{File.extname(src).delete('.')}")
    end

    tracks_html = tracks.map do |track|
      tag.track(
        **track,
        src: video_path("tracks/#{track[:src]}"),
        kind: :subtitles,
        label: Rails.configuration.i18n_human_languages[track[:srclang]]
      )
    end

    inner_html = safe_join(sources_html + tracks_html)

    tag.video(inner_html, **)
  end

  def i18n_resource_name
    model_class = controller_path.classify.demodulize.singularize.constantize

    model_class.model_name.human(count: 2).capitalize
  end

  def video_embed(video)
    tag.figure do
      iframe = tag.iframe(
        nil,
        src: video[:url],
        class: 'rounded-box mx-auto w-full h-72 lg:w-3/4 lg:h-137.5 print:hidden',
        title: 'Video iframe'
      )

      caption = tag.figcaption(class: 'text-center') do
        safe_join([
          tag.span(video[:title], class: 'italic'),
          (tag.span(l(video[:created_at].to_date), class: 'badge badge-primary badge-sm ml-1') if video[:created_at]),
          tag.br,
          link_to(video[:url], video[:url], target: '_blank', rel: 'noopener', class: 'link link-primary')
        ].compact)
      end

      safe_join([iframe, caption])
    end
  end
end
