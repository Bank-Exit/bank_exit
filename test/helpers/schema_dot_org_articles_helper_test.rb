require 'test_helper'

class SchemaDotOrgArticlesHelperTest < ActionView::TestCase
  include ApplicationHelper
  include SEOHelper

  {
    Blog => ['BlogPosting', :blog_url],
    Project => ['TechArticle', :project_url],
    Tutorial => ['TechArticle', :tutorial_url]
  }.each do |model, (type, article_url)|
    test "should describe a #{model.name.downcase} with the properties of an article" do
      article = model.decorated.first

      json = public_send("schema_dot_org_#{model.name.downcase}", article)

      assert_equal type, json[:@type]
      assert_equal article.title, json[:headline]
      assert_equal public_send(article_url, article), json[:url]
      assert_equal image_url(article.share_image), json[:image]
    end
  end

  test 'should describe an article without image with the one of the site' do
    blog = Blog.decorated.first

    json = stub_method(blog, :share_image?, proc { false }) { schema_dot_org_blog(blog) }

    assert_equal default_image_url, json[:image]
  end

  test 'should give the collective as author of an article without author' do
    blog = Blog.decorated.find { it.author.blank? }

    author = schema_dot_org_blog(blog)[:author]

    assert_equal({ '@type': 'Organization', name: SEOHelper::ORGANIZATION_NAME, url: root_url }, author)
  end

  test 'should give the author of an article as a person' do
    tutorial = Tutorial.decorated.find { it.author.present? }

    author = schema_dot_org_tutorial(tutorial)[:author]

    assert_equal({ '@type': 'Person', name: tutorial.author }, author)
  end

  test 'should date an article only when it has a date' do
    blog = Blog.decorated.first
    project = Project.decorated.first

    assert_equal blog.created_at, schema_dot_org_blog(blog)[:datePublished]
    assert_not schema_dot_org_project(project).key?(:datePublished)
  end

  test 'should describe the video of a blog' do
    blog = Blog.decorated.find(&:video?)

    assert_equal({ '@type': 'VideoObject', name: blog.video_title, embedUrl: blog.video_url },
                 schema_dot_org_blog(blog)[:video])
  end

  test 'should give the language of a translated article' do
    I18n.with_locale(:fr) do
      tutorial = Tutorial.find('accounting').decorate

      assert_equal :fr, schema_dot_org_tutorial(tutorial)[:inLanguage]
    end
  end

  test 'should give the default language to an article not translated in the current locale' do
    stub_untranslated(Tutorial, 'accounting', :de) do
      I18n.with_locale(:de) do
        tutorial = Tutorial.find('accounting').decorate

        assert_equal I18n.default_locale, schema_dot_org_tutorial(tutorial)[:inLanguage]
      end
    end
  end

  test 'should give the collective as publisher of an article' do
    blog = Blog.decorated.first

    publisher = schema_dot_org_blog(blog)[:publisher]

    assert_equal({ '@type': 'Organization', name: SEOHelper::ORGANIZATION_NAME, url: root_url,
                   logo: { '@type': 'ImageObject', url: asset_url(logo_by_locale) } }, publisher)
  end

  test 'should leave the source code of the Mermaid diagrams out of the body of an article' do
    blog = Blog.find('nostr-protocol').decorate

    body = schema_dot_org_blog(blog)[:articleBody]

    assert_match 'Nostr', body
    assert_no_match 'flowchart', body
  end
end
