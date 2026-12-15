require 'test_helper'

class ApplicationHelperTest < ActionView::TestCase
  {
    'notice' => 'alert-success',
    :info => 'alert-info',
    'warning' => 'alert-warning',
    'alert' => 'alert-error',
    'unknown' => 'alert-error'
  }.each do |flash_type, alert_class|
    test "should give the alert class of a #{flash_type.inspect} flash" do
      assert_equal alert_class, flash_classes(flash_type)
    end
  end

  [
    'http://foobar.test',
    'https://foobar.test',
    'www.foobar.test',
    'http://www.foobar.test',
    'https://www.foobar.test',
    'https://www.foobar.test/',
    'https://www.foobar.test/?foo=bar'
  ].each do |url|
    test "should display #{url} as its host" do
      assert_equal 'foobar.test', display_url(url)
    end
  end

  test 'should not display a URL with an invalid UTF-8 encoding' do
    assert_nil display_url("https://www.facebook.com/ขนมจีนสด-กู่ทอง-อร่อยที่สุด\xE0")
  end
end
