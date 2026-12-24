class DirectoriesController < PublicController
  include PageDisplayable

  FAQ_IDENTIFIERS = %w[map_vs_directory online_shops geolocation first_steps].freeze

  # Delivery zones of a proposal. Each one queries Nominatim.
  MAX_DELIVERY_ZONES = 20

  rate_limit_submissions with: :render_rate_limited_form

  # Each new position queries Nominatim, which allows about one request per
  # second. Also counts the filters and the pages changed around the position.
  rate_limit to: 30, within: 1.minute, only: :index, name: 'around_me', by: -> { hashed_ip },
             if: -> { request.headers['X-My-Position'].present? }

  before_action :set_directory, only: :show
  before_action :set_faqs, only: %i[index new show]

  helper_method :around_me?

  add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
  add_breadcrumb proc { Directory.model_name.human.capitalize }, :directories_referer_path

  # @route GET /fr/directory {locale: "fr"} (directories_fr)
  # @route GET /es/directory {locale: "es"} (directories_es)
  # @route GET /de/directory {locale: "de"} (directories_de)
  # @route GET /it/directory {locale: "it"} (directories_it)
  # @route GET /en/directory {locale: "en"} (directories_en)
  # @route GET /directory
  def index
    remember_url(:directories_referer_url, url_without_blank_params(request.url))
    remember_page_display(:directories_display, params[:display])

    directories_filter = Directories::Filter.new(**filter_params, **my_position)
    directories = directories_filter.call

    @around_my_position = directories_filter.around_me?
    @my_location = directories_filter.my_location if @around_my_position

    # Translations and logo are already loaded by `Directories::Filter`.
    # `preload` rather than `includes`: the filter uses `eager_load`, which
    # would turn every `includes` into an extra `JOIN`.
    directories = directories.preload(:enabled_coin_wallets, :enabled_delivery_zones, :enabled_contact_ways)
    directories = directories.preload(banner_attachment: :blob) if session[:directories_display] == 'grid'
    directories = directories.preload(:available_comments) if comments_enabled?

    @pagy, directories = pagy(:offset, directories.distinct)
    @directories = directories.decorated
    @directories_spotlight = Directory.enabled.spotlights
                                      .includes(:string_translations, logo_attachment: :blob)
                                      .decorated.shuffle

    respond_to do |format|
      format.html
      format.turbo_stream if filter_params.present? || params[:page].present?
    end
  end

  # @route GET /fr/directory/:id {locale: "fr"} (directory_fr)
  # @route GET /es/directory/:id {locale: "es"} (directory_es)
  # @route GET /de/directory/:id {locale: "de"} (directory_de)
  # @route GET /it/directory/:id {locale: "it"} (directory_it)
  # @route GET /en/directory/:id {locale: "en"} (directory_en)
  # @route GET /directory/:id
  def show
    add_breadcrumb @directory.name

    set_meta_tags title: @directory.name,
                  description: @directory.description

    return unless @directory.banner.attached?

    set_meta_tags helpers.share_image_tags(rails_blob_url(@directory.banner))
  end

  # @route GET /fr/directory/new {locale: "fr"} (new_directory_fr)
  # @route GET /es/directory/new {locale: "es"} (new_directory_es)
  # @route GET /de/directory/new {locale: "de"} (new_directory_de)
  # @route GET /it/directory/new {locale: "it"} (new_directory_it)
  # @route GET /en/directory/new {locale: "en"} (new_directory_en)
  # @route GET /directory/new
  def new
    add_breadcrumb t('.title')

    @directory = Directory.new(requested_by_user: true)
    @directory.build_address
  end

  # @route POST /fr/directory {locale: "fr"} (directories_fr)
  # @route POST /es/directory {locale: "es"} (directories_es)
  # @route POST /de/directory {locale: "de"} (directories_de)
  # @route POST /it/directory {locale: "it"} (directories_it)
  # @route POST /en/directory {locale: "en"} (directories_en)
  # @route POST /directory
  def create
    @directory = build_directory

    if spam?(@directory.nickname)
      redirect_to directories_path, notice: t('.notice')
    elsif too_many_delivery_zones?
      message = t('proposals.too_many_delivery_zones', count: MAX_DELIVERY_ZONES)
      @directory.errors.add(:base, message)

      render_form(status: :unprocessable_content)
    elsif @directory.save
      DirectoryMailer
        .with(
          directory_id: @directory.id,
          proposition_from: @directory.proposition_from
        )
        .send_new_directory
        .deliver_later

      redirect_to directories_path, notice: t('.notice')
    else
      render_form(status: :unprocessable_content)
    end
  end

  private

  def build_directory
    Directory.new(directory_params) do |directory|
      directory.requested_by_user = true
      directory.enabled = false
    end
  end

  # Checked before the validation, which geocodes each zone.
  def too_many_delivery_zones?
    @directory.delivery_zones.size > MAX_DELIVERY_ZONES
  end

  def render_rate_limited_form
    @directory = build_directory
    add_rate_limit_error(@directory)

    render_form(status: :too_many_requests)
  end

  def render_form(status:)
    add_breadcrumb t('directories.new.title')
    set_meta_tags title: t('directories.new.title')
    set_faqs

    @directory.build_address if @directory.address.blank?

    render :new, status: status
  end

  def set_directory
    @directory = Directory.enabled.find(params.expect(:id)).decorate
  end

  def directory_params
    params.expect(
      directory: [
        :name_en, :description_en,
        :logo, :banner, :category,
        :proposition_from, :nickname,
        {
          address_attributes: %i[id label],
          coin_wallets_attributes: [%i[
            id coin public_address _destroy
          ]],
          delivery_zones_attributes: [%i[
            id mode value _destroy
          ]],
          contact_ways_attributes: [%i[
            id role value _destroy
          ]],
          weblinks_attributes: [%i[
            id url title _destroy
          ]]
        }
      ]
    )
  end

  def filter_params
    @filter_params ||= params.permit([
                                       :around_me, :query, :category, :city, :postcode,
                                       :department, :region, :country,
                                       :continent, :world, :display,
                                       { coins: [] }
                                     ])
  end

  def around_me?
    filter_params[:around_me] == '1'
  end

  # Sent in a header by `directories_controller.js`: in the URL, the position
  # would reach the logs of the proxies and of the application.
  #
  # @return [Hash{Symbol => String, nil}] latitude and longitude
  def my_position
    latitude, longitude = request.headers['X-My-Position'].to_s.split(',', 2)

    { latitude:, longitude: }
  end

  def set_faqs
    @faqs = FAQ.find_all(FAQ_IDENTIFIERS)
  end
end
