require 'test_helper'

module Admin
  # Upload and removal of pictures through the admin edit forms.
  class AttachmentsTest < ActionDispatch::IntegrationTest
    setup do
      sign_in_with_role(:super_admin)
    end

    {
      announcement: %i[picture],
      ecosystem_item: %i[picture],
      merchant: %i[logo banner],
      directory: %i[logo banner]
    }.each do |factory, attachments|
      attachments.each do |attachment|
        test "should upload the #{attachment} of a #{factory}" do
          record = FactoryBot.create(factory)

          update(record, factory, attachment => image)

          assert_response :redirect
          assert_predicate record.reload.public_send(attachment), :attached?
        end

        test "should remove the #{attachment} of a #{factory} and its file" do
          record = FactoryBot.create(factory, attachment => image)
          blob = record.public_send(attachment).blob

          perform_enqueued_jobs { update(record, factory, "remove_#{attachment}": '1') }

          assert_response :redirect
          assert_not_predicate record.reload.public_send(attachment), :attached?
          assert_not blob.service.exist?(blob.key)
        end

        test "should keep the #{attachment} of a #{factory} unless its removal is requested" do
          record = FactoryBot.create(factory, attachment => image)

          perform_enqueued_jobs { update(record, factory, "remove_#{attachment}": '0') }

          assert_response :redirect
          assert_predicate record.reload.public_send(attachment), :attached?
        end
      end
    end

    test 'should reject a picture which is not an image' do
      ecosystem_item = FactoryBot.create(:ecosystem_item)
      file = Rack::Test::UploadedFile.new(StringIO.new('not an image'), 'text/plain', original_filename: 'file.txt')

      update(ecosystem_item, :ecosystem_item, picture: file)

      assert_response :unprocessable_content
      assert_not_predicate ecosystem_item.reload.picture, :attached?
    end

    private

    def update(record, factory, params)
      patch "/admin/#{factory.to_s.pluralize}/#{record.to_param}", params: { factory => params }
    end

    def image
      Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/1x1.png'), 'image/png')
    end
  end
end
