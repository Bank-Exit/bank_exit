require 'test_helper'

class ImagesHelperTest < ActionView::TestCase
  test 'should show the image on the light theme and its dark variant on the dark one' do
    html = Nokogiri::HTML.fragment(themed_image_tag('projects/map/banner.jpg', alt: '', class: 'size-full'))
    light, dark = html.css('img')

    assert_match %r{projects/map/banner(?!-dark)}, light['src']
    assert_includes dark['src'], 'projects/map/banner-dark'
    assert_equal ['size-full dark:hidden', 'size-full hidden dark:block'], [light['class'], dark['class']]
    assert_equal %w[lazy lazy], [light['loading'], dark['loading']]
  end

  test 'should show the image alone without dark variant' do
    html = Nokogiri::HTML.fragment(themed_image_tag('tutorials/crash-course/logo.png', alt: ''))

    assert_includes html.css('img').sole['src'], 'tutorials/crash-course/logo'
    assert_nil html.css('img').sole['loading']
  end
end
