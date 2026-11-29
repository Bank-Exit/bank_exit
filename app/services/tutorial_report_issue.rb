class TutorialReportIssue < GithubIssue
  include Rails.application.routes.url_helpers

  attr_reader :tutorial, :tutorial_report

  def initialize(tutorial, tutorial_report)
    @tutorial = tutorial
    @tutorial_report = tutorial_report
  end

  private

  def title
    tutorial_report.title
  end

  def body
    <<~MARKDOWN
      An anomaly has been identified on the **#{tutorial.title}** tutorial. Please take a look and fix content accordingly:

      #{quote(tutorial_report.description)}

      ---

      - Tutorial: #{tutorial_en_url(tutorial.identifier)}

      #{FOOTER}
    MARKDOWN
  end

  def labels
    %w[tutorial anomaly]
  end
end
