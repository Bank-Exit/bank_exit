require 'test_helper'

class AnnouncementTest < ActiveSupport::TestCase
  %i[title_en description_en].each do |attribute|
    test "should require #{attribute}" do
      assert_matches validate_presence_of(attribute), Announcement.new
    end
  end

  test 'should store its mode as an integer' do
    assert_matches define_enum_for(:mode)
      .with_values(default: 0, info: 1, success: 2, warning: 3, error: 4)
      .backed_by_column_of_type(:integer), Announcement.new
  end

  test 'should accept only PNG and JPEG pictures under 1 MB' do
    assert_matches validate_content_type_of(:picture).allowing('image/png', 'image/jpeg'), Announcement.new
    assert_matches validate_size_of(:picture).less_than(1.megabyte), Announcement.new
  end

  test 'should list only the enabled announcements' do
    enabled = FactoryBot.create(:announcement, enabled: true)
    FactoryBot.create(:announcement, enabled: false)

    assert_equal [enabled], Announcement.enabled
  end

  test 'should list only the announcements currently published' do
    published = FactoryBot.create(:announcement, published_at: 1.day.ago, unpublished_at: 1.day.from_now)
    FactoryBot.create(:announcement, published_at: 1.day.from_now)
    FactoryBot.create(:announcement, unpublished_at: 1.day.ago)

    assert_equal [published], Announcement.published
  end

  test 'should be expired when its unpublishing date is past' do
    assert_predicate FactoryBot.build(:announcement, unpublished_at: 1.day.ago), :expired?
  end

  { 'in the future' => 1.day.from_now, 'missing' => nil }.each do |description, unpublished_at|
    test "should not be expired when its unpublishing date is #{description}" do
      assert_not_predicate FactoryBot.build(:announcement, unpublished_at: unpublished_at), :expired?
    end
  end

  {
    online: { published_at: 1.day.ago, unpublished_at: 1.day.from_now },
    scheduled: { published_at: 1.day.from_now },
    expired: { published_at: 2.days.ago, unpublished_at: 1.day.ago },
    disabled: { enabled: false, unpublished_at: 1.day.ago }
  }.each do |status, attributes|
    test "should be #{status}" do
      assert_equal status, FactoryBot.build(:announcement, attributes).status
    end
  end

  test 'should be online without publication dates' do
    assert_equal :online, FactoryBot.build(:announcement).status
  end

  test 'should allow only safe link schemes in every locale' do
    announcement = FactoryBot.build(:announcement)

    I18n.available_locales.each do |locale|
      attribute = :"link_to_visit_#{Mobility.normalize_locale(locale)}"

      assert_matches allow_values(nil, '', 'https://example.com', '/fr/maps').for(attribute), announcement
      assert_not_matches allow_values('javascript:alert(1)', "java\tscript:alert(1)",
                                      'data:text/html,<script>alert(1)</script>')
        .for(attribute).with_message(:invalid_url), announcement
    end
  end
end
