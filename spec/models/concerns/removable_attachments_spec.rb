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
        subject(:record) { create factory, attachment => image }

        it 'purges the attachment when its removal is requested' do
          record.update!("remove_#{attachment}": '1')

          expect(record.reload.public_send(attachment)).not_to be_attached
        end

        it 'keeps the attachment otherwise' do
          record.update!("remove_#{attachment}": '0')

          expect(record.reload.public_send(attachment)).to be_attached
        end
      end
    end
  end
end
