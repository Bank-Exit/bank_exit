require 'application_system_test_case'

class ThemeShortcutTest < ApplicationSystemTestCase
  test 'should only switch the theme once the shortcuts are enabled, outside the fields' do
    light_theme = %(html[data-theme="#{Setting::LIGHT_THEME_NAME}"])

    visit_with_stimulus '/en/countries'
    press 't'

    assert_no_selector 'html[data-theme]'

    press [:shift, 'h']
    press 't'

    assert_selector light_theme

    press [:control, 'k']
    find('#search_modal input[role="combobox"]').send_keys 't'

    assert_selector light_theme

    refresh

    assert_selector light_theme
  end

  test 'should cycle from light to dark to auto' do
    dark_theme = %(html[data-theme="#{Setting::DARK_THEME_NAME}"])

    visit_with_stimulus '/en/countries'
    press [:shift, 'h']
    press 't'
    press 't'

    assert_selector dark_theme

    press 't'

    assert_no_selector 'html[data-theme]'
  end
end
