module SEOHelper
  ORGANIZATION_NAME = 'Collectif Sortie de Banque'.freeze

  # Search engines cut the longer descriptions in their results.
  META_DESCRIPTION_LENGTH = 150

  def seo_meta_tags(pagy)
    page = indexed_page(pagy)
    canonical = canonical_url(page)

    display_meta_tags(
      site: site_for_page,
      title: title_for_page,
      description: description_for_page,
      reverse: true,
      charset: 'utf-8',
      lang: I18n.locale,
      alternate: alternate_urls { |locale| url_for(locale: locale, page: page, only_path: false) },
      canonical: canonical,
      prev: pagy&.page_url(:previous, absolute: true),
      next: pagy&.page_url(:next, absolute: true),
      manifest: pwa_manifest_path(format: :json),
      og: {
        type: 'website',
        title: :title,
        site_name: :site,
        description: :description,
        image: { _: default_image_url, width: 1920, height: 1080 },
        url: canonical
      },
      twitter: {
        card: 'summary_large_image',
        site: '@SortieDeBanque',
        title: :title,
        description: :description,
        image: default_image_url,
        url: canonical
      },
      icon: [
        { href: image_url("pwa/icon-#{logo_locale}-192x192.png"), type: 'image/png' },
        { href: apple_touch_icon_path, rel: 'apple-touch-icon', sizes: '180x180', type: 'image/png' }
      ],
      viewport: 'width=device-width,initial-scale=1',
      'turbo-cache-control': 'no-preview',
      'turbo-prefetch': 'false',
      'mobile-web-app-capable': 'yes'
    )
  end

  # For a page whose filters or pagination push their URL to the history
  # without a Turbo visit: its snapshot would be cached under the URL of an
  # older entry, and shown when going back to it. To call before the layout,
  # from the view.
  #
  # @return [nil] nothing to output
  def exempt_page_from_turbo_cache
    set_meta_tags 'turbo-cache-control': 'no-cache'
    nil
  end

  # Meta tags replacing the default sharing image of a page on the social
  # networks, to give to `set_meta_tags`.
  #
  # @param url [String]
  # @param card [String] X card, `summary` for a square image
  # @return [Hash]
  def share_image_tags(url, card: 'summary_large_image')
    { og: { image: url },
      twitter: { card: card, image: url } }
  end

  # URLs of a page in each locale. The one of the default locale is also used
  # as `x-default`, for the visitors whose language is not available.
  #
  # @yieldparam locale [String]
  # @yieldreturn [String, nil] URL of the page in this locale, nil to skip it
  # @return [Hash{Symbol => String}]
  def alternate_urls
    urls = I18n.available_locales.index_with { |locale| yield locale.to_s }

    urls.merge('x-default': urls[I18n.default_locale])
  end

  private

  def site_for_page
    [
      ('[Admin]' if controller_path.include?('admin/')),
      I18n.t('seo.default.title')
    ].join(' ')
  end

  def title_for_page
    content_for(:title) ||
      t('title', scope: seo_scope, default: default_title)
  end

  def description_for_page
    desc = t('description', scope: seo_scope, default: '')

    return desc.truncate(META_DESCRIPTION_LENGTH) unless desc.empty?

    desc_html = t('description_html', scope: seo_scope, default: '')

    if desc_html.present?
      strip_tags(desc_html).truncate(META_DESCRIPTION_LENGTH)
    else
      default_description.truncate(META_DESCRIPTION_LENGTH)
    end
  end

  def default_title
    t('seo.default.title')
  end

  def default_description
    t('seo.default.description')
  end

  # Sharing image of the pages without their own one, see `#share_image_tags`.
  def default_image_url
    image_url("/pwa/screenshot-wide-#{I18n.locale}.jpg")
  end

  # Opaque icon: iOS fills the transparent areas in black.
  def apple_touch_icon_path
    image_path("pwa/apple-touch-icon-#{logo_locale}.png")
  end

  # Page kept in the canonical URL: Google indexes each page of a list on its
  # own, so the page 2 must not point to the first one.
  #
  # @param pagy [Pagy, nil]
  # @return [Integer, nil] nil for the first page, whose URL has no page
  def indexed_page(pagy)
    return if pagy.nil? || pagy.page == 1

    pagy.page
  end

  # On the configured host when there is one, as the `Host` header of the
  # request can be forged. The other query parameters, such as the filters,
  # are left out.
  #
  # @param page [Integer, nil] see {#indexed_page}
  def canonical_url(page = nil)
    url_for(only_path: false, page: page)
  end

  def seo_scope
    [controller_path.split('/'), action_name].flatten
  end
end
