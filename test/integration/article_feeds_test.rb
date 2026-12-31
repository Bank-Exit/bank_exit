require 'test_helper'

# Atom feeds of the blog posts and the tutorials, set by the `Articlable`
# concern.
class ArticleFeedsTest < ActionDispatch::IntegrationTest
  [Blog, Tutorial].each do |model|
    folder = model.name.underscore.pluralize

    test "should list the #{folder} in an Atom feed, the most recent first" do
      get "/en/#{folder}.atom"

      assert_equal 'application/atom+xml', response.media_type

      dates = feed_entries.map { Time.zone.parse(it.at('published').text) }

      assert_equal articles(model, :en).size, dates.size
      assert_equal dates.sort.reverse, dates
    end

    test "should link each #{model.name.downcase} of the feed to its page with its summary" do
      article = articles(model, :en).max_by(&:created_at)

      get "/en/#{folder}.atom"

      entry = feed_entries.first

      assert_equal article.title, entry.at('title').text
      assert_equal "http://www.example.com/en/#{folder}/#{article.identifier}", entry.at('link')['href']
      assert_equal article.overview, entry.at('summary').text
    end

    test "should illustrate the feed of the #{folder} with the icon and the collage of the site" do
      get "/en/#{folder}.atom"

      feed = feed_document.at('feed')

      assert_match %r{/pwa/icon-en-192x192-\h+\.png\z}, feed.at('> icon').text
      assert_match %r{/#{folder}/collage-\h+\.jpg\z}, feed.at('> logo').text
    end

    test "should show the shared image of each #{model.name.downcase} as the thumbnail of its entry" do
      article = articles(model, :en).max_by(&:created_at)
      image = File.basename(article.share_image, '.*')

      get "/en/#{folder}.atom"

      assert_match %r{/#{folder}/#{article.identifier}/#{image}-\h+\.\w+\z},
                   feed_entries.first.at('thumbnail')['url']
    end

    test "should only list the #{folder} translated in the locale of the feed" do
      # Simulate an article not translated in Spanish.
      untranslated = articles(model, :en).first

      stub_untranslated(model, untranslated.identifier, :es) do
        get "/es/#{folder}.atom"

        translated = articles(model, :es).reject(&:missing_content_for_locale)

        assert_operator translated.size, :<, articles(model, :en).size
        assert_equal translated.map(&:title).sort, feed_entries.map { it.at('title').text }.sort
      end
    end

    test "should link to the feed of the #{folder} from their page" do
      get "/en/#{folder}"

      assert_select %(a[type="application/atom+xml"][href="/en/#{folder}.atom"])
    end
  end

  test 'should let the feed readers find the feeds from any page' do
    get '/en'

    assert_select 'link[rel="alternate"][type="application/atom+xml"]' do |links|
      assert_equal %w[http://www.example.com/en/blogs.atom http://www.example.com/en/tutorials.atom],
                   links.pluck('href')
    end
  end

  test 'should not serve a feed of the projects' do
    get '/en/projects.atom'

    assert_response :not_acceptable
  end

  private

  def articles(model, locale)
    I18n.with_locale(locale) { model.all }
  end

  def feed_entries
    feed_document.css('feed > entry')
  end

  def feed_document
    Nokogiri::XML(response.body).remove_namespaces!
  end
end
