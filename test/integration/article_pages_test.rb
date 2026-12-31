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

    test "should share the #{model.name.downcase} with its summary, or by email without share sheet" do
      article = articles(model).find { it.overview.present? }
      url = "http://www.example.com/en/#{folder}/#{article.identifier}"

      get "/en/#{folder}/#{article.identifier}"

      link = css_select('a[data-controller~="share"]').sole

      assert_equal article.title, link['data-share-title-value']
      assert_equal article.overview, link['data-share-text-value']
      assert_equal url, link['data-share-url-value']
      assert_includes CGI.unescape(link['href']), url
    end

    test "should link the previous and next #{folder}" do
      previous_article, article, next_article = articles(model).first(3)

      get "/en/#{folder}/#{article.identifier}"

      assert_select "a[href='/en/#{folder}/#{previous_article.identifier}']"
      assert_select "a[href='/en/#{folder}/#{next_article.identifier}']"
    end
  end

  test 'should display an admonition when the content is missing for the locale' do
    blog = I18n.with_locale(:es) { Blog.decorated }.first

    stub_untranslated(Blog, blog.identifier, :es) do
      get "/es/blogs/#{blog.identifier}"
    end

    assert_response :ok
    assert_select 'div.admonition.admonition-info', count: 1
  end

  test 'should display an admonition when a tutorial might be outdated' do
    tutorial = I18n.with_locale(:en) { Tutorial.decorated }.find(&:might_be_outdated?)

    get "/en/tutorials/#{tutorial.identifier}"

    assert_response :ok
    assert_select 'div.admonition.admonition-warning', count: 1
  end

  test 'should bind the punctuation in the title of the previous article' do
    blogs = I18n.with_locale(:fr) { Blog.all }
    previous_blog, blog = blogs.each_cons(2).find { |previous, _| previous.title.include?(' :') }

    get "/fr/blogs/#{blog.identifier}"

    titles = css_select("a[href='/fr/blogs/#{previous_blog.identifier}']").map(&:text)

    assert_not_empty titles
    assert_empty titles.grep(/ :/)
  end

  test 'should allow the expected iframe sources' do
    get '/en/blogs/bank-exit-assembly-2025'

    policy = response.headers['Content-Security-Policy']

    assert_response :ok
    assert_includes policy, "frame-ancestors 'self'"
    assert_includes policy, "frame-src 'self' https://monero-map.org https://youtube.com " \
                            'https://www.youtube.com https://umap.openstreetmap.fr'
  end

  private

  def articles(model)
    I18n.with_locale(:en) { model.all }
  end
end
