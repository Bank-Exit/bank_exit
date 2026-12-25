module Admin
  module Users
    class TestEmailsController < BaseController
      # @route POST /admin/users/:user_id/test_email (admin_user_test_email)
      def create
        user = User.find(params.expect(:user_id))
        authorize! user, to: :send_test_email?

        # Sent in a job, as every mail of the site, to check the queue as well.
        AdminMailer.with(user: user).send_test_email.deliver_later

        redirect_to admin_users_path, notice: t('.notice', email: user.email_address)
      end
    end
  end
end
