module Questions
  class BuildResponse < ApplicationService
    TUTORIAL_BY_SERVICE = {
      accounting: 'accounting',
      messaging: 'session-messaging',
      social_network: 'nostr-social-network',
      buy_no_kyc: 'bitcoin-nokyc',
      buy_btc: 'bitcoin-nokyc',
      buy_xmr: 'monero-nokyc',
      kitty: 'funding-monero',
      debank: 'crash-course',
      node: 'monero-node-easymonerod',
      anonymous: 'cakewallet-monero'
    }.freeze

    attr_reader :profile, :level, :service

    def initialize(profile, level, service)
      @profile = profile&.to_sym
      @level = level&.to_sym
      @service = service&.to_sym
    end

    # @return [Hash] `{ redirect: :root }` when an answer is missing,
    #   `{ tutorial: identifier }` when a tutorial covers the service,
    #   or an empty hash to render the results page.
    def call
      return { redirect: :root } unless valid?

      tutorial = TUTORIAL_BY_SERVICE[service]
      tutorial ? { tutorial: } : {}
    end

    private

    def valid?
      profile.present? && level.present? && service.present?
    end
  end
end
