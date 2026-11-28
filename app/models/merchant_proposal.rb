class MerchantProposal
  include ActiveModel::Model
  include ActiveModel::Attributes
  include WithCaptcha

  ALLOWED_COINS = %i[
    bitcoin monero june lightning
    contact_less gold silver
  ].freeze

  CONTACT_ATTRIBUTES = %i[
    contact_facebook contact_twitter contact_telegram
    contact_signal contact_session contact_odysee
    contact_crowdbunker contact_francelibretv contact_tripadvisor
    contact_matrix contact_jabber contact_youtube
    contact_linkedin contact_instagram contact_tiktok
  ].freeze

  captcha :nickname

  attribute :name, :string
  attribute :description
  attribute :category, :string
  attribute :other_category, :string
  attribute :street, :string
  attribute :postcode, :string
  attribute :city, :string
  attribute :country, :string
  attribute :latitude, :string
  attribute :longitude, :string
  attribute :phone, :string
  attribute :email, :string
  attribute :website, :string
  attribute :opening_hours, :string

  attribute :delivery, :boolean, default: false
  attribute :delivery_zone, :string
  attribute :last_survey_on, :date
  attribute :proposition_from, :string

  attribute :coins, default: -> { [] }
  attribute :ask_kyc, :boolean

  CONTACT_ATTRIBUTES.each { attribute it, :string }

  validates :name, presence: true
  validates :street, presence: true
  validates :postcode, presence: true
  validates :city, presence: true
  validates :country, presence: true
  validates :category, presence: true, inclusion: { in: -> { I18n.t('categories').keys.push(:other).map(&:to_s) } }, allow_blank: false
  validates :other_category, presence: true, if: :other_category_selected?
  validates :description, presence: true
  validates :coins, presence: true, inclusion: { in: ALLOWED_COINS.map(&:to_s) }
  validates :proposition_from, allow_blank: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  def other_category_selected?
    category == 'other'
  end

  def decorate
    MerchantProposalDecorator.new(self)
  end

  def to_osm
    @to_osm ||= Merchants::OSMConverter.call(self)
  end
end
