class ArticleReportIssue < GithubIssue
  attr_reader :article_report

  delegate :article, to: :article_report

  # @param article_report [ArticleReport]
  def initialize(article_report)
    @article_report = article_report
  end

  private

  def title
    article_report.title
  end

  def body
    <<~MARKDOWN
      An anomaly has been identified on the **#{article.title}** #{article_type}. Please take a look and fix content accordingly:

      #{quote(article_report.description)}

      ---

      - #{article_type.capitalize}: #{article_en_url}

      #{FOOTER}
    MARKDOWN
  end

  def labels
    [article_type, 'anomaly']
  end

  # @return [String] "tutorial", "blog" or "project"
  def article_type
    article.model_name.singular
  end

  def article_en_url
    routes.polymorphic_url(article, locale: :en)
  end
end
