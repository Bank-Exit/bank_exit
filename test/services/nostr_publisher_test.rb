require 'test_helper'

class NostrPublisherTest < ActiveSupport::TestCase
  NOSTR_ENV = {
    'NOSTR_PRIVATE_KEY' => 'private_key',
    'NOSTR_RELAYS_URLS' => 'wss://example.com',
    'NOSTR_BANK_EXIT_PUBKEY' => 'mynostrpubkey'
  }.freeze

  ACCEPTED = ParsedData.new(type: 'OK', event_id: '1234567890', success: true, message: '')
  REJECTED = ParsedData.new(type: 'OK', event_id: '1234567890', success: false, message: 'blocked: spam')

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
    @client = FakeClient.new(-> { ACCEPTED })
    @client_options = []
  end

  test 'should require a private key' do
    assert_raises(NostrErrors::MissingPrivateKey) do
      publish(FactoryBot.create(:merchant_sync), env: { 'NOSTR_PRIVATE_KEY' => nil })
    end
  end

  test 'should require relays' do
    assert_raises(NostrErrors::MissingRelayUrl) do
      publish(FactoryBot.create(:merchant_sync), env: { 'NOSTR_RELAYS_URLS' => nil })
    end
  end

  test 'should publish the same signed event on every given relay' do
    merchant_sync = create_sync_of(FactoryBot.create(:merchant, :bitcoin, original_identifier: 'node/123'))

    publish(merchant_sync, relays: ['wss://example.org', 'wss://example.net'], env: { 'NOSTR_RELAYS_URLS' => nil })

    assert_equal [{ private_key: 'private_key', relay: 'wss://example.org' },
                  { private_key: 'private_key', relay: 'wss://example.net' }], @client_options
    assert_equal 1, @client.calls[:sign]
    assert_equal [[event, true]] * 2, @client.published
    assert_equal event.as_json, merchant_sync.nostr_event.payload_event
  end

  test 'should publish the new merchants on the configured relay' do
    merchant_sync = create_sync_of(*create_new_merchants)

    response = publish(merchant_sync)

    assert_equal ACCEPTED, response
    assert_equal [{ private_key: 'private_key', relay: 'wss://example.com' }], @client_options
    assert_equal 1, @client.calls[:connect]
    assert_instance_of Nostr::Event, event
  end

  test 'should tag the event' do
    travel_to Time.zone.local(2025, 11, 20, 16, 30, 0)

    publish(create_sync_of(*create_new_merchants))

    assert_equal({ 'd' => 'foobar-123', 'title' => 'New Bank-Exit merchants (2025-11-20 at 16:30)',
                   'summary' => 'A list of merchants that accept Bitcoin, Monero, or June, mapped on the ' \
                                'bank-exit.org website during the latest synchronization.',
                   'p' => 'mynostrpubkey', 'published_at' => Time.current.to_i.to_s },
                 event.tags.reject { it.first == 't' }.to_h)
    assert_contains_exactly %w[Bank-Exit SortieDeBanque XBT Bitcoin], topics
  end

  test 'should list the new available merchants in the content' do
    merchants = create_new_merchants
    FactoryBot.create(:merchant, :deleted, original_identifier: 'node/111', name: 'Deleted merchant')

    publish(create_sync_of(*merchants))

    bakery = merchants.first

    assert_includes event.content, '**[Bitcoin Coffee](http://example.test/en/merchants/' \
                                   "#{bakery.identifier}-bitcoin-coffee)** (Bakery) ₿ Bitcoin"
    assert_includes event.content, 'MM salon de thé, pâtisserie, chocolaterie'
    assert_includes event.content, 'Feel SO light'
    assert_not_includes event.content, 'Deleted merchant'
  end

  test 'should announce the number of new merchants and the source of the data' do
    publish(create_sync_of(*create_new_merchants))

    assert_includes event.content, 'Discover **3** newly listed Bitcoin (₿) merchants now featured on the '
    assert_includes event.content, FOOTER
  end

  test 'should store the published event and the response' do
    merchant_sync = create_sync_of(*create_new_merchants)

    publish(merchant_sync)

    nostr_event = merchant_sync.nostr_event

    assert_equal '1234567890', nostr_event.event_identifier
    assert_equal event.as_json, nostr_event.payload_event
    assert_equal({ data: { type: 'OK', event_id: '1234567890', success: true, message: '' } }.as_json,
                 nostr_event.payload_response)
  end

  # Relay response => expected error message
  {
    'hangs' => [-> { raise StandardError, 'Relay timeout' }, /Relay timeout/],
    'does not acknowledge the event' => [-> {}, /no response/],
    'rejects the event' => [-> { REJECTED }, /blocked: spam/]
  }.each do |description, (response, message)|
    test "should fail when the relay #{description}" do
      @client = FakeClient.new(response)

      error = assert_raises(NostrErrors::PublicationError) { publish(create_sync_of(*create_new_merchants)) }

      assert_match message, error.message
    end
  end

  test 'should store the response of the relay accepting the event after a rejection' do
    @client = FakeClient.new(-> { REJECTED }, -> { ACCEPTED })
    merchant_sync = create_sync_of(*create_new_merchants)

    publish(merchant_sync, relays: ['wss://example.org', 'wss://example.net'])

    assert_equal '1234567890', merchant_sync.nostr_event.event_identifier
    assert merchant_sync.nostr_event.payload_response.dig('data', 'success')
  end

  # Coins traits => topics and announcement
  {
    %i[bitcoin] => [%w[XBT Bitcoin], 'Bitcoin (₿)'],
    %i[lightning] => [%w[XBT Bitcoin LightningNetwork], 'Bitcoin Lightning (⚡)'],
    %i[lightning_contactless] => [%w[XBT Bitcoin LightningNetwork], 'Bitcoin Lightning (⚡)'],
    %i[monero] => [%w[XMR Monero], 'Monero (🔒)'],
    %i[june] => [%w[XG1 June], 'June (🟡)'],
    %i[monero june] => [%w[XMR Monero XG1 June], 'Monero (🔒), June (🟡)']
  }.each do |coins, (coin_topics, announced_coins)|
    test "should tag and announce a #{coins.to_sentence} merchant" do
      publish(create_sync_of(FactoryBot.create(:merchant, *coins, original_identifier: 'node/123')))

      assert_contains_exactly ['Bank-Exit', 'SortieDeBanque', *coin_topics], topics
      assert_includes event.content, "Discover **1** newly listed #{announced_coins} merchant now featured on the "
    end
  end

  test 'should not show an unknown category' do
    merchant = FactoryBot.create(:merchant, :monero, :june, category: 'yes', original_identifier: 'node/123')

    publish(create_sync_of(merchant))

    assert_no_match(/(Unknown Category)/, event.content)
  end

  test 'should list a merchant without category' do
    merchant = FactoryBot.create(:merchant, :bitcoin, category: nil, name: 'Bitcoin Coffee',
                                                      original_identifier: 'node/123')

    publish(create_sync_of(merchant))

    assert_includes event.content, 'Bitcoin Coffee'
  end

  test 'should not connect to the relays without new merchants' do
    publish(FactoryBot.create(:merchant_sync, added_merchants_count: 0))

    assert_empty @client.calls
    assert_empty @client.published
  end

  test 'should not connect to the relays when the new merchants have no country' do
    merchant = FactoryBot.create(:merchant, :bitcoin, original_identifier: 'node/123', country: nil)

    publish(create_sync_of(merchant))

    assert_empty @client.calls
    assert_empty @client.published
  end

  private

  def publish(merchant_sync, relays: [], env: {})
    new_client = lambda do |_original, **options|
      @client_options << options
      @client
    end

    with_env(NOSTR_ENV.merge(env)) do
      stub_method(Nostr::Client, :new, new_client) do
        NostrPublisher.call(merchant_sync, identifier: 'foobar-123', relays: relays)
      end
    end
  end

  def create_sync_of(*merchants)
    FactoryBot.create(:merchant_sync, added_merchants_count: merchants.size, started_at: Time.current,
                                      payload_added_merchants: merchants.map { { 'id' => it.original_identifier } })
  end

  # @return [Array<Merchant>] Bitcoin merchants, the first of them being a bakery
  def create_new_merchants
    [
      FactoryBot.create(:merchant, :bitcoin, original_identifier: 'node/123', name: 'Bitcoin Coffee',
                                             category: 'bakery'),
      FactoryBot.create(:merchant, :bitcoin, original_identifier: 'node/456',
                                             name: 'MM salon de thé, pâtisserie, chocolaterie'),
      FactoryBot.create(:merchant, :bitcoin, original_identifier: 'way/789', name: 'Feel SO light')
    ]
  end

  # The event published on the relays.
  def event
    @client.published.last.first
  end

  def topics
    event.tags.select { it.first == 't' }.map(&:last)
  end
end
