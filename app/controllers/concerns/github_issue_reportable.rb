# Shared flow of the public forms opening an issue on the Github
# repository (see {GithubIssue}).
#
# A Github API error is logged and shown to the user as an alert, unless the
# form is also sent by email: see {#try_github_issue}.
module GithubIssueReportable
  extend ActiveSupport::Concern

  included do
    rescue_from GithubAPI::Error, with: :github_issue_failed
  end

  private

  # The Github API is only called when the `github` feature flag is enabled.
  #
  # @param issue_class [Class<GithubIssue>]
  def open_github_issue(issue_class, *)
    issue_class.call(*) if FeatureFlag.enabled?(:github)
  end

  # For the forms already sent by email: an error is only logged.
  #
  # @param issue_class [Class<GithubIssue>]
  def try_github_issue(issue_class, *)
    open_github_issue(issue_class, *)
  rescue GithubAPI::Error => e
    log_github_error(e)
  end

  # @param error [GithubAPI::Error]
  def github_issue_failed(error)
    log_github_error(error)
    flash.now[:alert] = error.message
    render :create, status: :unprocessable_content
  end

  def log_github_error(error)
    Rails.logger.error { "[#{self.class}] #{error.message}" }
  end
end
