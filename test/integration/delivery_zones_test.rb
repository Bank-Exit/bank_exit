require 'test_helper'

class DeliveryZonesTest < ActionDispatch::IntegrationTest
  MODE_NAME = 'directory[delivery_zones_attributes][0][mode]'.freeze
  VALUE_NAME = 'directory[delivery_zones_attributes][0][value]'.freeze

  %i[continent region department].each do |mode|
    test "should list the values of the #{mode} mode" do
      get '/en/delivery_zones/mode_values', params: { mode: mode, target: 'foo', name: 'bar' }, as: :turbo_stream

      assert_response :ok
    end
  end

  {
    'world' => 'input[type="hidden"]',
    'country' => 'select',
    'city' => 'input[list^="delivery-zone-address-"]'
  }.each do |mode, selector|
    test "should name the value field of the #{mode} mode after its mode field" do
      get '/en/delivery_zones/mode_values', params: { mode: mode, target: 'foo', name: MODE_NAME }, as: :turbo_stream

      assert_select %(#{selector}[name="#{VALUE_NAME}"])
    end
  end

  test 'should redirect the HTML values of a mode to the home page' do
    get '/en/delivery_zones/mode_values', params: { mode: :region, target: 'foo', name: 'bar' }

    assert_redirected_to root_en_path
  end
end
