require 'test_helper'

module Admin
  # Engines mounted in the admin, reserved to the super admins.
  class EnginesTest < ActionDispatch::IntegrationTest
    { 'jobs' => '/admin/jobs', 'analytics' => '/admin/analytics' }.each do |engine, path|
      test "should display the #{engine} to a super_admin" do
        sign_in_with_role(:super_admin)

        with_feature(:analytics, true) { get path }

        assert_response :ok
      end

      test_access_restricted_to %i[super_admin], "display the #{engine}" do
        with_feature(:analytics, true) { get path }
      end
    end

    test 'should not display the analytics to a super_admin when they are disabled' do
      sign_in_with_role(:super_admin)

      with_feature(:analytics, false) { get '/admin/analytics' }

      assert_access_denied
    end
  end
end
