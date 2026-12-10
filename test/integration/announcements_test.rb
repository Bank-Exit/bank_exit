require 'test_helper'

class AnnouncementsTest < ActionDispatch::IntegrationTest
  test 'should display the picture of an announcement' do
    FactoryBot.create(:announcement, locale: 'en',
                                     picture: Rack::Test::UploadedFile.new(file_fixture('1x1.png'), 'image/png'))

    get '/en/announcements'

    assert_select 'img[alt="Announcement picture"]'
  end

  {
    'https://example.com/news' => ['https://example.com/news', true],
    '/en/map' => ['See', false]
  }.each do |url, (text, new_tab)|
    test "should link an announcement to #{url}" do
      FactoryBot.create(:announcement, locale: 'en', link_to_visit: url)

      get '/en/announcements'

      link = css_select(%(a[href="#{url}"][data-action~="click->announcement#openLink:prevent"])).sole

      assert_equal text, link.text.squish
      assert_equal new_tab, link['target'] == '_blank'
    end
  end
end
