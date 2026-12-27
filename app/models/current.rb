class Current < ActiveSupport::CurrentAttributes
  attribute :session
  # Internal storage for `Setting.current`.
  attribute :setting_record
  delegate :user, to: :session, allow_nil: true
end
