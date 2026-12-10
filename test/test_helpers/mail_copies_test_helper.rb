# Writes the text copies of the mails (see `EmailAsTextFile`) in a temporary
# folder of each test, so that the tests never write in `storage/` and the
# tests running in parallel neither share nor remove the copies of another.
module MailCopiesTestHelper
  extend ActiveSupport::Concern

  included do
    setup do
      @original_mail_copies_folder = EmailAsTextFile.root_folder
      EmailAsTextFile.root_folder = Pathname(Dir.tmpdir).join("mail_copies-#{SecureRandom.hex}")
    end

    teardown do
      FileUtils.rm_rf(EmailAsTextFile.root_folder)
      EmailAsTextFile.root_folder = @original_mail_copies_folder
    end
  end

  # @return [Array<String>] the names of the copies of the mails of the mailer
  def mail_copies(mailer)
    folder = EmailAsTextFile.root_folder.join(mailer.name.underscore)

    folder.exist? ? folder.children.map { it.basename.to_s } : []
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include MailCopiesTestHelper
end
