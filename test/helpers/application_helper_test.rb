require 'test_helper'

class ApplicationHelperTest < ActionView::TestCase
  {
    'notice' => { alert: 'alert-success', button: 'btn-success' },
    :info => { alert: 'alert-info', button: 'btn-info' },
    'warning' => { alert: 'alert-warning', button: 'btn-warning' },
    'alert' => { alert: 'alert-error', button: 'btn-error' }
  }.each do |flash_type, classes|
    test "should give the classes of a #{flash_type.inspect} flash" do
      assert_equal classes, flash_classes(flash_type)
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
