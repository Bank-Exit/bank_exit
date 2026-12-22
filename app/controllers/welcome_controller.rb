class WelcomeController < PublicController
  include Statisticable

  # Number of merchants featured next to the map.
  MERCHANTS_SAMPLE_SIZE = 3

  before_action :resume_session
  before_action :set_statistics, only: :index

  # Fetched in the background by the service worker, not visited.
  skip_after_action :record_page_view, only: :offline

  # @route GET /fr {locale: "fr"} (root_fr)
  # @route GET /es {locale: "es"} (root_es)
  # @route GET /de {locale: "de"} (root_de)
  # @route GET /it {locale: "it"} (root_it)
  # @route GET /en {locale: "en"} (root_en)
  # @route GET / (root)
  def index
    @coins = Coin.all
    @profiles = Questions::BuildProfiles.call
    @levels = Questions::BuildLevels.call

    @projects = layout_projects.first(8)
    @bitcoin_tutorial = layout_tutorials.find(&:bitcoin_nokyc?)
    @monero_tutorial = layout_tutorials.find(&:monero_nokyc?)

    merchants_sample = Merchant.available.monero.in_france.no_kyc
                               .with_attached_logo.with_attached_banner
                               .order(Arel.sql('RANDOM()'))
                               .limit(MERCHANTS_SAMPLE_SIZE)
    @merchants_sample = MerchantDecorator.wrap(merchants_sample)
  end

  # TODO: Remove code once a new Rails version is released
  # @see https://github.com/rails/rails/pull/57184
  # @route GET /offline (pwa_offline)
  def offline
    render template: 'pwa/offline', layout: false
  end
end
