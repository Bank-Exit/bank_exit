require 'test_helper'

module Glossaries
  class TermsTest < ActionDispatch::IntegrationTest
    test 'should render the definition in the frame of the tooltip' do
      get '/fr/glossaries/terms/KYC', headers: { 'Turbo-Frame' => 'glossary-term-2' }

      assert_response :success
      assert_select 'turbo-frame#glossary-term-2 dfn', text: 'KYC'
      assert_select 'p', text: /Know Your Customer\s+Connaissance du client/
      assert_select %(a[href="/fr/glossaries#KYC"]), text: 'Voir dans le glossaire'
      assert_select 'header', count: 0
    end

    test 'should not find a term missing from the glossary' do
      get '/fr/glossaries/terms/Inconnu'

      assert_response :not_found
    end
  end
end
