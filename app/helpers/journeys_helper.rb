module JourneysHelper
  # Anchor of the section targeted by a link. The anchors are keyed by the
  # locales having their own template of the article: the other locales
  # render the template of the default locale, like Action View does when
  # it looks for a localized template. A missing key gives no anchor, and
  # the browser simply does not scroll.
  #
  # @param link [Hash] a link of the structure built by {JourneyPresenter}
  # @return [String, nil]
  def journey_anchor(link)
    anchors = link[:anchors]
    return if anchors.blank?

    anchors[I18n.locale] || anchors[I18n.default_locale]
  end

  # @param link [Hash] a link of the structure built by {JourneyPresenter}
  # @return [String] the URL of the link, with the anchor of its section
  def journey_link_url(link)
    if link[:route]
      public_send(link[:route])
    else
      polymorphic_path(link[:record], anchor: journey_anchor(link))
    end
  end

  # @param link [Hash] a link of the structure built by {JourneyPresenter}
  # @return [String] the text of the link: the title of the article, or the
  #   translated hint of a route
  def journey_link_title(link)
    if link[:route]
      t("journeys.show.hints.#{link[:hint]}")
    else
      link[:record].title
    end
  end

  # Icon shown by a link whose article has no logo.
  #
  # @param link [Hash] a link of the structure built by {JourneyPresenter}
  # @return [String] the name of a Lucide icon
  def journey_link_icon(link)
    return link[:icon] || 'map-pin' if link[:route]

    {
      'tutorial' => 'graduation-cap',
      'blog' => 'newspaper',
      'project' => 'sparkles'
    }.fetch(link[:record].model_name.singular, 'circle-help')
  end

  # CSS class of the badge illustrating the coin of a link.
  #
  # @param coin [String] the identifier of the coin
  # @return [String] a daisyUI badge class
  def journey_coin_badge_class(coin)
    {
      'bitcoin' => 'badge-bitcoin',
      'monero' => 'badge-monero'
    }.fetch(coin)
  end
end
