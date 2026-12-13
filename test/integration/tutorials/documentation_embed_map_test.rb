require 'test_helper'

module Tutorials
  class DocumentationEmbedMapTest < ActionDispatch::IntegrationTest
    test 'should show the iframe code without space before the map URL' do
      get '/fr/tutorials/documentation-embed-map'

      iframe_code = css_select('.select-all').map { it.text.squish }.find { it.start_with?('<iframe') }

      assert_equal '<iframe src="http://example.test/fr/map/embed" width="100%" height="100%"></iframe>', iframe_code
    end
  end
end
