require 'test_helper'

class SEOHelperTest < ActionView::TestCase
  {
    Blog => %i[blogs_url blog_url],
    Project => %i[projects_url project_url],
    Tutorial => %i[tutorials_url tutorial_url]
  }.each do |model, (index_url, article_url)|
    test "should describe the breadcrumb of a #{model.name.downcase}" do
      article = model.all(decorate: true).first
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

  test 'should describe the video of a blog' do
    blog = Blog.all(decorate: true).find(&:video?)

    assert_equal({ '@type': 'VideoObject', name: blog.video_title, embedUrl: blog.video_url },
                 schema_dot_org_blog(blog)[:video])
  end
end
