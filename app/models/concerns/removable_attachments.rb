# Purges attachments on save when their `remove_<name>` attribute, set by
# a form checkbox, is true.
module RemovableAttachments
  extend ActiveSupport::Concern

  class_methods do
    # @param names [Array<Symbol>] names of `has_one_attached` attachments
    def removable_attachments(*names)
      names.each do |name|
        attr_accessor :"remove_#{name}"

        before_save -> { public_send(name).purge if remove_attachment?(name) }
      end
    end
  end

  private

  def remove_attachment?(name)
    ActiveModel::Type::Boolean.new.cast(public_send(:"remove_#{name}"))
  end
end
