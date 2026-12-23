# Sends the mails without logging their arguments, which hold personal data
# such as the email of the visitor (`proposition_from`).
class MailDeliveryJob < ActionMailer::MailDeliveryJob
  self.log_arguments = false
end
