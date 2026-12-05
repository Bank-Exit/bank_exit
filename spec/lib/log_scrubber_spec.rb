require 'rails_helper'

RSpec.describe LogScrubber do
  describe '.scrub' do
    {
      'password in an URL' => ['https://user:secret@example.com', 'https://user:[FILTERED]@example.com'],
      'encoded password in an URL' => ['https%3A%2F%2Fuser%3Asecret%40example.com',
                                       'https%3A%2F%2Fuser%3A[FILTERED]%40example.com'],
      'email' => ['Sent to test.user+1@example.com', 'Sent to [FILTERED]'],
      'encoded email' => ['email=test%40example.com', 'email=[FILTERED]'],
      'credit card number' => ['Card 4242424242424242', 'Card [FILTERED]'],
      'credit card number with delimiters' => ['Card 4242-4242-4242-4242', 'Card [FILTERED]'],
      'E.164 phone number' => ['Call +33612345678', 'Call [FILTERED]'],
      'phone number' => ['Call (555) 555-5555', 'Call ([FILTERED]'],
      'social security number' => ['SSN 123-45-6789', 'SSN [FILTERED]'],
      'IP address' => ['Started GET "/" for 127.0.0.1', 'Started GET "/" for [FILTERED]'],
      'MAC address' => ['Device a0:b1:c2:d3:e4:f5', 'Device [FILTERED]'],
      'text without personal data' => ['Completed 200 OK in 12ms', 'Completed 200 OK in 12ms']
    }.each do |data, (message, scrubbed)|
      it "filters #{data}" do
        expect(described_class.scrub(message)).to eq scrubbed
      end
    end

    it { expect(described_class.scrub(nil)).to eq '' }
  end

  describe 'as a logger formatter' do
    let(:output) { StringIO.new }
    let(:logger) { ActiveSupport::TaggedLogging.logger(output) }

    before { logger.formatter = described_class.new(logger.formatter) }

    it 'scrubs the messages' do
      logger.info('Started GET "/" for 127.0.0.1')

      expect(output.string).to include('Started GET "/" for [FILTERED]')
    end

    it 'keeps the tags of the wrapped formatter' do
      logger.tagged('request-id') { logger.info('Sent to test@example.com') }

      expect(output.string).to include('[request-id] Sent to [FILTERED]')
    end
  end
end
