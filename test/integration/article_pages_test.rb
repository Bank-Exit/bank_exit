require 'test_helper'

# Show page of the `Article` subclasses, set by the `Articlable` concern.
class ArticlePagesTest < ActionDispatch::IntegrationTest
  setup do
    FactoryBot.create(:merchant, country: 'FR')
  end

  [Blog, Project, Tutorial].each do |model|
    folder = model.name.underscore.pluralize

    test "should set the title of the #{model.name.downcase} page" do
      article = articles(model).second

      get "/en/#{folder}/#{article.identifier}"

      # meta-tags truncates long titles
      assert_match(/\A#{Regexp.escape(article.title.first(40))}/, css_select('head title').sole.text)
    end

    test "should share the #{model.name.downcase} link by email" do
      article = articles(model).second

      get "/en/#{folder}/#{article.identifier}"

      assert_includes CGI.unescape(css_select('a[href^="mailto:"]').first['href']),
                      "/en/#{folder}/#{article.identifier}"
    end

    test "should share the #{model.name.downcase} with its summary, or copy its link without share sheet" do
      article = articles(model).find { it.overview.present? }

      get "/en/#{folder}/#{article.identifier}"

      button = css_select('button[data-controller="share clipboard"]').sole

      assert_equal article.title, button['data-share-title-value']
      assert_equal article.overview, button['data-share-text-value']
      assert_equal "http://www.example.com/en/#{folder}/#{article.identifier}", button['data-share-url-value']
    end

    test "should link the previous and next #{folder}" do
      previous_article, article, next_article = articles(model).first(3)

      get "/en/#{folder}/#{article.identifier}"

      assert_select "a[href='/en/#{folder}/#{previous_article.identifier}']"
      assert_select "a[href='/en/#{folder}/#{next_article.identifier}']"
    end
  end

  private

  def articles(model)
    I18n.with_locale(:en) { model.all }
  end
end
