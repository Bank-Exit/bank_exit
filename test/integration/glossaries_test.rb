require 'test_helper'

class GlossariesTest < ActionDispatch::IntegrationTest
  test 'should link each term to the articles marking it, after the badge of their type' do
    get '/fr/glossaries'

    link = css_select('#JSON a[href="/fr/projects/coinadoptionscore"]').sole

    assert_equal Project.find('coinadoptionscore').title, link.text.squish
    assert_equal 'Projet', link.previous_element.text.squish
    assert_includes css_select('#JSON').text, 'Cité dans'
  end

  test 'should not show the list of a term without articles' do
    stub_method(Glossary, :articles_by_acronym, proc { {} }) { get '/fr/glossaries' }

    assert_response :success
    assert_not_includes css_select('#JSON').text, 'Cité dans'
  end
end
