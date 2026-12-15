# Access to the back-office according to the role of the user.
module AdminAccessTestHelper
  extend ActiveSupport::Concern

  ROLES = User.roles.keys.map(&:to_sym).freeze

  class_methods do
    # Generates a test for each role not in `roles`, whose access is denied,
    # and one without login, which must log in. The test class tests the
    # allowed roles, as their result depends on the action.
    #
    # @example
    #   test_access_restricted_to %i[super_admin admin], 'delete a merchant' do
    #     delete "/admin/merchants/#{@merchant.to_param}"
    #   end
    def test_access_restricted_to(roles, action, &request)
      (ROLES - roles).each do |role|
        test "should not let a #{role} #{action}" do
          sign_in_with_role(role)
          run_request(request)

          assert_access_denied
        end
      end

      test "should require a login to #{action}" do
        run_request(request)

        assert_access_unauthenticated
      end
    end
  end

  # @return [User]
  def sign_in_with_role(role)
    FactoryBot.create(:user, role: role).tap { sign_in_as(it) }
  end

  def assert_access_denied
    assert_redirected_to main_app.root_path
    assert_equal I18n.t('authorization.default'), flash[:alert]
  end

  def assert_access_unauthenticated
    assert_redirected_to main_app.new_session_path
    assert_equal I18n.t('authorization.not_authenticated'), flash[:alert]
  end

  private

  # Paths of the application, even after a request to a mounted engine, whose
  # paths would otherwise be prefixed by its mount point.
  def main_app
    Rails.application.routes.url_helpers
  end

  # Runs the request given to `test_access_restricted_to` in the test.
  def run_request(request)
    instance_exec(&request)
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include AdminAccessTestHelper
end
