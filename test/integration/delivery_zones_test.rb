require 'test_helper'

class DeliveryZonesTest < ActionDispatch::IntegrationTest
  %i[continent region department].each do |mode|
    test "should list the values of the #{mode} mode" do
      get '/en/delivery_zones/mode_values', params: { mode: mode, target: 'foo', name: 'bar' }, as: :turbo_stream

      assert_response :ok
    end
  end
end
