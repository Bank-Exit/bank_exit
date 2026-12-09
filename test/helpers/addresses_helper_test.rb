require 'test_helper'

class AddressesHelperTest < ActionView::TestCase
  test 'should join the address lines with line breaks' do
    address = ['12 Rue Exemple', '75000 Paris', '🇫🇷 France']

    assert_equal '12 Rue Exemple<br>75000 Paris<br>🇫🇷 France', formatted_address(address)
  end

  test 'should join an address with fewer lines' do
    assert_equal '12 Rue Exemple<br>🇫🇷 France', formatted_address(['12 Rue Exemple', '🇫🇷 France'])
  end

  test 'should format a country with its flag and label' do
    assert_equal '🇫🇷 France', formatted_country('fr')
  end

  test 'should format a country without its flag' do
    assert_equal 'France', formatted_country('fr', show_flag: false)
  end

  test 'should format a country without its label' do
    assert_equal '🇫🇷', formatted_country('fr', show_label: false)
  end

  test 'should keep the label when both the flag and the label are disabled' do
    assert_equal 'France', formatted_country('fr', show_flag: false, show_label: false)
  end
end
