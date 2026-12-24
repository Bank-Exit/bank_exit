require 'test_helper'

module Admin
  class DashboardsTest < ActionDispatch::IntegrationTest
    setup do
      FactoryBot.create_list(:merchant, 2, bitcoin: true, monero: true)
      FactoryBot.create(:merchant, country: 'FR', category: 'restaurant')
      FactoryBot.create(:merchant, country: 'FR', june: true)
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should display the dashboard to a #{role}" do
        sign_in_with_role(role)

        get '/admin/dashboard'

        assert_response :ok
      end
    end

    test 'should only show the icons of the sidebar until it is expanded' do
      sign_in_with_role(:admin)

      get '/admin/dashboard'

      assert_select '#admin_sidebar_expanded:not([checked])'

      cookies['admin_sidebar_expanded'] = 'true'
      get '/admin/dashboard'

      assert_select '#admin_sidebar_expanded[checked]'
    end

    test 'should show the environment ribbon in the back-office when the feature is enabled' do
      sign_in_with_role(:admin)

      with_feature(:ribbon, true) { get '/admin/dashboard' }

      assert_select '#ribbon .env', text: 'Test'
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display the dashboard' do
      get '/admin/dashboard'
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should display the dashboard at the root of the admin to a #{role}" do
        sign_in_with_role(role)

        get '/admin'

        assert_response :ok
      end
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display the root of the admin' do
      get '/admin'
    end

    test 'should log out a user disabled since the login' do
      user = sign_in_with_role(:admin)
      # Skips the callbacks, as for an account disabled before they existed.
      user.update_column(:enabled, false)

      get '/admin/dashboard'

      assert_access_unauthenticated
    end

    test 'should log out an expired session' do
      user = sign_in_with_role(:admin)
      user.sessions.update_all(created_at: (Session::DURATION + 1.minute).ago)

      get '/admin/dashboard'

      assert_access_unauthenticated
    end

    test 'should open the language dropdown upwards from the footer' do
      sign_in_with_role(:admin)

      get '/admin/dashboard'

      assert_includes response.parsed_body.at_css('footer #popover-language')['class'], 'dropdown-top'
    end
  end
end
