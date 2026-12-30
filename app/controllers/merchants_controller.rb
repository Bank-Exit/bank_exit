class MerchantsController < PublicController
  FAQ_IDENTIFIERS = %w[
    remove_from_map merchants_reliability geolocation kyc_definition lightning_companion_app
  ].freeze

  before_action :set_merchant, only: :show
  before_action :redirect_legacy_merchant_identifier, only: :show

  add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
  add_breadcrumb proc { I18n.t('application.header.map') }, :map_referer_path

  # @route GET /fr/merchants {locale: "fr"} (merchants_fr)
  # @route GET /es/merchants {locale: "es"} (merchants_es)
  # @route GET /de/merchants {locale: "de"} (merchants_de)
  # @route GET /it/merchants {locale: "it"} (merchants_it)
  # @route GET /en/merchants {locale: "en"} (merchants_en)
  # @route GET /merchants
  def index; end

  # @route GET /fr/merchants/:id {locale: "fr"} (merchant_fr)
  # @route GET /es/merchants/:id {locale: "es"} (merchant_es)
  # @route GET /de/merchants/:id {locale: "de"} (merchant_de)
  # @route GET /it/merchants/:id {locale: "it"} (merchant_it)
  # @route GET /en/merchants/:id {locale: "en"} (merchant_en)
  # @route GET /merchants/:id
  def show
    @faqs = FAQ.find_all(FAQ_IDENTIFIERS)

    add_breadcrumb @merchant.name

    set_meta_tags title: @merchant.name,
                  description: @merchant.meta_description
    add_seo_merchant_urls

    return unless @merchant.banner.attached?

    set_meta_tags helpers.share_image_tags(rails_blob_url(@merchant.banner))
  end

  private

  def set_merchant
    @merchant = Merchant.find_by_param!(params.expect(:id)).decorate

    if @merchant.deleted? && !debug_mode?
      flash[:alert] = t('.alert')
      redirect_to maps_path, status: :found
    end
  rescue ActiveRecord::RecordNotFound
    # Indicates to search engines that some already referenced
    # merchants URLs have been removed by using a permanent
    # redirection to the map page.
    redirect_to maps_path, status: :moved_permanently
  end

  # Ways can share their numeric identifier with nodes. Redirects to the
  # canonical URL (301) when the identifier or the slug doesn't match the
  # current locale, so search engines index a single URL per locale. This
  # covers: missing slug, wrong slug, old slug, and slug from another locale.
  def redirect_legacy_merchant_identifier
    requested_identifier, requested_slug = params.expect(:id).split('-', 2)

    return if requested_identifier == @merchant.public_identifier &&
              requested_slug.to_s == @merchant.slug

    redirect_to merchant_path(@merchant, params: request.query_parameters), status: :moved_permanently
  end

  def add_seo_merchant_urls
    urls = helpers.alternate_urls do |locale|
      I18n.with_locale(locale) { merchant_url(@merchant, locale: locale) }
    end
    canonical = urls[I18n.locale]

    set_meta_tags canonical: canonical,
                  alternate: urls,
                  og: { url: canonical },
                  twitter: { url: canonical }
  end

  def debug_mode?
    params[:debug] == 'true' &&
      allowed_to?(:debug?, @merchant, with: Admin::MerchantPolicy)
  end
end
