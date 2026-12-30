require 'test_helper'

module Admin
  class UsersTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    setup do
      @main_administrator = FactoryBot.create(
        :user, :super_admin, id: Admin::UserPolicy::MAIN_ADMINISTRATOR_ID
      )
      @user = FactoryBot.create(:user)
    end

    test 'should not create an invalid user' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { User.count }) do
        post '/admin/users', params: { user: FactoryBot.attributes_for(:user, password: 'short') }
      end

      assert_response :unprocessable_content
    end

    test 'should not update a user with invalid attributes' do
      sign_in_with_role(:super_admin)

      patch "/admin/users/#{@user.id}", params: { user: { email_address: '' } }

      assert_response :unprocessable_content
      assert_predicate @user.reload.email_address, :present?
    end

    test 'should list the users to a super_admin' do
      FactoryBot.create(:user, :disabled)
      sign_in_with_role(:super_admin)

      get '/admin/users'

      assert_response :ok
    end

    test 'should display the new user form to a super_admin' do
      sign_in_with_role(:super_admin)

      get '/admin/users/new'

      assert_response :ok
    end

    test 'should let a super_admin create a user' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { User.count }, 1) do
        post '/admin/users', params: { user: FactoryBot.attributes_for(:user) }
      end

      assert_redirected_to admin_users_path
      assert_equal I18n.t('admin.users.create.notice'), flash[:notice]
    end

    test 'should display the form of a user to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/users/#{@user.id}/edit"

      assert_response :ok
    end

    test 'should let a super_admin update a user' do
      sign_in_with_role(:super_admin)

      patch "/admin/users/#{@user.id}", params: { user: { email_address: 'newemail@example.com' } }

      assert_redirected_to admin_users_path
      assert_equal I18n.t('admin.users.update.notice'), flash[:notice]
    end

    test 'should let a super_admin delete another user' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { User.count }, -1) { delete "/admin/users/#{@user.id}" }

      assert_redirected_to admin_users_path
      assert_equal I18n.t('admin.users.destroy.notice'), flash[:notice]
    end

    test 'should not let a super_admin delete itself' do
      user = sign_in_with_role(:super_admin)

      assert_no_difference(-> { User.count }) { delete "/admin/users/#{user.id}" }

      assert_access_denied
    end

    test 'should not let a super_admin delete the main administrator' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { User.count }) do
        delete "/admin/users/#{@main_administrator.id}"
      end

      assert_access_denied
    end

    (AdminAccessTestHelper::ROLES - ALLOWED_ROLES).each do |role|
      test "should not let a #{role} update its own role" do
        user = sign_in_with_role(role)

        patch "/admin/users/#{user.id}", params: { user: { role: :super_admin } }

        assert_access_denied
        assert_equal role.to_s, user.reload.role
      end
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the users' do
      get '/admin/users'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new user form' do
      get '/admin/users/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create a user' do
      post '/admin/users', params: { user: FactoryBot.attributes_for(:user) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of a user' do
      get "/admin/users/#{@user.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update a user' do
      patch "/admin/users/#{@user.id}", params: { user: { email_address: 'newemail@example.com' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete a user' do
      delete "/admin/users/#{@user.id}"
    end

    test_access_restricted_to ALLOWED_ROLES, 'impersonate a user' do
      post "/admin/users/#{@user.id}/impersonate"
    end

    test 'should let a super_admin impersonate a user' do
      sign_in_with_role(:super_admin)

      post "/admin/users/#{@user.id}/impersonate"

      assert_redirected_to admin_dashboard_path
    end

    test 'should not let a super_admin impersonate a disabled user' do
      sign_in_with_role(:super_admin)
      @user.update!(enabled: false)

      post "/admin/users/#{@user.id}/impersonate"

      assert_access_denied
      assert_nil session[:impersonated_user_id]
    end

    test 'should stop impersonating when the impersonated user is disabled' do
      super_admin = sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      impersonated_user.update!(enabled: false)
      get '/en'

      assert_nil session[:impersonated_user_id]
      assert_includes response.body, super_admin.email_address
      assert_not_includes response.body, back_to_true_account
    end

    test 'should stop impersonating when the true user is no longer a super_admin' do
      true_user = sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      true_user.update!(role: :admin)
      get '/en'

      assert_nil session[:impersonated_user_id]
      assert_includes response.body, true_user.email_address
      assert_not_includes response.body, back_to_true_account

      get '/admin/users'

      assert_access_denied
    end

    test 'should browse as the impersonated user' do
      super_admin = sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      get '/en'

      assert_equal impersonated_user.id, session[:impersonated_user_id]
      assert_includes response.body, back_to_true_account
      assert_includes response.body, super_admin.email_address
    end

    test 'should keep impersonating on a public page that authorizes' do
      sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)
      merchant = FactoryBot.create(:merchant)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      get "/en/merchants/#{merchant.identifier}/comments"

      assert_equal impersonated_user.id, session[:impersonated_user_id]
      assert_includes response.body, back_to_true_account
    end

    test 'should warn about the impersonation in the back-office' do
      sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      get '/en/admin/dashboard'

      assert_includes response.body, "logged in as <strong>#{impersonated_user.email_address}</strong>"
      assert_select '.drawer-content form[action$="/stop_impersonating"] button', count: 1
    end

    test 'should browse as the logged in user again when the impersonation stops' do
      sign_in_with_role(:super_admin)

      post "/admin/users/#{FactoryBot.create(:user, role: :publisher).id}/impersonate"
      post '/admin/users/stop_impersonating'

      assert_redirected_to admin_users_path

      get '/en'

      assert_nil session[:impersonated_user_id]
      assert_not_includes response.body, back_to_true_account
    end

    test 'should stop the impersonation when the logged in user logs out' do
      sign_in_with_role(:super_admin)

      post "/admin/users/#{FactoryBot.create(:user, role: :publisher).id}/impersonate"
      delete '/en/session'
      get '/en'

      assert_nil session[:impersonated_user_id]
      assert_not_includes response.body, back_to_true_account
    end

    test 'should not impersonate a user for the next user logging in after an expired session' do
      sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)
      next_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      cookies.delete('session_id')
      post '/en/session', params: { session: { email_address: next_user.email_address, password: 'password' } }
      get '/en'

      assert_nil session[:impersonated_user_id]
      assert_includes response.body, next_user.email_address
      assert_not_includes response.body, impersonated_user.email_address
    end

    test 'should not authorize a visitor as the impersonated user after an expired session' do
      sign_in_with_role(:super_admin)
      merchant = FactoryBot.create(:merchant)

      post "/admin/users/#{FactoryBot.create(:user, role: :publisher).id}/impersonate"
      cookies.delete('session_id')
      # The comments are authorized for the current user, if any.
      get "/en/merchants/#{merchant.identifier}/comments"

      assert_response :ok
      assert_nil session[:impersonated_user_id]
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'stop impersonating a user' do
      post '/admin/users/stop_impersonating'
    end

    private

    def back_to_true_account
      I18n.t('admin.pretender_message.back_to_true_account', locale: :en)
    end
  end
end
