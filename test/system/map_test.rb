require 'application_system_test_case'

class MapTest < ApplicationSystemTestCase
  setup do
    FactoryBot.create(:merchant, name: 'Paris Bakery', latitude: 48.8566, longitude: 2.3522)

    visit_with_stimulus '/en/map/14/48.8566/2.3522'
  end

  test 'should toggle the popup of a merchant from its marker' do
    marker.click

    assert_selector '#map_popup', text: 'Paris Bakery'

    marker.click

    assert_no_selector '#map_popup'
  end

  test 'should restore the map when going back to it from a merchant' do
    marker.click
    within('#map_popup') { click_on 'Paris Bakery' }

    assert_selector 'h1', text: 'Paris Bakery'

    go_back

    # The page of the merchant also has a map: waits for the list of this one.
    assert_text '1 result'
    assert_current_path %r{\A/en/map/14/48\.}

    marker.click

    assert_selector '#map_popup', text: 'Paris Bakery'
  end

  test 'should center on the merchants by default when chosen in the settings' do
    Setting.current.update!(map_view: 'merchants')

    visit_with_stimulus '/en/map/14/-40/-100'

    assert_no_selector '#map [data-map-target="loader"]'
    assert_no_selector '#map .custom-pin-icon'

    visit_with_stimulus '/en/map'

    assert_selector '#map .custom-pin-icon'
    assert_current_path '/en/map'
  end

  private

  def marker
    find('#map .custom-pin-icon')
  end
end
