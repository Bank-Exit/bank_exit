class MerchantProposalsController < PublicController
  include GithubIssueReportable

  FAQ_IDENTIFIERS = %w[merchant_not_visible map_vs_directory kyc_definition kyc_risks].freeze

  rate_limit_submissions with: :render_rate_limited_form

  before_action :set_faqs, only: :new

  add_breadcrumb proc { I18n.t('application.header.home') }, :root_path
  add_breadcrumb proc { I18n.t('application.header.map') }, :map_referer_path

  # @route GET /fr/merchant_proposals {locale: "fr"} (merchant_proposals_fr)
  # @route GET /es/merchant_proposals {locale: "es"} (merchant_proposals_es)
  # @route GET /de/merchant_proposals {locale: "de"} (merchant_proposals_de)
  # @route GET /it/merchant_proposals {locale: "it"} (merchant_proposals_it)
  # @route GET /en/merchant_proposals {locale: "en"} (merchant_proposals_en)
  # @route GET /merchant_proposals
  def index
    redirect_to new_merchant_proposal_path
  end

  # @route GET /fr/merchant_proposals/new {locale: "fr"} (new_merchant_proposal_fr)
  # @route GET /es/merchant_proposals/new {locale: "es"} (new_merchant_proposal_es)
  # @route GET /de/merchant_proposals/new {locale: "de"} (new_merchant_proposal_de)
  # @route GET /it/merchant_proposals/new {locale: "it"} (new_merchant_proposal_it)
  # @route GET /en/merchant_proposals/new {locale: "en"} (new_merchant_proposal_en)
  # @route GET /merchant_proposals/new
  def new
    add_breadcrumb t('.title'), new_merchant_proposal_path

    @merchant_proposal = MerchantProposal.new
  end

  # @route POST /fr/merchant_proposals {locale: "fr"} (merchant_proposals_fr)
  # @route POST /es/merchant_proposals {locale: "es"} (merchant_proposals_es)
  # @route POST /de/merchant_proposals {locale: "de"} (merchant_proposals_de)
  # @route POST /it/merchant_proposals {locale: "it"} (merchant_proposals_it)
  # @route POST /en/merchant_proposals {locale: "en"} (merchant_proposals_en)
  # @route POST /merchant_proposals
  def create
    @merchant_proposal = MerchantProposal.new(merchant_proposal_params)

    if spam?(@merchant_proposal.nickname)
      redirect_to maps_path, notice: t('.notice')
    elsif @merchant_proposal.valid?
      open_github_issue(MerchantProposalIssue, @merchant_proposal)

      MerchantMailer
        .with(
          data: @merchant_proposal.to_osm,
          proposition_from: @merchant_proposal.proposition_from
        )
        .send_new_merchant
        .deliver_later

      redirect_to maps_path, notice: t('.notice')
    else
      render_form(status: :unprocessable_content)
    end
  end

  private

  def render_rate_limited_form
    @merchant_proposal = MerchantProposal.new(merchant_proposal_params)
    add_rate_limit_error(@merchant_proposal)

    render_form(status: :too_many_requests)
  end

  def render_form(status:)
    add_breadcrumb t('merchant_proposals.new.title'), new_merchant_proposal_path
    set_meta_tags title: t('merchant_proposals.new.title')
    set_faqs

    render :new, status: status
  end

  def github_issue_failed(error)
    Rails.logger.error { "[#{self.class}] #{error.message}" }
    redirect_to maps_path, alert: error.message
  end

  def merchant_proposal_params
    params.expect(merchant_proposal: [
                    :name, :category, :other_category,
                    :description,
                    :street, :postcode, :city, :country,
                    :latitude, :longitude,
                    :phone, :website, :email,
                    *MerchantProposal::CONTACT_ATTRIBUTES,
                    :delivery, :delivery_zone, :opening_hours,
                    :last_survey_on, :nickname, :ask_kyc,
                    :proposition_from,
                    { coins: [] }
                  ])
  end

  def set_faqs
    @faqs = FAQ.find_all(FAQ_IDENTIFIERS)
  end
end
