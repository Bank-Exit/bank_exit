# One feed per set of filters: its id and the map it links to keep them.
filters = merchants_feed_params
feed_url = export_merchants_url(format: :atom, **filters)

atom_feed(language: I18n.locale, id: feed_url, url: feed_url, root_url: maps_url(**filters)) do |feed|
  feed.title "#{t('.title')} | #{SEOHelper::ORGANIZATION_NAME}"
  feed.icon image_url("pwa/icon-#{logo_locale}-192x192.png")
  feed.updated @merchants.first.created_at.in_time_zone if @merchants.any?

  @merchants.each do |merchant|
    url = merchant_url(merchant)
    date = merchant.created_at.in_time_zone

    feed.entry(merchant, id: url, url: url, published: date, updated: date) do |entry|
      entry.title merchant.name
      entry.summary merchant.meta_description

      entry.author do |author|
        author.name SEOHelper::ORGANIZATION_NAME
      end
    end
  end
end
