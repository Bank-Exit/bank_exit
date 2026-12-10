require 'test_helper'

class MerchantMailerTest < ActionMailer::TestCase
  test 'should send the new merchant to the collective' do
    mail = new_merchant_mail

    assert_equal I18n.t('merchant_mailer.send_new_merchant.subject'), mail.subject
    assert_equal ['sortiedebanque@tutamail.com'], mail.to
    assert_equal ['no-reply@bank-exit.org'], mail.from
    assert_equal ['foobar@example.com'], mail.reply_to
  end

  test 'should describe the new merchant' do
    assert_includes new_merchant_mail.body.encoded, 'Great merchant XMR'
  end

  test 'should send the report of a merchant to the collective' do
    mail = report_merchant_mail

    assert_equal I18n.t('merchant_mailer.send_report_merchant.subject'), mail.subject
    assert_equal ['sortiedebanque@tutamail.com'], mail.to
    assert_equal ['no-reply@bank-exit.org'], mail.from
  end

  test 'should describe the report of a merchant' do
    assert_includes report_merchant_mail.body.encoded, 'Lorem ipsum error on coins'
  end

  test 'should keep a text copy of the report of a merchant' do
    freeze_time

    report_merchant_mail.subject

    assert_equal ["#{Time.current.to_fs(:number)}_send_report_merchant.txt"], mail_copies(MerchantMailer)
  end

  private

  def new_merchant_mail
    merchant_proposal = FactoryBot.build(:merchant_proposal, name: 'Great merchant XMR',
                                                             proposition_from: 'foobar@example.com')

    MerchantMailer.with(data: merchant_proposal.to_osm, proposition_from: 'foobar@example.com').send_new_merchant
  end

  def report_merchant_mail
    MerchantMailer.with(merchant: FactoryBot.create(:merchant), description: 'Lorem ipsum error on coins')
                  .send_report_merchant
  end
end
