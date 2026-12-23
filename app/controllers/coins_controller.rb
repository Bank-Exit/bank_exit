class CoinsController < PublicController
  before_action :set_coin, :set_neighbors
  turbo_stream_only :show

  # @route GET /fr/coins/:id {locale: "fr"} (coin_fr)
  # @route GET /es/coins/:id {locale: "es"} (coin_es)
  # @route GET /de/coins/:id {locale: "de"} (coin_de)
  # @route GET /it/coins/:id {locale: "it"} (coin_it)
  # @route GET /en/coins/:id {locale: "en"} (coin_en)
  # @route GET /coins/:id
  def show; end

  private

  def identifier
    params[:id].presence || 'bitcoin'
  end

  def set_coin
    @coin = Coin.find(identifier)
  end

  # The arrows of the modal loop over the coins of the page which opened it,
  # e.g. those of a merchant, given by `among`. By default, over all of them.
  def set_neighbors
    @among = params.permit(among: [])[:among]
    coins = @among ? Coin.find_all(@among) : Coin.all
    index = coins.index { it.identifier == @coin.identifier }

    return if index.nil? || coins.one?

    @previous_coin = coins[index - 1]
    @next_coin = coins[(index + 1) % coins.size]
  end
end
