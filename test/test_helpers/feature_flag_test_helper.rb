module FeatureFlagTestHelper
  # Enables or disables a feature of the {Setting} while the block runs.
  def with_feature(key, enabled)
    original = Setting.current["#{key}_enabled"]
    Setting.current.update!("#{key}_enabled": enabled)
    yield
  ensure
    Setting.current.update!("#{key}_enabled": original)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include FeatureFlagTestHelper

  # Created by the migration in the other environments: the test database is
  # loaded from the schema. The memoized row is reset around each test.
  setup do
    Current.setting_record = nil
    FactoryBot.create(:setting)
  end

  teardown { Current.setting_record = nil }
end
