require 'test_helper'

module Admin
  module Users
    class TestEmailsTest < ActionDispatch::IntegrationTest
      include ActionMailer::TestHelper

      setup do
        @user = User.find_by(id: 1) || FactoryBot.create(:user, id: 1, role: :super_admin)
      end

      test 'should only offer to send a test email to the first user' do
        sign_in_with_role(:super_admin)

        get '/en/admin/users'

        assert_select 'form[action$="/test_email"]', count: 1
        assert_select 'form[action="/admin/users/1/test_email"]', count: 1
      end

      test 'should send the test email to the first user in a job' do
        sign_in_with_role(:super_admin)

        assert_enqueued_email_with(AdminMailer, :send_test_email, params: { user: @user }) do
          send_test_email(@user)
        end

        assert_redirected_to admin_users_path
        assert_equal I18n.t('admin.users.test_emails.create.notice', email: @user.email_address), flash[:notice]
      end

      test 'should not send a test email to another user' do
        other_user = sign_in_with_role(:super_admin)

        assert_no_enqueued_emails { send_test_email(other_user) }

        assert_access_denied
      end

      test_access_restricted_to %i[super_admin], 'send a test email' do
        send_test_email(@user)
      end

      private

      def send_test_email(user)
        post "/admin/users/#{user.id}/test_email"
      end
    end
  end
end
