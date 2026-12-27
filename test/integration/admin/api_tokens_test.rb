require 'test_helper'

module Admin
  class APITokensTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    setup do
      @api_token = FactoryBot.create(:api_token)
    end

    test 'should not create an invalid API token' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { APIToken.count }) do
        post '/admin/api_tokens', params: { api_token: { name: '' } }
      end

      assert_response :unprocessable_content
    end

    test 'should not update an API token with invalid attributes' do
      sign_in_with_role(:super_admin)

      patch "/admin/api_tokens/#{@api_token.id}", params: { api_token: { name: '' } }

      assert_response :unprocessable_content
      assert_predicate @api_token.reload.name, :present?
    end

    test 'should list the API tokens to a super_admin' do
      FactoryBot.create_list(:api_token, 3)
      FactoryBot.create(:api_token, :expired)
      sign_in_with_role(:super_admin)

      get '/admin/api_tokens'

      assert_response :ok
    end

    { nil => 'Enabled 1', 'expired' => 'Expired 2', 'disabled' => 'Disabled 3' }.each do |status, tab|
      test "should list only the API tokens of the tab #{tab}" do
        FactoryBot.create_list(:api_token, 2, :expired)
        FactoryBot.create_list(:api_token, 3, enabled: false)
        sign_in_with_role(:super_admin)

        get '/en/admin/api_tokens', params: { status: status }.compact

        assert_equal tab, css_select('.tab[aria-current="page"]').text.squish
        assert_select 'tbody tr', count: tab[/\d+/].to_i
      end
    end

    test 'should go to the tab of a disabled API token' do
      sign_in_with_role(:super_admin)

      patch "/en/admin/api_tokens/#{@api_token.id}", params: { api_token: { enabled: '0' } }

      assert_redirected_to '/en/admin/api_tokens?status=disabled'
    end

    test 'should display the new API token form to a super_admin' do
      sign_in_with_role(:super_admin)

      get '/admin/api_tokens/new'

      assert_response :ok
    end

    test 'should let a super_admin create an API token' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { APIToken.count }, 1) do
        post '/admin/api_tokens', params: { api_token: FactoryBot.attributes_for(:api_token) }
      end

      assert_redirected_to admin_api_tokens_path
      assert_equal I18n.t('admin.api_tokens.create.notice'), flash[:notice]
    end

    test 'should display an API token to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/api_tokens/#{@api_token.id}", as: :turbo_stream

      assert_response :ok
      assert_includes response.body, @api_token.token
    end

    test 'should display the form of an API token to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/api_tokens/#{@api_token.id}/edit"

      assert_response :ok
    end

    test 'should let a super_admin update an API token' do
      sign_in_with_role(:super_admin)

      patch "/admin/api_tokens/#{@api_token.id}", params: { api_token: { name: 'Name updated' } }

      assert_redirected_to admin_api_tokens_path
      assert_equal I18n.t('admin.api_tokens.update.notice'), flash[:notice]
    end

    test 'should let a super_admin delete an API token' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { APIToken.count }, -1) { delete "/admin/api_tokens/#{@api_token.id}" }

      assert_redirected_to admin_api_tokens_path
      assert_equal I18n.t('admin.api_tokens.destroy.notice'), flash[:notice]
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the API tokens' do
      get '/admin/api_tokens'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new API token form' do
      get '/admin/api_tokens/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create an API token' do
      post '/admin/api_tokens', params: { api_token: FactoryBot.attributes_for(:api_token) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display an API token' do
      get "/admin/api_tokens/#{@api_token.id}", as: :turbo_stream
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of an API token' do
      get "/admin/api_tokens/#{@api_token.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update an API token' do
      patch "/admin/api_tokens/#{@api_token.id}", params: { api_token: { name: 'Name updated' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete an API token' do
      delete "/admin/api_tokens/#{@api_token.id}"
    end
  end
end
