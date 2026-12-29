class OverpassAPI
  include HTTParty

  # Raised when Overpass answers successfully without all the merchants. An
  # HTTParty error, so that the sync tries again.
  class IncompleteResponse < HTTParty::Error; end

  base_uri 'https://overpass-api.de'
  headers(
    'Accept' => 'application/json',
    'User-Agent' => Setting::BANK_EXIT_DEFAULT_USER_AGENT
  )

  default_timeout 360
  raise_on [429, '5[0-9]*']

  # API call that returns the merchants accepting every supported coin.
  # Ways come with their `center`, so their nodes are not needed.
  #
  # @raise [IncompleteResponse]
  def fetch_merchants
    response = self.class.get(
      '/api/interpreter',
      query: {
        data: <<-OVERPASSQL
        [out:json][timeout:360];
        (
          // Nodes
          node["currency:XBT"="yes"];
          node["payment:lightning"="yes"];
          node["payment:lightning:requires_companion_app"="yes"];
          node["payment:lightning_contactless"="yes"];
          node["currency:XMR"="yes"];
          node["currency:XG1"="yes"];
          node["currency:June"="yes"];
          node["payment:silver"="yes"];
          node["payment:gold"="yes"];

          // Ways
          way["currency:XBT"="yes"];
          way["payment:lightning"="yes"];
          way["payment:lightning:requires_companion_app"="yes"];
          way["payment:lightning_contactless"="yes"];
          way["currency:XMR"="yes"];
          way["currency:XG1"="yes"];
          way["currency:June"="yes"];
          way["payment:silver"="yes"];
          way["payment:gold"="yes"];
        );

        out center;
        OVERPASSQL
      }
    )

    ensure_complete!(response)
    response
  end

  private

  # A query out of time or memory still answers `200`, with the error in the
  # `remark` and only a part of the elements.
  def ensure_complete!(response)
    remark = response['remark']
    raise IncompleteResponse, "Overpass error: #{remark}" if remark.present?
    raise IncompleteResponse, 'Overpass returned no merchant' if response['elements'].blank?
  end
end
