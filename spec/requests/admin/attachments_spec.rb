require 'rails_helper'

# Upload and removal of pictures through the admin edit forms.
RSpec.describe 'Admin attachments' do
  include_context 'with user role', :super_admin

  let(:image) { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/1x1.png'), 'image/png') }

  {
    announcement: %i[picture],
    ecosystem_item: %i[picture],
    merchant: %i[logo banner],
    directory: %i[logo banner]
  }.each do |factory, attachments|
    attachments.each do |attachment|
      describe "PATCH /admin/#{factory.to_s.pluralize}/:id #{attachment}" do
        subject(:action) do
          patch "/admin/#{factory.to_s.pluralize}/#{record.to_param}", params: { factory => params }
        end

        context 'when uploading a picture' do
          let(:record) { create factory }
          let(:params) { { attachment => image } }

          it 'attaches it', :aggregate_failures do
            action

            expect(response).to have_http_status :redirect
            expect(record.reload.public_send(attachment)).to be_attached
          end
        end

        context 'when removal is requested' do
          let!(:record) { create factory, attachment => image }
          let!(:blob) { record.public_send(attachment).blob }
          let(:params) { { "remove_#{attachment}": '1' } }

          it 'removes the picture and its file', :aggregate_failures do
            perform_enqueued_jobs { action }

            expect(response).to have_http_status :redirect
            expect(record.reload.public_send(attachment)).not_to be_attached
            expect(blob.service.exist?(blob.key)).to be false
          end
        end

        context 'when removal is not requested' do
          let!(:record) { create factory, attachment => image }
          let(:params) { { "remove_#{attachment}": '0' } }

          it 'keeps the picture', :aggregate_failures do
            perform_enqueued_jobs { action }

            expect(response).to have_http_status :redirect
            expect(record.reload.public_send(attachment)).to be_attached
          end
        end
      end
    end
  end

  describe 'PATCH /admin/ecosystem_items/:id with an invalid picture' do
    subject!(:action) do
      patch "/admin/ecosystem_items/#{ecosystem_item.id}", params: { ecosystem_item: { picture: file } }
    end

    let(:ecosystem_item) { create :ecosystem_item }
    let(:file) { Rack::Test::UploadedFile.new(StringIO.new('not an image'), 'text/plain', original_filename: 'file.txt') }

    it 'rejects it', :aggregate_failures do
      expect(response).to have_http_status :unprocessable_content
      expect(ecosystem_item.reload.picture).not_to be_attached
    end
  end
end
