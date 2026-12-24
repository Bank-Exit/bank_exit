# Schema.org data of the merchants and the directories.
module SchemaDotOrgPlacesHelper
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

  private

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
end
