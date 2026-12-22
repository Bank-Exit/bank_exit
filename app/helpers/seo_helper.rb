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
        { href: image_url(logo_by_locale), type: 'image/png' },
        { href: apple_touch_icon_path, rel: 'apple-touch-icon', sizes: '180x180', type: 'image/png' }
      ],
      viewport: 'width=device-width,initial-scale=1',
      'turbo-cache-control': 'no-preview',
      'view-transition': 'same-origin',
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

  def schema_dot_org_organization
    {
      '@context': 'https://schema.org',
      '@type': 'Organization',
      name: ORGANIZATION_NAME,
      url: root_url,
      logo: asset_url(logo_by_locale),
      founder: {
        '@type': 'Person',
        name: 'Pierre'
      },
      foundingDate: Date.new(2022, 1, 1),
      sameAs: [
        'https://x.com/SortieDeBanque',
        'https://x.com/Bank_Exit',
        'https://www.youtube.com/@sortiedebanque',
        'https://t.me/SortieDeBanque',
        'https://odysee.com/@SortieDeBanque:c',
        'https://www.instagram.com/sortiedebanque/',
        'https://www.tiktok.com/@sortiedebanque',
        'https://facebook.com/sortiedebanque'
      ]
    }
  end

  # @param article [ArticleDecorator] blog, project or tutorial
  def schema_dot_org_breadcrumb_article(article)
    index = article.object.class

    schema_dot_org_breadcrumb(
      [I18n.t('application.header.home'), root_url],
      [I18n.t("application.header.#{index.model_name.route_key}"), polymorphic_url(index)],
      [article.title, polymorphic_url(article)]
    )
  end

  # @param items [Array<(String, String)>] name and URL of each item
  def schema_dot_org_breadcrumb(*items)
    {
      '@context': 'https://schema.org',
      '@type': 'BreadcrumbList',
      itemListElement: items.map.with_index(1) do |(name, url), position|
        {
          '@type': 'ListItem',
          position: position,
          item: { name: name, url: url }
        }
      end
    }
  end

  # @param merchants [Array<MerchantDecorator>] merchants of the current page
  def schema_dot_org_merchants_list(merchants)
    {
      '@context': 'https://schema.org',
      '@type': 'ItemList',
      itemListElement: merchants.map.with_index(1) do |merchant, position|
        {
          '@type': 'ListItem',
          position: position,
          name: merchant.name,
          url: merchant_url(merchant)
        }
      end
    }
  end

  def schema_dot_org_blog(blog)
    schema_dot_org_article(blog, type: 'BlogPosting')
  end

  def schema_dot_org_tutorial(tutorial)
    json = schema_dot_org_article(tutorial, type: 'TechArticle')
    json[:license] = license_url
    json[:proficiencyLevel] = tutorial.level

    json
  end

  def schema_dot_org_project(project)
    json = schema_dot_org_article(project, type: 'TechArticle')
    json[:license] = license_url

    json
  end

  def schema_dot_org_merchant(merchant)
    json = {
      '@context': 'https://schema.org',
      '@type': FindSchemaOrgType.call(merchant.category),
      name: merchant.name,
      paymentAccepted: 'Cryptocurrency',
      currenciesAccepted: merchant.ticker_coins.join(', ')
    }

    json.merge!(schema_dot_org_merchant_contacts(merchant))
    json[:description] = merchant.description if merchant.description?

    json[:logo] = image_url(url_for(merchant.logo)) if merchant.logo.attached?
    json[:photo] = image_url(url_for(merchant.banner)) if merchant.banner.attached?

    json[:sameAs] = merchant.all_links if merchant.all_links.any?

    json[:openingHours] = merchant.opening_hours if merchant.opening_hours.present?

    json[:geo] = {
      '@type': 'GeoCoordinates',
      latitude: merchant.latitude,
      longitude: merchant.longitude
    }

    json[:address] = schema_dot_org_merchant_address(merchant) if merchant.address?

    comments = comments_enabled? ? merchant.available_comments.to_a : []

    if comments.any?
      json[:aggregateRating] = schema_dot_org_rating(
        merchant.average_rating, type: 'AggregateRating', reviewCount: comments.size
      )
      json[:review] = comments.map { schema_dot_org_review(it) }
    end

    json
  end

  def schema_dot_org_directory(directory)
    json = {
      '@context': 'https://schema.org',
      '@type': FindSchemaOrgType.call(directory.category),
      name: directory.name
    }

    json[:description] = directory.description if directory.description.present?

    tickers = directory.enabled_coin_wallets.filter_map { MerchantDecorator::TICKERS[it.coin.to_sym] }
    if tickers.any?
      json[:paymentAccepted] = 'Cryptocurrency'
      json[:currenciesAccepted] = tickers.uniq.join(', ')
    end

    json.merge!(schema_dot_org_contacts(directory.enabled_contact_ways))

    json[:logo] = image_url(url_for(directory.logo)) if directory.logo.attached?
    json[:photo] = image_url(url_for(directory.banner)) if directory.banner.attached?

    json[:address] = schema_dot_org_address(directory.address) if directory.address

    json
  end

  def schema_dot_org_faq(faqs)
    json = {
      '@context': 'https://schema.org',
      '@type': 'FAQPage',
      name: I18n.t('faqs.show.title'),
      mainEntity: []
    }

    faqs.each do |faq|
      text = []
      faq.content.each do |paragraph|
        answer = paragraph['answer']
        if answer.is_a?(String)
          text << answer
        elsif answer.is_a?(Array)
          text << answer.join(' ')
        end
      end

      json[:mainEntity] << {
        '@type': 'Question',
        name: faq.question,
        acceptedAnswer: {
          '@type': 'Answer',
          text: parsed_faq_answer(text.join(' '), only_path: false)
        }
      }
    end

    json
  end

  # @param glossaries [Array<Glossary>]
  def schema_dot_org_glossary(glossaries)
    {
      '@context': 'https://schema.org',
      '@type': 'DefinedTermSet',
      name: I18n.t('glossaries.show.title'),
      description: I18n.t('glossaries.show.description'),
      url: glossaries_url,
      inLanguage: I18n.locale,
      hasDefinedTerm: glossaries.map { schema_dot_org_defined_term(it) }
    }
  end

  private

  # @param glossary [Glossary]
  def schema_dot_org_defined_term(glossary)
    json = {
      '@type': 'DefinedTerm',
      name: glossary.acronym,
      description: glossary.description.join(' '),
      url: glossaries_url(anchor: glossary.acronym)
    }

    json[:alternateName] = glossary.alternate_names if glossary.alternate_names.any?

    json
  end

  # Properties recommended by Google for the article rich results.
  #
  # @param article [ArticleDecorator] blog, project or tutorial
  def schema_dot_org_article(article, type:)
    json = {
      '@context': 'https://schema.org',
      '@type': type,
      headline: article.title,
      name: article.title,
      url: polymorphic_url(article),
      image: schema_dot_org_article_image(article),
      inLanguage: schema_dot_org_article_language(article),
      author: schema_dot_org_article_author(article),
      publisher: schema_dot_org_publisher
    }

    json[:datePublished] = article.created_at if article.created_at
    json[:description] = article.overview if article.overview
    json[:articleBody] = schema_dot_org_article_body(article)
    json[:video] = schema_dot_org_video(article) if article.video?

    json
  end

  # Google requires an image for the article rich results: the one of the site
  # stands in for an article whose images are not drawn yet.
  def schema_dot_org_article_image(article)
    return default_image_url unless article.share_image?

    image_url(article.share_image)
  end

  # An article not translated in the current locale displays the text of the
  # default one.
  def schema_dot_org_article_language(article)
    if I18n.locale.in?(article.translated_locales)
      I18n.locale
    else
      I18n.default_locale
    end
  end

  def schema_dot_org_publisher
    {
      '@type': 'Organization',
      name: ORGANIZATION_NAME,
      url: root_url,
      logo: { '@type': 'ImageObject', url: asset_url(logo_by_locale) }
    }
  end

  # The source code of the Mermaid diagrams is not part of the text read by
  # the visitors.
  def schema_dot_org_article_body(article)
    fragment = Nokogiri::HTML.fragment(article.render_template)
    fragment.css('.mermaid-container').each(&:remove)

    strip_tags(fragment.to_html)
  end

  # The email, phone and website are properties of their own: only the other
  # links, such as the social networks, are listed in `sameAs`.
  #
  # @param contact_ways [Array<ContactWay>]
  def schema_dot_org_contacts(contact_ways)
    json = {}

    email = contact_ways.find(&:email?)
    phone = contact_ways.find(&:phone?)
    website = contact_ways.find(&:website?)

    json[:email] = email.value if email
    json[:telephone] = phone.value if phone
    json[:url] = website.value if website

    links = contact_ways.reject(&:website?).map(&:value)
    links = links.grep(%r{\Ahttps?://})
    json[:sameAs] = links if links.any?

    json
  end

  # @param merchant [Merchant]
  def schema_dot_org_merchant_contacts(merchant)
    json = {}
    json[:email] = merchant.email if merchant.email?
    json[:url] = merchant.website if merchant.website?
    json[:telephone] = merchant.phone if merchant.phone?

    json
  end

  # @param merchant [Merchant]
  def schema_dot_org_merchant_address(merchant)
    json = { '@type': 'PostalAddress' }
    json[:streetAddress] = [merchant.house_number, merchant.street].compact_blank.join(' ') if merchant.street
    json[:postalCode] = merchant.postcode if merchant.postcode
    json[:addressLocality] = merchant.city if merchant.city
    json[:addressCountry] = merchant.country if merchant.country

    json
  end

  # @param address [Address]
  def schema_dot_org_address(address)
    street_address = [address.house_number, address.street].compact_blank.join(' ')

    json = { '@type': 'PostalAddress' }
    json[:streetAddress] = street_address if street_address.present?
    json[:postalCode] = address.postcode if address.postcode.present?
    json[:addressLocality] = address.city if address.city.present?
    json[:addressCountry] = address.country_code if address.country_code.present?

    json
  end

  # Most articles have no author: they are written by the collective.
  def schema_dot_org_article_author(article)
    if article.author.present?
      { '@type': 'Person', name: article.author }
    else
      { '@type': 'Organization', name: ORGANIZATION_NAME, url: root_url }
    end
  end

  # @param comment [Comment] an available comment
  def schema_dot_org_review(comment)
    {
      '@type': 'Review',
      author: {
        '@type': 'Person',
        name: comment.pseudonym.presence || t('unknown')
      },
      discussionUrl: polymorphic_url(comment.commentable),
      datePublished: comment.created_at.to_date,
      reviewBody: comment.content,
      reviewRating: schema_dot_org_rating(comment.rating)
    }
  end

  # The scale is the one of the form, not the extremes of the given ratings.
  def schema_dot_org_rating(value, type: 'Rating', **)
    {
      '@type': type,
      ratingValue: value,
      bestRating: Comment::RATINGS.max,
      worstRating: Comment::RATINGS.min,
      **
    }
  end

  def schema_dot_org_video(article)
    {
      '@type': 'VideoObject',
      name: article.video_title,
      embedUrl: article.video_url
    }
  end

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
