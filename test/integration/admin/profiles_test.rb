require 'test_helper'

module Admin
  class ProfilesTest < ActionDispatch::IntegrationTest
    AdminAccessTestHelper::ROLES.each do |role|
      test "should display the profile form to a #{role}" do
        sign_in_with_role(role)

        get '/admin/profile/edit'

        assert_response :ok
      end

      test "should let a #{role} update its profile" do
        user = sign_in_with_role(role)

        patch '/admin/profile',
              params: { user: { email_address: 'newemail@example.com', password_challenge: 'password' } }

        assert_equal 'newemail@example.com', user.reload.email_address
        assert_redirected_to admin_root_path
        assert_equal I18n.t('admin.profiles.update.notice'), flash[:notice]
      end
    end

    test 'should explain that the current password is always required' do
      sign_in_with_role(:admin)

      get '/admin/profile/edit'

      assert_includes response.parsed_body.text, I18n.t('admin.profiles.edit.password_challenge_hint')
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display the profile form' do
      get '/admin/profile/edit'
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'update the profile' do
      patch '/admin/profile',
            params: { user: { email_address: 'newemail@example.com', password_challenge: 'password' } }
    end

    test 'should log out the other sessions when the password changes' do
      user = sign_in_with_role(:admin)
      other_session = user.sessions.create!

      change_password

      assert_redirected_to admin_root_path
      assert_not Session.exists?(other_session.id)
    end

    test 'should keep the current session logged in when the password changes' do
      sign_in_with_role(:admin)

      change_password
      get '/admin/profile/edit'

      assert_response :ok
    end

    {
      'without the current password' => {},
      'with a wrong current password' => { password_challenge: 'wrong password' }
    }.each do |description, challenge|
      test "should not update the profile #{description}" do
        user = sign_in_with_role(:admin)

        patch '/admin/profile', params: { user: { email_address: 'newemail@example.com', **challenge } }

        assert_not_equal 'newemail@example.com', user.reload.email_address
        assert_response :unprocessable_content
        assert_includes response.parsed_body.text, I18n.t('errors.messages.invalid')
      end
    end

    test 'should update the true user profile while impersonating' do
      true_user = sign_in_with_role(:super_admin)
      impersonated_user = FactoryBot.create(:user, role: :publisher)

      post "/admin/users/#{impersonated_user.id}/impersonate"
      patch '/admin/profile', params: {
        user: { email_address: 'newemail@example.com', password_challenge: 'password' }
      }

      assert_equal 'newemail@example.com', true_user.reload.email_address
      assert_not_equal 'newemail@example.com', impersonated_user.reload.email_address
      assert_redirected_to admin_root_path

      get '/admin/profile/edit'

      assert_select "input[name='user[email_address]'][value='newemail@example.com']"
    end

    private

    def change_password
      patch '/admin/profile', params: {
        user: { password: 'new password', password_confirmation: 'new password', password_challenge: 'password' }
      }
    end
  end
end
