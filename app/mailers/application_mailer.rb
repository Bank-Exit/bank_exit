class ApplicationMailer < ActionMailer::Base
  default from: 'no-reply@bank-exit.org',
          to: 'sortiedebanque@tutamail.com'

  layout 'mailer'

  self.delivery_job = MailDeliveryJob

  private

  # Stores a text copy of the mail, as a backup while the SMTP configuration
  # does not work.
  #
  # @param assigns [Hash] instance variables of the text template
  def store_text_copy(**assigns)
    EmailAsTextFile.call("#{mailer_name}/#{action_name}", assigns)
  end
end
