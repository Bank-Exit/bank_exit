module Articles
  class ReportsController < PublicController
    include GithubIssueReportable

    rate_limit_submissions

    # Article types routed with the `reportable` concern.
    REPORTABLE_CLASSES = [Tutorial, Blog, Project].freeze

    before_action :set_article

    # @route GET /fr/projects/:project_id/report/new {locale: "fr"} (new_project_report_fr)
    # @route GET /es/projects/:project_id/report/new {locale: "es"} (new_project_report_es)
    # @route GET /de/projects/:project_id/report/new {locale: "de"} (new_project_report_de)
    # @route GET /it/projects/:project_id/report/new {locale: "it"} (new_project_report_it)
    # @route GET /en/projects/:project_id/report/new {locale: "en"} (new_project_report_en)
    # @route GET /projects/:project_id/report/new
    # @route GET /fr/blogs/:blog_id/report/new {locale: "fr"} (new_blog_report_fr)
    # @route GET /es/blogs/:blog_id/report/new {locale: "es"} (new_blog_report_es)
    # @route GET /de/blogs/:blog_id/report/new {locale: "de"} (new_blog_report_de)
    # @route GET /it/blogs/:blog_id/report/new {locale: "it"} (new_blog_report_it)
    # @route GET /en/blogs/:blog_id/report/new {locale: "en"} (new_blog_report_en)
    # @route GET /blogs/:blog_id/report/new
    # @route GET /fr/tutorials/:tutorial_id/report/new {locale: "fr"} (new_tutorial_report_fr)
    # @route GET /es/tutorials/:tutorial_id/report/new {locale: "es"} (new_tutorial_report_es)
    # @route GET /de/tutorials/:tutorial_id/report/new {locale: "de"} (new_tutorial_report_de)
    # @route GET /it/tutorials/:tutorial_id/report/new {locale: "it"} (new_tutorial_report_it)
    # @route GET /en/tutorials/:tutorial_id/report/new {locale: "en"} (new_tutorial_report_en)
    # @route GET /tutorials/:tutorial_id/report/new
    def new
      respond_to do |format|
        format.html { redirect_to @article }
        format.turbo_stream { @article_report = ArticleReport.new(article: @article) }
      end
    end

    # @route POST /fr/projects/:project_id/report {locale: "fr"} (project_report_fr)
    # @route POST /es/projects/:project_id/report {locale: "es"} (project_report_es)
    # @route POST /de/projects/:project_id/report {locale: "de"} (project_report_de)
    # @route POST /it/projects/:project_id/report {locale: "it"} (project_report_it)
    # @route POST /en/projects/:project_id/report {locale: "en"} (project_report_en)
    # @route POST /projects/:project_id/report
    # @route POST /fr/blogs/:blog_id/report {locale: "fr"} (blog_report_fr)
    # @route POST /es/blogs/:blog_id/report {locale: "es"} (blog_report_es)
    # @route POST /de/blogs/:blog_id/report {locale: "de"} (blog_report_de)
    # @route POST /it/blogs/:blog_id/report {locale: "it"} (blog_report_it)
    # @route POST /en/blogs/:blog_id/report {locale: "en"} (blog_report_en)
    # @route POST /blogs/:blog_id/report
    # @route POST /fr/tutorials/:tutorial_id/report {locale: "fr"} (tutorial_report_fr)
    # @route POST /es/tutorials/:tutorial_id/report {locale: "es"} (tutorial_report_es)
    # @route POST /de/tutorials/:tutorial_id/report {locale: "de"} (tutorial_report_de)
    # @route POST /it/tutorials/:tutorial_id/report {locale: "it"} (tutorial_report_it)
    # @route POST /en/tutorials/:tutorial_id/report {locale: "en"} (tutorial_report_en)
    # @route POST /tutorials/:tutorial_id/report
    def create
      @article_report = ArticleReport.new(article_report_params.merge(article: @article))

      if spam?(article_report_params[:nickname])
        flash.now[:notice] = t('.notice')
        head :ok
      elsif @article_report.valid?
        open_github_issue(ArticleReportIssue, @article_report)

        flash.now[:notice] = t('.notice')
      else
        render :new, status: :unprocessable_content
      end
    end

    private

    def article_report_params
      params.expect(article_report: %i[title description nickname])
    end

    # Finds the article from the parent route param
    # (`tutorial_id`, `blog_id` or `project_id`).
    def set_article
      article_class = REPORTABLE_CLASSES.detect { params.key?(it.name.foreign_key) }
      raise ActiveRecord::RecordNotFound unless article_class

      @article = article_class.find(params.expect(article_class.name.foreign_key))
    end
  end
end
