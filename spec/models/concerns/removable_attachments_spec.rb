require 'rails_helper'

RSpec.describe RemovableAttachments do
  let(:image) { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/1x1.png'), 'image/png') }

  {
    announcement: %i[picture],
    ecosystem_item: %i[picture],
    merchant: %i[logo banner],
    directory: %i[logo banner]
  }.each do |factory, attachments|
    attachments.each do |attachment|
      describe "#{factory} #{attachment}" do
        subject(:update_record) { record.update!("remove_#{attachment}": remove) }

        let!(:record) { create factory, attachment => image }
        let!(:blob) { record.public_send(attachment).blob }

        context 'when removal is requested' do
          let(:remove) { '1' }

          it 'purges the attachment' do
            update_record

            expect(record.reload.public_send(attachment)).not_to be_attached
          end

          it 'deletes its file' do
            perform_enqueued_jobs { update_record }

            expect(blob.service.exist?(blob.key)).to be false
          end

          it 'keeps the attachment and its file when the save is rolled back', :aggregate_failures do
            ActiveRecord::Base.transaction(requires_new: true) do
              update_record
              raise ActiveRecord::Rollback
            end
            perform_enqueued_jobs

            expect(record.reload.public_send(attachment)).to be_attached
            expect(blob.service.exist?(blob.key)).to be true
          end
        end

        context 'when removal is not requested' do
          let(:remove) { '0' }

          it 'keeps the attachment and its file', :aggregate_failures do
            perform_enqueued_jobs { update_record }

            expect(record.reload.public_send(attachment)).to be_attached
            expect(blob.service.exist?(blob.key)).to be true
          end
        end
      end
    end
  end
end
