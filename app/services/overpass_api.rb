class OverpassAPI
  include HTTParty

  base_uri 'https://overpass-api.de'
  headers(
    'Accept' => 'application/json',
    'User-Agent' => Setting::BANK_EXIT_DEFAULT_USER_AGENT
  )

  default_timeout 360
  raise_on [429, '5[0-9]*']

  # API call that returns XBT, lightning, XMR and XG1 results.
  # Ways come with their `center`, so their nodes are not needed.
  def fetch_merchants
    self.class.get(
      '/api/interpreter',
      query: {
        data: <<-OVERPASSQL
        [out:json][timeout:360];
        (
          // Nodes
          node["currency:XBT"="yes"];
          node["payment:lightning"="yes"];
          node["currency:XMR"="yes"];
          node["currency:XG1"="yes"];
          node["currency:June"="yes"];

          // Ways
          way["currency:XBT"="yes"];
          way["payment:lightning"="yes"];
          way["currency:XMR"="yes"];
          way["currency:XG1"="yes"];
          way["currency:June"="yes"];
        );

        out center;
        OVERPASSQL
      }
    )
  end
end
