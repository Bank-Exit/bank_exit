require 'test_helper'

class AnnouncementsHelperTest < ActionView::TestCase
  test 'should detect an external URL' do
    assert announcement_external_link?('https://example.test/page')
  end

  test 'should detect an external URL in uppercase' do
    assert announcement_external_link?('HTTP://EXAMPLE.TEST')
  end

  test 'should not consider a bank-exit.org URL as external' do
    assert_not announcement_external_link?('https://bank-exit.org/fr/maps')
  end

  test 'should not consider a relative path as external' do
    assert_not announcement_external_link?('/fr/maps')
  end
end
