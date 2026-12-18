require 'test_helper'

class FindableTest < ActiveSupport::TestCase
  test 'should find the articles whose title matches the query' do
    assert_includes search('cryptocurrency payments'), 'accounting'
  end

  test 'should find the articles whose content matches the query' do
    assert_includes search('spreadsheet'), 'accounting'
  end

  test 'should find no article when nothing matches the query' do
    assert_empty search('zzz-no-article-zzz')
  end

  test 'should not render the articles again on the next searches' do
    search('warm up the cache')

    assert_equal 0, count_calls(ApplicationController.renderer, :render) { search('spreadsheet') }
  end

  test 'should find all the records of the identifiers, in the order of their file' do
    coins = I18n.with_locale(:en) { Coin.find_all(%w[bitcoin unknown monero]) }

    assert_equal %w[monero bitcoin], coins.map(&:identifier)
  end

  test 'should decorate all the records found' do
    tutorials = I18n.with_locale(:en) { Tutorial.find_all(%w[accounting], decorate: true) }

    assert_equal [TutorialDecorator], tutorials.map(&:class)
  end

  private

  # @return [Array<String>] the identifiers of the tutorials found
  def search(query)
    I18n.with_locale(:en) { Tutorial.by_query(query).map(&:identifier) }
  end
end
