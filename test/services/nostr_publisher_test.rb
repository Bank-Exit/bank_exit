require 'test_helper'

class NostrPublisherTest < ActiveSupport::TestCase
  NOSTR_ENV = {
    'NOSTR_PRIVATE_KEY' => 'private_key',
    'NOSTR_BANK_EXIT_PUBKEY' => 'public_key'
  }.freeze

  PUBLISHED_ON = Date.new(2025, 11, 20)

  ACCEPTED = Nostr::ParsedData.new(type: 'OK', event_id: '1234567890', success: true, message: '')
  REJECTED = Nostr::ParsedData.new(type: 'OK', event_id: '1234567890', success: false, message: 'blocked: spam')

  FOOTER = '_Merchants are based on free and open data from OpenStreetMap. Information may change over time ' \
           'and could differ from what is shown here, with some links potentially no longer existing._'.freeze

  # Records what the publisher asks to the relays, which answer with the given responses in turn.
  class FakeClient
    attr_reader :calls, :published

    def initialize(*responses)
      @responses = responses
      @calls = Hash.new(0)
      @published = []
    end

    def public_key = 'fake_pubkey'

    def connect
      @calls[:connect] += 1
    end

    def close
      @calls[:close] += 1
    end

    def sign(event)
      @calls[:sign] += 1
      event
    end

    def publish_and_wait(event, close_on_finish:)
      @published << [event, close_on_finish]
      @responses.rotate!.last.call
    end
  end

  setup do
    travel_to Time.zone.local(2025, 11, 20, 21, 30, 0)

    @client = FakeClient.new(-> { ACCEPTED })
    @client_options = []
    Setting.current.update!(nostr_enabled: true, nostr_relays: ['wss://example.com'])
  end

  # Configuration

  test 'should not publish when Nostr is disabled' do
    Setting.current.update!(nostr_enabled: false)
    create_new_merchants

    assert_no_difference(-> { NostrEvent.count }) { publish }

    assert_empty @client.published
  end

  test 'should store the failure without private key' do
    create_new_merchants

    assert_raises(NostrErrors::MissingPrivateKey) { publish(env: { 'NOSTR_PRIVATE_KEY' => nil }) }

    assert_predicate nostr_event, :error?
    assert_equal 'NostrErrors::MissingPrivateKey', nostr_event.payload_error['exception']
  end

  test 'should publish the same signed event on every relay' do
    Setting.current.update!(nostr_relays: ['wss://example.org', 'wss://example.net'])
    create_new_merchants

    publish

    assert_equal [{ private_key: 'private_key', relay: 'wss://example.org' },
                  { private_key: 'private_key', relay: 'wss://example.net' }], @client_options
    assert_equal 1, @client.calls[:sign]
    assert_equal [[event, true]] * 2, @client.published
    assert_equal event.as_json, nostr_event.payload_event
  end

  # Published day

  {
    'at the end of the day' => [[2025, 11, 20, 21, 30], '2025-11-20'],
    'late in the evening' => [[2025, 11, 20, 23, 50], '2025-11-20'],
    'after midnight' => [[2025, 11, 21, 0, 10], '2025-11-20'],
    'before the end of the day' => [[2025, 11, 20, 21, 29], '2025-11-19']
  }.each do |description, (time, day)|
    test "should publish the last ended day when it runs #{description}" do
      travel_to Time.zone.local(*time)

      assert_equal Date.parse(day), NostrPublisher.last_ended_day
    end
  end

  test 'should only publish the merchants added during the day' do
    {
      'Too old' => [2025, 11, 19, 21, 29],
      'First of the day' => [2025, 11, 19, 21, 30],
      'Last of the day' => [2025, 11, 20, 21, 29],
      'Too recent' => [2025, 11, 20, 21, 30]
    }.each do |name, time|
      FactoryBot.create(:merchant, :bitcoin, name: name, created_at: Time.zone.local(*time))
    end

    publish

    assert_equal ['First of the day', 'Last of the day'], published_names
  end

  test 'should publish the last ended day by default' do
    assert_equal PUBLISHED_ON, NostrPublisher.new.published_on
  end

  test 'should publish a given day' do
    FactoryBot.create(:merchant, :bitcoin, created_at: Time.zone.local(2025, 11, 10, 12, 0))

    publish(Date.new(2025, 11, 10))

    assert_equal Date.new(2025, 11, 10), nostr_event.published_on
    assert_equal 'new-merchants-2025-11-10', nostr_event.identifier
  end

  # Nothing to publish

  test 'should not publish without new merchants' do
    assert_no_difference(-> { NostrEvent.count }) { publish }

    assert_empty @client.calls
  end

  {
    'have no country' => { country: nil },
    'are deleted' => { deleted_at: 1.minute.ago }
  }.each do |description, attributes|
    test "should not publish when the new merchants #{description}" do
      create_merchant(:bitcoin, **attributes)

      assert_no_difference(-> { NostrEvent.count }) { publish }

      assert_empty @client.calls
    end
  end

  # Content

  test 'should tag the event' do
    create_new_merchants

    publish

    assert_equal({ 'd' => 'new-merchants-2025-11-20', 'title' => 'New Bank-Exit merchants (2025-11-20)',
                   'summary' => 'A list of merchants that accept Bitcoin, Monero, or June, mapped on the ' \
                                'bank-exit.org website during the last day.',
                   'p' => 'public_key', 'published_at' => Time.current.to_i.to_s },
                 event.tags.reject { it.first == 't' }.to_h)
    assert_contains_exactly %w[Bank-Exit SortieDeBanque XBT Bitcoin], topics
  end

  test 'should list the new available merchants in the content' do
    bakery, * = create_new_merchants
    create_merchant(:deleted, name: 'Deleted merchant')

    publish

    assert_includes event.content, '**[Foo merchant](http://example.test/en/merchants/' \
                                   "#{bakery.identifier}-foo-merchant)** (Bakery) ₿ Bitcoin"
    assert_equal ['Foo merchant', 'Bar merchant', 'Baz merchant'], published_names
  end

  test 'should announce the number of listed merchants and the source of the data' do
    create_new_merchants
    create_merchant(:bitcoin, country: nil)

    publish

    assert_includes event.content, 'Discover **3** newly listed Bitcoin (₿) merchants now featured on the '
    assert_includes event.content, FOOTER
  end

  test 'should write the note in English whatever the current locale' do
    create_new_merchants

    I18n.with_locale(:fr) { publish }

    assert_includes event.content, '(Bakery)'
  end

  # Coins traits => topics and announcement
  {
    %i[bitcoin] => [%w[XBT Bitcoin], 'Bitcoin (₿)'],
    %i[lightning] => [%w[XBT Bitcoin LightningNetwork], 'Bitcoin Lightning (⚡)'],
    %i[lightning_companion_app] => [%w[XBT Bitcoin LightningNetwork], 'Bitcoin Lightning (⚡)'],
    %i[lightning_contactless] => [%w[XBT Bitcoin LightningNetwork], 'Bitcoin Lightning (⚡)'],
    %i[monero] => [%w[XMR Monero], 'Monero (🔒)'],
    %i[june] => [%w[XG1 June], 'June (🟡)'],
    %i[monero june] => [%w[XMR Monero XG1 June], 'Monero (🔒), June (🟡)']
  }.each do |coins, (coin_topics, announced_coins)|
    test "should tag and announce a #{coins.to_sentence} merchant" do
      create_merchant(*coins)

      publish

      assert_contains_exactly ['Bank-Exit', 'SortieDeBanque', *coin_topics], topics
      assert_includes event.content, "Discover **1** newly listed #{announced_coins} merchant now featured on the "
    end
  end

  test 'should not show an unknown category' do
    create_merchant(:monero, :june, category: 'yes')

    publish

    assert_no_match(/(Unknown Category)/, event.content)
  end

  test 'should list a merchant without category' do
    create_merchant(:bitcoin, category: nil, name: 'Foo merchant')

    publish

    assert_includes event.content, 'Foo merchant'
  end

  # Result

  test 'should store the publication of the day' do
    create_new_merchants

    assert_equal publish, nostr_event

    assert_predicate nostr_event, :success?
    assert_equal PUBLISHED_ON, nostr_event.published_on
  end

  test 'should store the published event and the response' do
    create_new_merchants

    publish

    assert_equal '1234567890', nostr_event.event_identifier
    assert_equal({ data: { type: 'OK', event_id: '1234567890', success: true, message: '' } }.as_json,
                 nostr_event.payload_response)
    assert_empty nostr_event.payload_error
  end

  # Relay response => expected error message
  {
    'hangs' => [-> { raise StandardError, 'Relay timeout' }, /Relay timeout/],
    'does not acknowledge the event' => [-> {}, /no response/],
    'rejects the event' => [-> { REJECTED }, /blocked: spam/]
  }.each do |description, (response, message)|
    test "should store the failure when the relay #{description}" do
      @client = FakeClient.new(response)
      create_new_merchants

      assert_raises(NostrErrors::PublicationError) { publish }

      assert_predicate nostr_event, :error?
      assert_match message, nostr_event.payload_error['message']
      assert_equal event.as_json, nostr_event.payload_event
    end
  end

  test 'should succeed when a relay accepts the event after a rejection' do
    @client = FakeClient.new(-> { REJECTED }, -> { ACCEPTED })
    Setting.current.update!(nostr_relays: ['wss://example.org', 'wss://example.net'])
    create_new_merchants

    publish

    assert_predicate nostr_event, :success?
    assert nostr_event.payload_response.dig('data', 'success')
    assert_match(%r{wss://example\.org.*blocked: spam}, nostr_event.payload_error['message'])
  end

  test 'should publish a failed day again with the same identifier' do
    @client = FakeClient.new(-> { REJECTED }, -> { ACCEPTED })
    create_new_merchants
    assert_raises(NostrErrors::PublicationError) { publish }

    assert_no_difference(-> { NostrEvent.count }) { publish }

    assert_predicate nostr_event, :success?
    assert_empty nostr_event.payload_error
  end

  test 'should not publish a day twice' do
    create_new_merchants
    publish

    assert_no_difference(-> { @client.published.size }) { publish }
  end

  private

  # @param published_on [Date]
  def publish(published_on = PUBLISHED_ON, env: {})
    new_client = lambda do |_original, **options|
      @client_options << options
      @client
    end

    with_env(NOSTR_ENV.merge(env)) do
      stub_method(Nostr::Client, :new, new_client) { NostrPublisher.call(published_on) }
    end
  end

  # Added during the published day.
  def create_merchant(*traits, **attributes)
    FactoryBot.create(:merchant, *traits, created_at: 1.hour.ago, **attributes)
  end

  # @return [Array<Merchant>] Bitcoin merchants, all of them being bakeries
  def create_new_merchants
    ['Foo merchant', 'Bar merchant', 'Baz merchant'].map { create_merchant(:bitcoin, name: it) }
  end

  def nostr_event
    NostrEvent.last
  end

  # The event published on the relays.
  def event
    @client.published.last.first
  end

  # @return [Array<String>] names of the merchants listed in the content
  def published_names
    event.content.scan(/^- \*\*\[(.+?)\]/).flatten
  end

  def topics
    event.tags.select { it.first == 't' }.map(&:last)
  end
end
