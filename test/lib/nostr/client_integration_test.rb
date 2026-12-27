require 'test_helper'
require 'base64'
require 'digest/sha1'

class NostrClientIntegrationTest < ActiveSupport::TestCase
  PRIVATE_KEY = '0000000000000000000000000000000000000000000000000000000000000003'.freeze
  EVENT_ID = '1234567890'.freeze

  class FakeSocket
    attr_reader :writes

    def initialize
      @reads = []
      @writes = []
    end

    def write(data)
      @writes << data
      if data.start_with?('GET ')
        accept_handshake(data)
      elsif data.getbyte(0) == 0x81
        @reads << self.class.frame(JSON.generate(['OK', EVENT_ID, true, '']))
      end
      data.bytesize
    end

    def readpartial(*)
      @reads.shift || raise(EOFError)
    end

    def close = nil

    def self.frame(payload)
      [0x81, payload.bytesize].pack('C2') + payload
    end

    private

    def accept_handshake(data)
      key = data.match(/^Sec-WebSocket-Key: ([^\r]+)/i)[1]
      guid = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11'
      accept = Base64.strict_encode64(Digest::SHA1.digest(key + guid))
      @reads << "HTTP/1.1 101 Switching Protocols\r\n" \
                "Upgrade: websocket\r\n" \
                "Connection: Upgrade\r\n" \
                "Sec-WebSocket-Accept: #{accept}\r\n\r\n"
    end
  end

  setup do
    @socket = FakeSocket.new
    @client = Nostr::Client.new(
      private_key: PRIVATE_KEY,
      relay: 'ws://example.com/relay',
      timeout: 0.05
    )
  end

  teardown do
    @client.close
  end

  test 'should publish an event through a real WebSocket driver with a stubbed socket' do
    event = Nostr::Event.new(
      kind: 1,
      pubkey: @client.public_key,
      created_at: 0,
      tags: [],
      content: 'hello',
      id: EVENT_ID,
      sig: 'signature'
    )

    response = with_stubbed_socket do
      @client.connect
      @client.publish_and_wait(event, close_on_finish: true)
    end

    assert response.success
    assert_equal EVENT_ID, response.event_id
    assert(@socket.writes.any? { it.start_with?('GET ') })
    assert(@socket.writes.any? { it.getbyte(0) == 0x81 })
  end

  private

  def with_stubbed_socket(&)
    socket = @socket
    open_socket = ->(_original, *, **) { socket }
    stub_method(Socket, :tcp, open_socket, &)
  end
end
