require 'test_helper'

class DirectoryTest < ActiveSupport::TestCase
  %i[name_en description_en].each do |attribute|
    test "should require #{attribute}" do
      assert_matches validate_presence_of(attribute), Directory.new
    end
  end

  test 'should accept a known category or none' do
    assert_matches allow_values(*I18n.t('directories_categories').keys.map(&:to_s), nil).for(:category), Directory.new
    assert_not_matches allow_value('fake').for(:category), Directory.new
  end

  test 'should require a category when proposed' do
    assert_not_matches allow_value(nil).for(:category), FactoryBot.build(:directory, requested_by_user: true)
  end

  %i[logo banner].each do |attachment|
    test "should accept only a PNG or JPEG #{attachment} under 1 MB" do
      assert_matches validate_content_type_of(attachment).allowing('image/png', 'image/jpeg'), Directory.new
      assert_matches validate_size_of(attachment).less_than(1.megabyte), Directory.new
    end
  end

  test 'should search the directories by name or description' do
    with_name = FactoryBot.create(:directory, name_en: 'It is John Doe')
    with_description = FactoryBot.create(:directory, description_en: 'Here is John Doe description')
    FactoryBot.create(:directory, name_en: 'Jane Doe name')
    FactoryBot.create(:directory, description_en: 'Jane Doe description')

    assert_contains_exactly [with_name, with_description], Directory.mobility_search('john')
  end

  test 'should not treat the LIKE wildcards of the search as wildcards' do
    discount = FactoryBot.create(:directory, name_en: '100% local')
    FactoryBot.create(:directory, name_en: '100 local shops')

    assert_equal [discount], Directory.mobility_search('100%')
    assert_empty Directory.mobility_search('_')
  end

  test 'should find no directory when nothing matches the search' do
    FactoryBot.create(:directory, name_en: 'Jane Doe name')

    assert_empty Directory.mobility_search('nothing to return')
  end
end
