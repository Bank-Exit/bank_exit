class AdminMailer < ApplicationMailer
  # Sent from the admin to check the configuration of the mailer. No text copy
  # is stored: only the delivery matters.
  #
  # Always in French, whatever the language of the admin.
  def send_test_email
    I18n.with_locale(:fr) { mail to: params[:user].email_address }
  end
end
