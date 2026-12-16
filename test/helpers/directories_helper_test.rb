require 'test_helper'

class DirectoriesHelperTest < ActionView::TestCase
  test 'should show the category of a directory on several lines when too long' do
    badge = render_badge(category: 'media').at_css('span.badge')

    assert_equal I18n.t('directories_categories.media'), badge.text.squish
    assert_equal %w[badge badge-secondary], badge.classes.grep(/\Abadge/)
    assert_includes badge.classes, 'whitespace-normal'
    assert_includes badge.classes, 'mx-auto'
    assert_nil badge.at_css('svg')
  end

  test 'should show nothing without category' do
    assert_empty render_badge(category: nil).children
  end

  private

  def render_badge(attributes)
    directory = DirectoryDecorator.new(FactoryBot.build(:directory, **attributes))

    Nokogiri::HTML.fragment(directory_category_badge(directory).to_s)
  end
end
