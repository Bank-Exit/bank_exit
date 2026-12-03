# Purges attachments when their `remove_<name>` attribute, set by a form
# checkbox, is true.
#
# The purge only happens once the record is saved and its transaction
# committed, so that a failed save never deletes the file.
module RemovableAttachments
  extend ActiveSupport::Concern

  class_methods do
    # @param names [Array<Symbol>] names of `has_one_attached` attachments
    def removable_attachments(*names)
      names.each do |name|
        attr_accessor :"remove_#{name}"

        after_save_commit -> { purge_requested_attachment(name) }, if: -> { remove_attachment?(name) }
      end
    end
  end

  private

  def remove_attachment?(name)
    ActiveModel::Type::Boolean.new.cast(public_send(:"remove_#{name}"))
  end

  # Resets the request first, as purging touches and saves the record again.
  def purge_requested_attachment(name)
    public_send(:"remove_#{name}=", nil)
    public_send(name).purge_later
  end
end
