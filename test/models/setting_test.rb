require 'test_helper'

class SettingTest < ActiveSupport::TestCase
  test 'should memoize the current setting' do
    setting = Setting.current

    assert_same setting, Setting.current
  end

  test 'should reload the current setting when Current is reset' do
    setting = Setting.current

    Current.setting_record = nil
    reloaded = Setting.current

    assert_equal setting, reloaded
    assert_not_same setting, reloaded
  end
end
