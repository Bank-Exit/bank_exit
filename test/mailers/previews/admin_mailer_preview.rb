class AdminMailerPreview < ActionMailer::Preview
  def send_test_email
    AdminMailer.with(user: User.new(email_address: 'admin@example.com')).send_test_email
  end
end
