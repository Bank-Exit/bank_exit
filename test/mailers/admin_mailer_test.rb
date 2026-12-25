require 'test_helper'

class AdminMailerTest < ActionMailer::TestCase
  test 'should send the test email to the user' do
    user = FactoryBot.build(:user, email_address: 'admin@example.com')

    mail = AdminMailer.with(user: user).send_test_email

    assert_equal ['admin@example.com'], mail.to
    assert_equal ['no-reply@bank-exit.org'], mail.from
  end

  test 'should write the test email in French whatever the locale' do
    user = FactoryBot.build(:user)

    I18n.with_locale(:de) do
      mail = AdminMailer.with(user: user).send_test_email

      assert_equal '[Sortie de Banque] Email de test', mail.subject
      assert_includes mail.text_part.decoded, '/fr'
    end
  end
end
