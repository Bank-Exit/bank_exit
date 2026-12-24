module DirectoriesHelper
  include CategoryBadgesHelper

  def directories_categories_select_helper
    I18n.t('directories_categories').map do |row|
      [row[1], row[0]]
    end
  end

  # Category of the directory, nothing without category. Without icon: its
  # translation starts with an emoji.
  #
  # @param directory [DirectoryDecorator]
  def directory_category_badge(directory)
    return if directory.category.blank?

    category_badge(directory.friendly_category, color: 'badge-secondary', centered: true)
  end

  # @param association [Symbol] a key of {Directory::MAX_NESTED_RECORDS}
  # @return [String] shown in the proposal form
  def nested_records_limit(association)
    t(association, scope: 'proposals.limits', count: Directory::MAX_NESTED_RECORDS.fetch(association))
  end

  def directories_referer_path
    session[:directories_referer_url].presence || directories_path
  end

  def directories_as_grid?
    session[:directories_display] == 'grid'
  end
end
