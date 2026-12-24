require 'test_helper'

class SchemaDotOrgHelperTest < ActionView::TestCase
  {
    Blog => %i[blogs_url blog_url],
    Project => %i[projects_url project_url],
    Tutorial => %i[tutorials_url tutorial_url]
  }.each do |model, (index_url, article_url)|
    test "should describe the breadcrumb of a #{model.name.downcase}" do
      article = model.decorated.first
      index_name = I18n.t("application.header.#{model.name.downcase.pluralize}")

      json = schema_dot_org_breadcrumb_article(article)

      assert_equal 'https://schema.org', json[:@context]
      assert_equal 'BreadcrumbList', json[:@type]
      assert_equal [
        { '@type': 'ListItem', position: 1, item: { name: I18n.t('application.header.home'), url: root_url } },
        { '@type': 'ListItem', position: 2, item: { name: index_name, url: public_send(index_url) } },
        { '@type': 'ListItem', position: 3, item: { name: article.title, url: public_send(article_url, article) } }
      ], json[:itemListElement]
    end
  end

  test 'should describe each term of the glossary with its anchor and full titles' do
    glossaries = Glossary.load_from_yaml_file
    monero = glossaries.find { it.acronym == 'XMR' }

    json = schema_dot_org_glossary(glossaries)

    assert_equal 'DefinedTermSet', json[:@type]
    assert_equal glossaries.size, json[:hasDefinedTerm].size
    assert_equal(
      { '@type': 'DefinedTerm', name: 'XMR', description: monero.description.join(' '),
        url: glossaries_url(anchor: 'XMR'), alternateName: ['Monero'] },
      json[:hasDefinedTerm].find { it[:name] == 'XMR' }
    )
  end

  test 'should give no alternate name to a glossary term without full title' do
    json = schema_dot_org_glossary(Glossary.load_from_yaml_file)

    node = json[:hasDefinedTerm].find { it[:name] == 'Node' }

    assert_not node.key?(:alternateName)
  end
end
