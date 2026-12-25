require 'test_helper'

module Admin
  # The lists also answer to their filters with a Turbo Stream, which must not
  # replace the page displayed after a form.
  class FormRedirectsTest < ActionDispatch::IntegrationTest
    setup do
      sign_in_with_role(:super_admin)
    end

    test 'should display the list and the notice after the creation of a directory' do
      post '/en/admin/directory', params: { directory: FactoryBot.attributes_for(:directory) }, headers: turbo_headers

      assert_list_with_notice '/en/admin/directory', 'admin.directories.create.notice'
    end

    test 'should display the list and the notice after the update of a directory' do
      directory = FactoryBot.create(:directory)

      patch "/en/admin/directory/#{directory.id}", params: { directory: { name_en: 'New name' } },
                                                   headers: turbo_headers

      assert_list_with_notice '/en/admin/directory', 'admin.directories.update.notice'
    end

    test 'should display the list and the notice after the update of a merchant' do
      merchant = FactoryBot.create(:merchant)

      patch "/en/admin/merchants/#{merchant.to_param}", params: { merchant: { remove_logo: '1' } },
                                                        headers: turbo_headers

      assert_list_with_notice '/en/admin/merchants', 'admin.merchants.update.notice'
    end

    test 'should display the list and the notice after the deletion of a comment' do
      comment = FactoryBot.create(:comment)

      delete "/en/admin/comments/#{comment.id}", headers: turbo_headers

      assert_list_with_notice '/en/admin/comments', 'admin.comments.destroy.notice'
    end

    test 'should display the list and the notice after the update of a sync' do
      merchant_sync = FactoryBot.create(:merchant_sync, :success)

      patch "/en/admin/merchant_syncs/#{merchant_sync.id}", params: { merchant_sync: { notes: 'Checked' } },
                                                            headers: turbo_headers

      assert_list_with_notice '/en/admin/merchant_syncs', 'admin.merchant_syncs.update.notice'
    end

    test 'should filter a list with a Turbo Stream once the notice is displayed' do
      post '/en/admin/directory', params: { directory: FactoryBot.attributes_for(:directory) }, headers: turbo_headers
      follow_redirect!(headers: turbo_headers)

      get '/en/admin/directory', params: { spotlight: '1' }, headers: turbo_headers

      assert_equal Mime[:turbo_stream], response.media_type
    end

    private

    # As sent by Turbo with a form, then with the redirect it follows. Not a
    # constant: `follow_redirect!` adds the referer to it.
    def turbo_headers
      { 'Accept' => "#{Mime[:turbo_stream]}, text/html, application/xhtml+xml" }
    end

    def assert_list_with_notice(path, notice)
      assert_redirected_to path

      follow_redirect!(headers: turbo_headers)

      assert_equal 'text/html', response.media_type
      assert_select '#flashes', text: /#{Regexp.escape(I18n.t(notice, locale: :en))}/
    end
  end
end
