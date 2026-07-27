# Shared flow of the public forms opening an issue on the Github
# repository (see {GithubIssue}).
#
# A Github API error is logged and shown to the user as an alert.
# Controllers can override {#github_issue_failed} to answer differently.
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

  # @param error [GithubAPI::Error]
  def github_issue_failed(error)
    Rails.logger.error { "[#{self.class}] #{error.message}" }
    flash.now[:alert] = error.message
    render :create, status: :unprocessable_content
  end
end
