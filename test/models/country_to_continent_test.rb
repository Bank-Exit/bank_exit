require 'test_helper'

class CountryToContinentTest < ActiveSupport::TestCase
  test 'should map country codes only, even the ones YAML reads as booleans' do
    assert(COUNTRY_TO_CONTINENT.keys.all?(String))
    assert_equal 'EU', COUNTRY_TO_CONTINENT['NO']
  end
end
