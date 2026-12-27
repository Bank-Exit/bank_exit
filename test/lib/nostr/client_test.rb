require 'test_helper'

class NostrClientTest < ActiveSupport::TestCase
  PRIVATE_KEY = '0000000000000000000000000000000000000000000000000000000000000003'.freeze
  RELAY = 'ws://example.com/relay'.freeze
  EVENT_ID = '1234567890'.freeze

  class FakeSocket
    attr_reader :writes

    def initialize
      @writes = []
      @closed = false
    end

    def write(data)
      @writes << data
      data.bytesize
    end

    def readpartial(*)
      raise Timeout::Error
    end

    def close
      @closed = true
    end

    def closed?
      @closed
    end
  end

  class FakeDriver
    attr_accessor :on_send, :start_error
    attr_reader :sent, :starts

    def initialize
      @callbacks = {}
      @sent = []
      @starts = 0
      @closed = false
    end

    attr_writer :socket

    def on(event, &block)
      @callbacks[event] = block
    end

    def start
      @starts += 1
      raise start_error if start_error

      @socket.write('handshake')
      @callbacks.fetch(:open).call(nil)
    end

    def text(data)
      @sent << data
      return unless on_send

      response = on_send.call(JSON.parse(data))
      return unless response

      event = WebSocket::Driver::MessageEvent.new(JSON.generate(response))
      @callbacks.fetch(:message).call(event)
    end

    def close
      @closed = true
    end

    def closed?
      @closed
    end
  end

  setup do
    @socket = FakeSocket.new
    @driver = FakeDriver.new
    @client = Nostr::Client.new(private_key: PRIVATE_KEY, relay: RELAY, timeout: 0.01)
  end

  test 'should connect to the relay' do
    with_transport { @client.connect }

    assert_predicate @client, :running?
    assert_equal RELAY, @client.url
    assert_equal ['handshake'], @socket.writes
    assert_equal 1, @driver.starts
    assert_in_delta(0.01, @socket_options[:resolv_timeout])
  end

  test 'should publish an event and return the accepted response' do
    @driver.on_send = ->(message) { ['OK', message[1]['id'], true, ''] }
    published_event = event

    response = with_transport do
      @client.connect
      @client.publish_and_wait(published_event, close_on_finish: true)
    end

    assert response.success
    assert_equal EVENT_ID, response.event_id
    assert_equal ['EVENT', JSON.parse(JSON.generate(published_event.to_h))],
                 JSON.parse(@driver.sent.first)
    assert_predicate @socket, :closed?
    assert_predicate @driver, :closed?
  end

  test 'should return a rejected response' do
    @driver.on_send = ->(message) { ['OK', message[1]['id'], false, 'blocked: spam'] }

    response = with_transport do
      @client.connect
      @client.publish_and_wait(event, close_on_finish: true)
    end

    assert_not response.success
    assert_equal 'blocked: spam', response.message
  end

  test 'should time out when the relay acknowledges another event' do
    @driver.on_send = ->(_message) { ['OK', 'another-event', true, ''] }

    error = assert_raises(Nostr::Client::Error) do
      with_transport do
        @client.connect
        @client.publish_and_wait(event, close_on_finish: true)
      end
    end

    assert_equal 'Operation timed out after 0.01 seconds', error.message
    assert_predicate @socket, :closed?
    assert_predicate @driver, :closed?
  end

  test 'should close the socket when the connection fails' do
    @driver.start_error = 'handshake failed'

    error = assert_raises(RuntimeError) { with_transport { @client.connect } }

    assert_equal 'handshake failed', error.message
    assert_not_predicate @client, :running?
    assert_predicate @socket, :closed?
    assert_predicate @driver, :closed?
  end

  private

  def event
    Nostr::Event.new(
      kind: 30_023,
      pubkey: @client.public_key,
      created_at: 0,
      tags: [],
      content: 'hello'
    ).tap do |nostr_event|
      nostr_event.id = EVENT_ID
      nostr_event.sig = 'signature'
    end
  end

  def with_transport(&)
    socket = @socket
    driver = @driver
    open_socket = lambda do |_original, _host, _port, **options|
      @socket_options = options
      socket
    end
    build_driver = lambda do |_original, interface|
      driver.socket = interface
      driver
    end

    stub_method(Socket, :tcp, open_socket) do
      stub_method(WebSocket::Driver, :client, build_driver, &)
    end
  end
end
