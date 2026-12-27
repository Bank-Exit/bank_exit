require 'test_helper'

class CommentMailerTest < ActionMailer::TestCase
  setup do
    comment = FactoryBot.create(:comment, flag_reason: :spam)
    @mail = CommentMailer.with(comment: comment, description: 'Lorem ipsum spam').send_report_comment
  end

  test 'should send the report of a comment to the collective' do
    assert_equal I18n.t('comment_mailer.send_report_comment.subject'), @mail.subject
    assert_equal ['sortiedebanque@tutamail.com'], @mail.to
    assert_equal ['no-reply@bank-exit.org'], @mail.from
  end

  test 'should describe the report of a comment' do
    assert_includes @mail.body.encoded, 'Lorem ipsum spam'
    assert_includes @mail.body.encoded, I18n.t('activerecord.attributes.comment.flag_reasons.spam')
  end

  test 'should display the public identifier of a reported merchant' do
    merchant = FactoryBot.create(:merchant, identifier: '123', original_identifier: 'way/123')
    comment = FactoryBot.create(:comment, commentable: merchant, flag_reason: :spam)

    mail = CommentMailer.with(comment: comment, description: 'Lorem ipsum spam').send_report_comment

    [mail.html_part, mail.text_part].each do |part|
      assert_includes part.decoded, '#123~'
    end
  end

  test 'should link to the directory of the reported comment' do
    directory = FactoryBot.create(:directory)
    comment = FactoryBot.create(:comment, commentable: directory, flag_reason: :spam)

    mail = CommentMailer.with(comment: comment, description: 'Lorem ipsum spam').send_report_comment

    [mail.html_part, mail.text_part].each do |part|
      assert_includes part.decoded, directory.name
      assert_includes part.decoded, "/directory/#{directory.to_param}"
      assert_not_includes part.decoded, 'OpenStreetMap'
    end
  end

  test 'should keep a text copy of the report of a comment' do
    freeze_time

    @mail.subject

    assert_equal ["#{Time.current.to_fs(:number)}_send_report_comment.txt"], mail_copies(CommentMailer)
  end
end
