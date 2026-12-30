require 'application_system_test_case'

class ContactPickerTest < ApplicationSystemTestCase
  test 'should hide and disable unselected contacts until selection' do
    visit_with_stimulus '/en/merchant_proposals/new'

    assert_selector '[data-role="facebook"]', visible: :hidden
    assert_selector '[data-role="facebook"] input[disabled]', visible: :hidden

    page.execute_script(<<~JS)
      document.querySelector('[data-controller="contact-picker"]').closest('details').open = true;
    JS
    find('button[value="facebook"]').click

    assert_selector '[data-role="facebook"]', visible: :visible
    assert_selector '[data-role="facebook"] input:not([disabled])', visible: :visible
  end
end
