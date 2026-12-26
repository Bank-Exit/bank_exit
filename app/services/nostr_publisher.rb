# Publishes on Nostr the merchants added during a day, which ends at
# {END_OF_DAY}: the merchants added later are published the next day.
#
# @example Publish the last ended day, as the recurring task does
#   NostrPublisher.call
#
# @example Publish a given day, e.g. after a failure
#   NostrPublisher.call(Date.new(2026, 12, 26))
class NostrPublisher < ApplicationService
  # Same time as the recurring task, see `config/recurring.yml`.
  END_OF_DAY = { hour: 21, min: 30 }.freeze

  # Topic tags of the event => coins of the merchants adding them.
  COIN_TOPICS = [
    [%w[XBT Bitcoin], %w[bitcoin lightning lightning_contactless]],
    [%w[LightningNetwork], %w[lightning lightning_contactless]],
    [%w[XMR Monero], %w[monero]],
    [%w[XG1 June], %w[june]]
  ].freeze

  # Long-form content event, see NIP-23.
  LONG_FORM_CONTENT_KIND = 30_023

  attr_reader :published_on

  # @return [Time] end of the day published on this date
  def self.end_of_day(date)
    date.in_time_zone.change(END_OF_DAY)
  end

  # @return [Date] the last ended day, even when the task runs late
  def self.last_ended_day
    today = Date.current

    end_of_day(today).future? ? today.yesterday : today
  end

  # @param published_on [Date]
  def initialize(published_on = self.class.last_ended_day)
    @published_on = published_on

    @responses = []
    @errors = []
  end

  # @return [NostrEvent, nil] nil when there is nothing to publish
  # @raise [NostrErrors] when no relay accepted the event
  def call
    return unless settings.nostr_enabled?
    return if merchants.empty?

    @nostr_event = NostrEvent.find_or_create_by!(identifier: identifier) do |nostr_event|
      nostr_event.published_on = published_on
    end
    return @nostr_event if @nostr_event.success?

    # The note is written in the default locale, whatever the one of the admin.
    I18n.with_locale(I18n.default_locale) { publish }

    @nostr_event
  rescue StandardError => e
    @nostr_event&.mark_as_fail!(e)
    raise
  end

  private

  def publish
    raise NostrErrors::MissingPrivateKey unless private_key

    settings.nostr_relays.each { publish_on(it) }
    # Also saved when no relay accepts it. Missing when it can not be signed.
    @nostr_event.payload_event = @event if @event

    raise NostrErrors::PublicationError, @errors.join(' | ') if @responses.empty?

    response = @responses.first

    @nostr_event.update!(
      status: :success,
      event_identifier: response.event_id,
      payload_response: response,
      # The other relays may have refused the event.
      payload_error: @errors.any? ? { message: @errors.join(' | ') } : {}
    )
  end

  def publish_on(relay)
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
  end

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

  # Always the same for a day: publishing it again replaces the note instead
  # of adding another one, see NIP-23.
  def identifier
    "new-merchants-#{published_on.iso8601}"
  end

  def build_event(pubkey)
    Nostr::Event.new(
      kind: LONG_FORM_CONTENT_KIND,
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
    @coins_list ||= merchants.flat_map(&:coins).compact.to_set
  end

  def title
    "New Bank-Exit merchants (#{published_on.iso8601})"
  end

  def summary
    'A list of merchants that accept Bitcoin, Monero, or June, ' \
      'mapped on the bank-exit.org website during the last day.'
  end

  def content
    ApplicationController.render(
      partial: 'nostr/merchants/list',
      locals: {
        merchants_count: merchants.size,
        merchants_by_country: merchants.group_by(&:country),
        coins_list: coins_list
      }
    )
  end

  def published_at
    Time.current.to_i.to_s
  end

  def merchants
    @merchants ||= Merchant.available
                           .where(created_at: published_period)
                           .where.not(country: nil)
                           .decorated
  end

  def published_period
    end_of_day = self.class.end_of_day(published_on)

    end_of_day.yesterday...end_of_day
  end

  def settings
    @settings ||= Setting.current
  end

  def private_key
    ENV.fetch('NOSTR_PRIVATE_KEY', nil)
  end

  def original_bank_exit_pubkey
    ENV.fetch('NOSTR_BANK_EXIT_PUBKEY', nil)
  end
end
