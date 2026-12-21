module Merchants
  class OSMConverter < ApplicationService
    SOCIAL_NETWORKS = %i[
      facebook twitter instagram youtube tiktok
      telegram matrix jabber linkedin tripadvisor
      odysee crowdbunker francelibretv nostr
    ].freeze

    # Coin of the proposal => its OpenStreetMap key.
    COIN_KEYS = {
      'bitcoin' => 'currency:XBT',
      'monero' => 'currency:XMR',
      'june' => 'currency:XG1',
      'lightning' => 'payment:lightning',
      'contact_less' => 'payment:lightning_contactless',
      'silver' => 'payment:silver',
      'gold' => 'payment:gold'
    }.freeze

    attr_reader :merchant_proposal

    def initialize(merchant_proposal)
      @merchant_proposal = merchant_proposal
      @data = []
    end

    delegate :name, :description,
             :other_category,
             :other_category_selected?,
             :street, :postcode, :city, :country,
             :email, :phone, :website, :opening_hours,
             :coins, :ask_kyc, :latitude, :longitude,
             :delivery, :delivery_zone, :last_survey_on,
             to: :merchant_proposal

    def call
      set_main_properties_keys
      set_main_contact_keys
      set_address_and_location_keys
      set_coins_keys
      set_social_contact_keys
      set_other_keys
      set_source_key

      transform_to_key_equal_value
    end

    private

    def set_main_properties_keys
      @data << ['name', name]
      @data << ['category', category]
      @data << ['description', description&.squish]
    end

    def set_address_and_location_keys
      @data << ['addr:street', street]
      @data << ['addr:postcode', postcode]
      @data << ['addr:city', city]
      @data << ['addr:country', country]
    end

    def set_main_contact_keys
      @data << ['email', email]
      @data << ['phone', phone]
      @data << ['website', website]
    end

    def set_social_contact_keys
      SOCIAL_NETWORKS.each do |social|
        value = merchant_proposal.public_send("contact_#{social}")

        @data << ["contact:#{social}", SocialUrlPrefixer.call(social, value)]
      end
    end

    def set_coins_keys
      @data << ['payment:onchain', 'yes'] if coins.intersect?(%w[bitcoin monero june])

      COIN_KEYS.each do |coin, key|
        @data << [key, 'yes'] if coin.in?(coins)
      end

      return if ask_kyc.nil?

      @data << ['payment:kyc', ask_kyc ? 'yes' : 'no']
    end

    def set_source_key
      @data << ['source', '<insert Github issue URL here>']
    end

    def set_other_keys
      if delivery
        @data << %w[delivery yes]
        @data << ['delivery:zone', delivery_zone]
      end

      @data << ['opening_hours', opening_hours]
      @data << ['survey:date', last_survey_on]
    end

    # Blank values are left out.
    def transform_to_key_equal_value
      lines = @data.filter_map { |key, value| "#{key}=#{value}" if value.present? }

      lines.join("\n")
    end

    def category
      return other_category if other_category_selected?

      I18n.t(
        merchant_proposal.category,
        scope: 'categories',
        default: merchant_proposal.category
      )
    end
  end
end
