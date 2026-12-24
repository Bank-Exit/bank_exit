# Schema.org data of the blogs, projects and tutorials.
module SchemaDotOrgArticlesHelper
  def schema_dot_org_blog(blog)
    schema_dot_org_article(blog, type: 'BlogPosting')
  end

  def schema_dot_org_tutorial(tutorial)
    json = schema_dot_org_article(tutorial, type: 'TechArticle')
    json[:license] = license_url
    json[:proficiencyLevel] = tutorial.level

    json
  end

  def schema_dot_org_project(project)
    json = schema_dot_org_article(project, type: 'TechArticle')
    json[:license] = license_url

    json
  end

  private

  # Properties recommended by Google for the article rich results.
  #
  # @param article [ArticleDecorator] blog, project or tutorial
  def schema_dot_org_article(article, type:)
    json = {
      '@context': 'https://schema.org',
      '@type': type,
      headline: article.title,
      name: article.title,
      url: polymorphic_url(article),
      image: schema_dot_org_article_image(article),
      inLanguage: schema_dot_org_article_language(article),
      author: schema_dot_org_article_author(article),
      publisher: schema_dot_org_publisher
    }

    json[:datePublished] = article.created_at if article.created_at
    json[:description] = article.overview if article.overview
    json[:articleBody] = schema_dot_org_article_body(article)
    json[:video] = schema_dot_org_video(article) if article.video?

    json
  end

  # Google requires an image for the article rich results: the one of the site
  # stands in for an article whose images are not drawn yet.
  def schema_dot_org_article_image(article)
    return default_image_url unless article.share_image?

    image_url(article.share_image)
  end

  # An article not translated in the current locale displays the text of the
  # default one.
  def schema_dot_org_article_language(article)
    if I18n.locale.in?(article.translated_locales)
      I18n.locale
    else
      I18n.default_locale
    end
  end

  def schema_dot_org_publisher
    {
      '@type': 'Organization',
      name: SEOHelper::ORGANIZATION_NAME,
      url: root_url,
      logo: { '@type': 'ImageObject', url: asset_url(logo_by_locale) }
    }
  end

  # The source code of the Mermaid diagrams is not part of the text read by
  # the visitors.
  def schema_dot_org_article_body(article)
    fragment = Nokogiri::HTML.fragment(article.render_template)
    fragment.css('.mermaid-container').each(&:remove)

    strip_tags(fragment.to_html)
  end

  # Most articles have no author: they are written by the collective.
  def schema_dot_org_article_author(article)
    if article.author.present?
      { '@type': 'Person', name: article.author }
    else
      { '@type': 'Organization', name: SEOHelper::ORGANIZATION_NAME, url: root_url }
    end
  end

  def schema_dot_org_video(article)
    {
      '@type': 'VideoObject',
      name: article.video_title,
      embedUrl: article.video_url
    }
  end
end
