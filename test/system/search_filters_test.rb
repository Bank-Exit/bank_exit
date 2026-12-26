require 'application_system_test_case'

class SearchFiltersTest < ApplicationSystemTestCase
  test 'should filter the merchants by a country chosen with the keyboard' do
    FactoryBot.create(:merchant, name: 'Berlin Bakery', country: 'DE')
    FactoryBot.create(:merchant, name: 'Paris Bakery', country: 'FR')

    visit_with_stimulus '/en/countries'
    press [:control, 'k']

    within '#search_modal' do
      # The first results must not replace the filtered ones.
      assert_text 'Paris Bakery'

      field = find('input[role="combobox"]')
      field.send_keys 'country:ger'

      assert_selector '[role="option"][aria-selected="true"]', text: 'Germany'

      field.send_keys :enter

      assert_equal 'country:DE ', field.value
      assert_no_text 'Paris Bakery'
      assert_text 'Berlin Bakery'
    end
  end
end
