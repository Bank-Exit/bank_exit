# Summaries only: the readers open the page for the content, whose embedded
# videos and relative links would not survive in a feed.
index_url = url_for(action: :index, format: nil, only_path: false)
title = t("application.header.#{controller_name}")

# Media RSS: Atom has no image for an entry, the readers show this thumbnail.
media_namespace = 'http://search.yahoo.com/mrss/'

atom_feed(language: I18n.locale, root_url: index_url, 'xmlns:media': media_namespace) do |feed|
  feed.title "#{title} | #{SEOHelper::ORGANIZATION_NAME}"
  feed.icon image_url("pwa/icon-#{logo_locale}-192x192.png")
  feed.logo image_url("#{controller_name}/collage.jpg")
  feed.updated @articles.first.created_at.in_time_zone if @articles.any?

  @articles.each do |article|
    url = polymorphic_url(article)
    date = article.created_at.in_time_zone

    feed.entry(article, id: url, url: url, published: date, updated: date) do |entry|
      entry.title article.title
      entry.summary article.overview if article.overview.present?

      # Same image as the one shared on the social networks.
      entry.tag!('media:thumbnail', url: image_url(article.share_image)) if article.logo?

      entry.author do |author|
        author.name article.author.presence || SEOHelper::ORGANIZATION_NAME
      end
    end
  end
end
