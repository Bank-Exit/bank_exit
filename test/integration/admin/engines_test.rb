require 'test_helper'

module Admin
  # Engines mounted in the admin, reserved to the super admins.
  class EnginesTest < ActionDispatch::IntegrationTest
    { 'jobs' => '/admin/jobs', 'analytics' => '/admin/analytics' }.each do |engine, path|
      test "should display the #{engine} to a super_admin" do
        sign_in_with_role(:super_admin)

        get path

        assert_response :ok
      end

      test_access_restricted_to %i[super_admin], "display the #{engine}" do
        get path
      end
    end
  end
end
