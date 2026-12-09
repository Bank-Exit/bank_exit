require 'test_helper'

class EcosystemItemTest < ActiveSupport::TestCase
  %i[name_en description_en].each do |attribute|
    test "should require #{attribute}" do
      assert_matches validate_presence_of(attribute), EcosystemItem.new
    end
  end

  test 'should accept only PNG and JPEG pictures under 1 MB' do
    assert_matches validate_content_type_of(:picture).allowing('image/png', 'image/jpeg'), EcosystemItem.new
    assert_matches validate_size_of(:picture).less_than(1.megabyte), EcosystemItem.new
  end
end
