json.data do
  json.merchants do
    json.totals do
      json.bitcoin @coins_statistics[:bitcoin_world]
      json.monero @coins_statistics[:monero_world]
      json.june @coins_statistics[:june_world]
    end

    json.new do
      json.today @merchants_statistics[:today]
      json.yesterday @merchants_statistics[:yesterday]
    end

    json.last_update @last_checked_at

    json.categories do
      json.top @categories_statistics[:podium_categories]
    end

    json.by_countries do
      json.monero @countries_statistics[:monero_by_country]
      json.june @countries_statistics[:june_by_country]
    end
  end

  json.directories do
    json.total_count @directories_statistics[:enabled]
  end
end

json.links do
  json.self request.url
end
