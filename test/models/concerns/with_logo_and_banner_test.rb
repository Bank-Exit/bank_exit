require 'test_helper'

class WithLogoAndBannerTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  {
    merchant: %i[logo banner],
    directory: %i[logo banner]
  }.each do |factory, attachments|
    attachments.each do |attachment|
      test "should process the #{factory} #{attachment} thumb variant when attached" do
        record = nil
        perform_enqueued_jobs { record = FactoryBot.create(factory, attachment => image) }

        variant = record.reload.public_send(attachment).variant(:thumb)

        assert_not_nil variant.image
        assert variant.image.blob.service.exist?(variant.image.blob.key)
      end
    end
  end

  private

  def image
    Rack::Test::UploadedFile.new(file_fixture('1x1.png'), 'image/png')
  end
end
