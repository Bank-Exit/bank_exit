require 'test_helper'

class SearchesTest < ActionDispatch::IntegrationTest
  setup do
    FactoryBot.create(:directory, name: 'Monero')
    FactoryBot.create_list(:merchant, 33, name: 'Monero')
  end

  test 'should display the second page of results' do
    get '/en/search', params: { query: 'Monero', page: 2 }

    assert_response :ok
    assert_equal '33 results', results_summary
  end

  test 'should display the first page of results with a blank page' do
    get '/en/search', params: { query: 'Monero', page: '' }

    assert_response :ok
  end

  test 'should display the second page of results as a Turbo Stream' do
    get '/en/search', params: { query: 'Monero', page: 2 }, as: :turbo_stream

    assert_response :ok
  end

  test 'should count the results for screen readers' do
    get '/en/search', params: { query: 'zzz-no-result-zzz' }

    assert_equal 'No results', results_summary
  end

  test 'should not count the results without query' do
    get '/en/search'

    assert_empty css_select('[data-research-target="summary"]')
  end

  private

  def results_summary
    css_select('[data-research-target="summary"]').sole.text.squish
  end
end
