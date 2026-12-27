require 'json'
require 'openssl'
require 'socket'
require 'timeout'
require 'uri'
require 'websocket/driver'

module Nostr
  class Client
    class Error < StandardError; end

    DEFAULT_TIMEOUT = 5
    READ_SIZE = 16_384

    attr_reader :relay

    def initialize(private_key:, relay:, timeout: DEFAULT_TIMEOUT)
      @signer = Signer.new(private_key: private_key)
      @relay = relay
      @timeout = timeout
      @responses = []
      @running = false
    end

    delegate :public_key, to: :@signer

    delegate :sign, to: :@signer

    def connect
      @responses = []
      @error = nil
      @close_reason = nil
      @socket = open_socket
      @driver = WebSocket::Driver.client(self)
      @driver.on(:open) { @running = true }
      @driver.on(:message) { |event| receive(event.data) }
      @driver.on(:error) { |event| @error = event.message }
      @driver.on(:close) do |event|
        @running = false
        @close_reason = event.reason
      end
      @driver.start
      wait_until { running? }
      self
    rescue StandardError
      close
      raise
    end

    def running?
      @running
    end

    def publish_and_wait(event, close_on_finish: false)
      return false unless running?

      @driver.text(JSON.generate(['EVENT', event.to_h]))
      wait_until { response_for(event.id) }
    ensure
      close if close_on_finish
    end

    def close
      @running = false
      close_driver
      close_socket
    ensure
      @driver = nil
      @socket = nil
    end

    # Socket interface expected by WebSocket::Driver.
    def url
      relay
    end

    delegate :write, to: :@socket

    private

    def close_driver
      @driver&.close
    rescue StandardError
      nil
    end

    def close_socket
      @socket&.close
    rescue StandardError
      nil
    end

    def open_socket
      uri = URI.parse(relay)
      raise ArgumentError, "#{relay} is not a valid WebSocket URL" unless %w[ws wss].include?(uri.scheme) && uri.host

      socket = Socket.tcp(
        uri.host,
        uri.port || default_port(uri.scheme),
        connect_timeout: @timeout,
        resolv_timeout: @timeout
      )
      return socket if uri.scheme == 'ws'

      open_ssl_socket(socket, uri.host)
    rescue StandardError
      socket&.close
      raise
    end

    def open_ssl_socket(socket, hostname)
      context = OpenSSL::SSL::SSLContext.new
      context.set_params
      ssl_socket = OpenSSL::SSL::SSLSocket.new(socket, context)
      ssl_socket.hostname = hostname
      ssl_socket.sync_close = true
      Timeout.timeout(@timeout) { ssl_socket.connect }
      ssl_socket
    end

    def default_port(scheme)
      scheme == 'wss' ? 443 : 80
    end

    def wait_until
      Timeout.timeout(@timeout) do
        loop do
          result = yield
          return result if result
          raise Error, @error if @error
          raise Error, "Relay closed the connection: #{@close_reason}" unless @close_reason.nil?

          read_chunk
        end
      end
    rescue Timeout::Error
      raise Error, "Operation timed out after #{@timeout} seconds"
    end

    def read_chunk
      @driver.parse(@socket.readpartial(READ_SIZE))
    rescue EOFError
      raise Error, 'Relay closed the connection'
    end

    def receive(data)
      message = JSON.parse(data)
      return unless message.is_a?(Array) && message.first == 'OK'

      @responses << ParsedData.new(
        type: 'OK',
        event_id: message[1],
        success: message[2],
        message: message[3]
      )
    rescue JSON::ParserError
      # Non-JSON relay notices are irrelevant to event publication.
      nil
    end

    def response_for(event_id)
      @responses.find { it.event_id == event_id }
    end
  end
end
