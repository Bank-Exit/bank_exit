module MailerTestHelper
  include ActiveJob::TestHelper

  # Asserts that the block enqueues the email, whatever its arguments.
  def assert_enqueued_mail(mailer, method_name, &)
    assert_difference(-> { enqueued_mails(mailer, method_name) }, 1, &)
  end

  def assert_no_enqueued_mail(mailer, method_name, &)
    assert_no_difference(-> { enqueued_mails(mailer, method_name) }, &)
  end

  private

  def enqueued_mails(mailer, method_name)
    enqueued_jobs.count do |job|
      job[:job] == mailer.delivery_job && job[:args].first(2) == [mailer.name, method_name.to_s]
    end
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include MailerTestHelper
end
