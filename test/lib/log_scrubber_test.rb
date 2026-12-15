require 'test_helper'

class LogScrubberTest < ActiveSupport::TestCase
  {
    'a password in an URL' => ['https://user:secret@example.com', 'https://user:[FILTERED]@example.com'],
    'an encoded password in an URL' => ['https%3A%2F%2Fuser%3Asecret%40example.com',
                                        'https%3A%2F%2Fuser%3A[FILTERED]%40example.com'],
    'an email' => ['Sent to test.user+1@example.com', 'Sent to [FILTERED]'],
    'an encoded email' => ['email=test%40example.com', 'email=[FILTERED]'],
    'a credit card number' => ['Card 4242424242424242', 'Card [FILTERED]'],
    'a credit card number with delimiters' => ['Card 4242-4242-4242-4242', 'Card [FILTERED]'],
    'an E.164 phone number' => ['Call +33612345678', 'Call [FILTERED]'],
    'a phone number' => ['Call (555) 555-5555', 'Call ([FILTERED]'],
    'a social security number' => ['SSN 123-45-6789', 'SSN [FILTERED]'],
    'an IP address' => ['Started GET "/" for 127.0.0.1', 'Started GET "/" for [FILTERED]'],
    'an IPv6 address' => ['Started GET "/" for 2a01:cb00:1234:5678:9abc:def0:1234:5678',
                          'Started GET "/" for [FILTERED]'],
    'a compressed IPv6 address' => ['Started GET "/" for 2a01:cb00::1', 'Started GET "/" for [FILTERED]'],
    'the IPv6 loopback address' => ['Started GET "/" for ::1', 'Started GET "/" for [FILTERED]'],
    'an IPv4-mapped IPv6 address' => ['Started GET "/" for ::ffff:192.0.2.1', 'Started GET "/" for ::ffff:[FILTERED]'],
    'a MAC address' => ['Device a0:b1:c2:d3:e4:f5', 'Device [FILTERED]']
  }.each do |data, (message, scrubbed)|
    test "should filter #{data}" do
      assert_equal scrubbed, LogScrubber.scrub(message)
    end
  end

  test 'should keep a message without personal data' do
    assert_equal 'Completed 200 OK in 12ms', LogScrubber.scrub('Completed 200 OK in 12ms')
  end

  test 'should keep a time looking like an IPv6 address' do
    message = 'Started GET "/" for ::1 at 2026-12-15 14:28:14 +0100'

    assert_equal 'Started GET "/" for [FILTERED] at 2026-12-15 14:28:14 +0100', LogScrubber.scrub(message)
  end

  test 'should keep a namespaced constant' do
    assert_equal 'Processing by Admin::DashboardController#index',
                 LogScrubber.scrub('Processing by Admin::DashboardController#index')
  end

  test 'should return an empty message for nil' do
    assert_equal '', LogScrubber.scrub(nil)
  end

  test 'should scrub the messages as a logger formatter' do
    output, logger = build_logger

    logger.info('Started GET "/" for 127.0.0.1')

    assert_includes output.string, 'Started GET "/" for [FILTERED]'
  end

  test 'should scrub every logger of the application' do
    formatters = Rails.logger.broadcasts.map(&:formatter)

    assert_not_empty formatters
    assert(formatters.all?(LogScrubber), "Formatters: #{formatters.map(&:class)}")
  end

  test 'should keep the tags of the wrapped formatter' do
    output, logger = build_logger

    logger.tagged('request-id') { logger.info('Sent to test@example.com') }

    assert_includes output.string, '[request-id] Sent to [FILTERED]'
  end

  private

  # @return [Array(StringIO, ActiveSupport::Logger)] the output and its logger
  def build_logger
    output = StringIO.new
    logger = ActiveSupport::TaggedLogging.logger(output)
    logger.formatter = LogScrubber.new(logger.formatter)

    [output, logger]
  end
end
