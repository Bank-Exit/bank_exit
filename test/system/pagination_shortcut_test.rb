require 'application_system_test_case'

class PaginationShortcutTest < ApplicationSystemTestCase
  test 'should browse the pages with the keyboard' do
    FactoryBot.create_list(:merchant, CountriesController::MERCHANTS_PER_PAGE, name: 'Bakery', country: 'FR')
    FactoryBot.create(:merchant, name: 'Zebra', country: 'FR')

    visit_with_stimulus '/en/countries/fr'

    assert_no_text 'Zebra'

    press %i[control right]

    assert_text 'Zebra'

    press %i[control left]

    assert_no_text 'Zebra'
    assert_text 'Bakery'
  end
end
