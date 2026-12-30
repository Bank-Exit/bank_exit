require 'application_system_test_case'

class CharacterCounterTest < ApplicationSystemTestCase
  test 'should update the counter on input event' do
    visit_with_stimulus '/en/directory/new'

    field = find('textarea[name="directory[description_en]"]')
    page.execute_script(<<~JS, field)
      const input = arguments[0];
      input.value = 'paste';
      input.dispatchEvent(new Event('input', { bubbles: true }));
    JS

    assert_selector '[data-character-counter-target="counter"]', text: '5'
  end
end
