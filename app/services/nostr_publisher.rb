class NostrPublisher < ApplicationService
  # Topic tags of the event => coins of the merchants adding them.
  COIN_TOPICS = [
    [%w[XBT Bitcoin], %w[bitcoin lightning lightning_contactless]],
    [%w[LightningNetwork], %w[lightning lightning_contactless]],
    [%w[XMR Monero], %w[monero]],
    [%w[XG1 June], %w[june]]
  ].freeze

  attr_reader :merchant_sync, :identifier

  def initialize(merchant_sync, identifier:, relays: [])
    @merchant_sync = merchant_sync
    @identifier = identifier
    @relays = relays

    @responses = Set.new
    @errors = []
  end

  def prepare
    validate!
  end

  def call
    return unless merchants_count.positive?
    return unless merchants.group_by(&:country).any?

    @nostr_event = merchant_sync.nostr_event || merchant_sync.create_nostr_event!(identifier: identifier)

    relays.each do |relay|
      client = Nostr::Client.new(
        private_key: private_key,
        relay: relay
      )

      # Built and signed once, before connecting, so that every relay
      # receives the same event, whose identifier matches the stored
      # `payload_event`. Signing only relies on the private key.
      @event ||= client.sign(build_event(client.public_key))

      client.connect
      response = client.publish_and_wait(@event, close_on_finish: true)

      @responses << accepted_response!(relay, response)
    rescue StandardError => e
      Rails.logger.tagged('NostrPublisher') do
        Rails.logger.error { e.message }
      end

      @errors << e.message
      next
    end

    raise NostrErrors::PublicationError, @errors.join(' | ') if @responses.blank?

    response = @responses.first

    @nostr_event.update!(
      event_identifier: response.event_id,
      payload_event: @event,
      payload_response: response
    )

    response
  end

  private

  # `publish_and_wait` returns `false` or `nil` when the event could
  # not be sent or acknowledged, and relays may reject it with an
  # `OK` message whose `success` is false.
  #
  # @raise [RuntimeError] when the relay did not accept the event
  def accepted_response!(relay, response)
    return response if response.try(:success)

    reason = response.try(:message).presence || 'no response'

    raise "Relay #{relay} did not accept the event: #{reason}"
  end

  def validate!
    raise NostrErrors::MissingPrivateKey unless private_key
    raise NostrErrors::MissingRelayUrl if relays.blank?
  end

  def build_event(pubkey)
    Nostr::Event.new(
      kind: 30_023, # Long-form Content
      pubkey: pubkey,
      tags: tags,
      content: content
    )
  end

  def tags
    default_tags = [
      ['d', identifier],
      ['title', title],
      ['summary', summary],
      %w[t Bank-Exit],
      %w[t SortieDeBanque],
      ['published_at', published_at]
    ]

    COIN_TOPICS.each do |topics, coins|
      next unless coins.any? { it.in?(coins_list) }

      topics.each { default_tags.push(['t', it]) }
    end

    default_tags.push(['p', original_bank_exit_pubkey]) if original_bank_exit_pubkey
    default_tags
  end

  def coins_list
    @coins_list ||= Set.new(merchants.pluck(:coins).flatten.compact)
  end

  def title
    @title ||= "New Bank-Exit merchants (#{I18n.l(merchant_sync.started_at)})"
  end

  def summary
    @summary ||= 'A list of merchants that accept Bitcoin, Monero, or June, ' \
                 'mapped on the bank-exit.org website during the latest synchronization.'
  end

  def content
    @content ||= ApplicationController.render(
      partial: 'nostr/merchants/list',
      locals: {
        merchants_count: merchants_count,
        merchants_by_country: merchants.group_by(&:country),
        coins_list: coins_list
      }
    )
  end

  def published_at
    @published_at ||= Time.current.to_i.to_s
  end

  def merchants
    @merchants ||=
      MerchantDecorator.wrap(
        Merchant
        .available
        .where.not(country: nil)
        .where(
          original_identifier: merchant_sync.payload_added_merchants.pluck('id')
        )
      )
  end

  def merchants_count
    merchant_sync.added_merchants_count
  end

  def private_key
    ENV.fetch('NOSTR_PRIVATE_KEY', nil)
  end

  def relays
    @relays.presence ||
      ENV.fetch('NOSTR_RELAYS_URLS', nil)&.split(';')
  end

  def original_bank_exit_pubkey
    ENV.fetch('NOSTR_BANK_EXIT_PUBKEY', nil)
  end
end
