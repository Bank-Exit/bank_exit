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

  test 'should allow only safe link schemes' do
    item = FactoryBot.build(:ecosystem_item)

    assert_matches allow_values(nil, '', 'https://example.com', 'http://example.com', '/fr/ecosystem').for(:url),
                   item
    assert_not_matches allow_values('javascript:alert(1)', " \tjavascript:alert(1)", "java\nscript:alert(1)",
                                    'data:text/html,<script>alert(1)</script>', 'vbscript:msgbox(1)',
                                    'ftp://example.com').for(:url).with_message(:invalid_url),
                       item
  end
end
