require 'test_helper'

class RemovableAttachmentsTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  {
    announcement: %i[picture],
    ecosystem_item: %i[picture],
    merchant: %i[logo banner],
    directory: %i[logo banner]
  }.each do |factory, attachments|
    attachments.each do |attachment|
      test "should purge the #{factory} #{attachment} when its removal is requested" do
        record = FactoryBot.create(factory, attachment => image)

        record.update!("remove_#{attachment}": '1')

        assert_not_predicate record.reload.public_send(attachment), :attached?
      end

      test "should delete the #{factory} #{attachment} file when its removal is requested" do
        record = FactoryBot.create(factory, attachment => image)
        blob = record.public_send(attachment).blob

        perform_enqueued_jobs { record.update!("remove_#{attachment}": '1') }

        assert_not blob.service.exist?(blob.key)
      end

      test "should keep the #{factory} #{attachment} and its file when the removal is rolled back" do
        record = FactoryBot.create(factory, attachment => image)
        blob = record.public_send(attachment).blob

        ActiveRecord::Base.transaction(requires_new: true) do
          record.update!("remove_#{attachment}": '1')
          raise ActiveRecord::Rollback
        end
        perform_enqueued_jobs

        assert_predicate record.reload.public_send(attachment), :attached?
        assert blob.service.exist?(blob.key)
      end

      test "should keep the #{factory} #{attachment} and its file when its removal is not requested" do
        record = FactoryBot.create(factory, attachment => image)
        blob = record.public_send(attachment).blob

        perform_enqueued_jobs { record.update!("remove_#{attachment}": '0') }

        assert_predicate record.reload.public_send(attachment), :attached?
        assert blob.service.exist?(blob.key)
      end
    end
  end

  private

  def image
    Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/1x1.png'), 'image/png')
  end
end
