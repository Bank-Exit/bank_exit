require 'test_helper'

# The logs are read without `LogScrubber`, and the email is one it misses.
class PropositionFromLogsTest < ActionDispatch::IntegrationTest
  EMAIL = 'j@localhost'.freeze

  {
    '/en/directory' => {
      directory: { name_en: 'Foobar', description_en: 'Foobar', category: :food,
                   address_attributes: { label: 'Paris' } }
    },
    '/en/merchant_proposals' => {
      merchant_proposal: { name: 'Foobar', description: 'Foobar', category: 'dentist', street: 'Foobar',
                           postcode: 'Foobar', city: 'Foobar', country: 'FR', coins: ['bitcoin'] }
    }
  }.each do |path, params|
    test "should not log the email of the visitor on #{path}" do
      stub_request(:post, /api.github.com/)

      logs = capture_logs do
        post path, params: params.transform_values { it.merge(proposition_from: EMAIL) }
      end

      mail_job = enqueued_jobs.select { it[:job] == MailDeliveryJob }.sole

      assert_includes mail_job[:args].to_s, EMAIL
      assert_includes logs, '"proposition_from" => "[FILTERED]"'
      assert_includes logs, 'Enqueued MailDeliveryJob'
      assert_not_includes logs, EMAIL
    end
  end

  private

  # @return [String] the logs of the block, at the level of the production
  def capture_logs
    output = StringIO.new
    logger = ActiveSupport::Logger.new(output, level: :info)
    Rails.logger.broadcast_to(logger)

    yield

    output.string
  ensure
    Rails.logger.stop_broadcasting_to(logger)
  end
end
