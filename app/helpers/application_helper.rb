module ApplicationHelper
  FLASH_CLASSES = {
    'notice' => { alert: 'alert-success', button: 'btn-success' },
    'info' => { alert: 'alert-info', button: 'btn-info' },
    'warning' => { alert: 'alert-warning', button: 'btn-warning' }
  }.freeze
  FLASH_ERROR_CLASSES = { alert: 'alert-error', button: 'btn-error' }.freeze

  def render_turbo_stream_flash_messages
    turbo_stream.prepend 'flashes', partial: 'flashes'
  end

  # CSS classes of a flash message, by flash type. Unknown types,
  # such as `alert`, are displayed as errors.
  #
  # @return [Hash{Symbol => String}] the `:alert` and `:button` classes
  def flash_classes(flash_type)
    FLASH_CLASSES.fetch(flash_type.to_s, FLASH_ERROR_CLASSES)
  end

  def random_bg_hero_banner
    "bg-banner-#{rand(1..5)}"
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
    "pwa/icon-#{logo_locale}-512x512.png"
  end

  # @return [String] "fr" or "en", the languages of the logo
  def logo_locale(locale = I18n.locale)
    locale.to_sym == :fr ? 'fr' : 'en'
  end

  # Find the corresponding flag associated to a
  # language code. Tweak the country if the language
  # is not linked to a flag directly.
  def emoji_by_locale(locale)
    locale = locale.to_s.upcase
    country = { 'EN' => 'GB' }.fetch(locale, locale)

    ISO3166::Country[country]&.emoji_flag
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

  def locales_select_helper
    I18n.available_locales.map do |locale|
      [
        "#{emoji_by_locale(locale)} #{Rails.configuration.i18n_human_languages[locale]}",
        locale
      ]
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
