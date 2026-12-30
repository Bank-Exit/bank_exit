require 'test_helper'

module Addresses
  class SearchesTest < ActionDispatch::IntegrationTest
    # Geocoder results define their attributes lazily, so use value objects
    # with the same interface instead of real results.
    NominatimResult = Data.define(:display_name)
    BanDataGouvFrResult = Data.define(:data)

    test 'should search no address without query' do
      get '/addresses/search', as: :json

      assert_response :ok
      assert_equal [], response.parsed_body
    end

    test 'should list the addresses found by Nominatim' do
      search_addresses(lookup: 'nominatim', results: [NominatimResult.new(display_name: 'Paris, France')])

      assert_equal [{ 'value' => 'Paris, France', 'text' => 'Paris, France' }], response.parsed_body
    end

    test 'should list once the places with the same name' do
      names = ['Lille, Nord, France', 'Lille, Nord, France', 'Lille, Antwerp, Belgium']

      search_addresses(lookup: 'nominatim', results: names.map { NominatimResult.new(display_name: it) })

      assert_equal ['Lille, Nord, France', 'Lille, Antwerp, Belgium'], response.parsed_body.pluck('text')
    end

    test 'should list the addresses found by the BAN' do
      feature = { 'properties' => { 'label' => '1 Rue de Rivoli 75001 Paris' } }
      result = BanDataGouvFrResult.new(data: { 'features' => [feature] })

      search_addresses(lookup: 'ban_data_gouv_fr', results: [result])

      assert_equal [{ 'value' => '1 Rue de Rivoli 75001 Paris', 'text' => '1 Rue de Rivoli 75001 Paris' }],
                   response.parsed_body
    end

    test 'should list no address when nothing is found' do
      search_addresses(lookup: 'ban_data_gouv_fr', results: [])

      assert_equal [], response.parsed_body
    end

    {
      nil => :nominatim,
      'nominatim' => :nominatim,
      'ban_data_gouv_fr' => :ban_data_gouv_fr,
      'google' => :nominatim,
      'unknown' => :nominatim
    }.each do |lookup, expected_lookup|
      test "should search with #{expected_lookup} when the lookup is #{lookup.inspect}" do
        searches = search_addresses(lookup: lookup, results: [])

        assert_response :ok
        assert_equal [['Paris', { lookup: expected_lookup }]], searches
      end
    end

    { 1 => :ok, 2 => :too_many_requests }.each do |count, status|
      test "should answer #{status} to Nominatim request #{count} within a second" do
        stub_method(Rails.cache, :increment, ->(*) { count }) do
          search_addresses(lookup: 'nominatim', results: [])
        end

        assert_response status
      end
    end

    test 'should not apply the Nominatim limit to the BAN' do
      stub_method(Rails.cache, :increment, ->(*) { 2 }) do
        search_addresses(lookup: 'ban_data_gouv_fr', results: [])
      end

      assert_response :ok
    end

    private

    # @return [Array<Array>] the arguments of the Geocoder searches
    def search_addresses(lookup:, results:)
      searches = []
      search = lambda do |_original, query, **options|
        searches << [query, options]
        results
      end

      stub_method(Geocoder, :search, search) do
        get '/addresses/search', params: { q: 'Paris', lookup: lookup }.compact, as: :json
      end

      searches
    end
  end
end
