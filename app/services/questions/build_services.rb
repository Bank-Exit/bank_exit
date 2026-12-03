module Questions
  class BuildServices < ApplicationService
    BEGINNER_SERVICES = %i[debank privacy anonymous inflation messaging social_network help accounting].freeze
    INTERMEDIATE_SERVICES = %i[buy_btc buy_xmr convert spend kitty accounting].freeze
    EXPERT_SERVICES = %i[buy_no_kyc node tor_ipfs].freeze

    SERVICES_BY_LEVEL = {
      zero_knowledge: BEGINNER_SERVICES,
      beginner: BEGINNER_SERVICES,
      intermediate: INTERMEDIATE_SERVICES,
      expert: EXPERT_SERVICES
    }.freeze

    attr_reader :level

    def initialize(level)
      @level = level&.to_sym
    end

    # @return [Array<Array(String, Symbol)>] label and value of each service
    def call
      SERVICES_BY_LEVEL.fetch(level, []).map do |service|
        [I18n.t(service, scope: %i[questions fetch_services]), service]
      end
    end
  end
end
