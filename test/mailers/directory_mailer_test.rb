require 'test_helper'

class DirectoryMailerTest < ActionMailer::TestCase
  test 'should send the new directory to the collective' do
    mail = new_directory_mail(proposition_from: 'foobar@example.com')

    assert_equal I18n.t('directory_mailer.send_new_directory.subject'), mail.subject
    assert_equal ['sortiedebanque@tutamail.com'], mail.to
    assert_equal ['no-reply@bank-exit.org'], mail.from
  end

  test 'should reply to the author of the new directory' do
    assert_equal ['foobar@example.com'], new_directory_mail(proposition_from: 'foobar@example.com').reply_to
  end

  test 'should not reply to an anonymous author of the new directory' do
    assert_nil new_directory_mail(proposition_from: nil).reply_to
  end

  test 'should link to the form of the new directory' do
    assert_includes new_directory_mail(proposition_from: nil).body.encoded, 'admin/directories/1/edit'
  end

  private

  def new_directory_mail(proposition_from:)
    DirectoryMailer.with(directory_id: 1, proposition_from: proposition_from).send_new_directory
  end
end
