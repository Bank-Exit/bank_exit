# Base class for services opening an issue on the Github repository.
#
# Subclasses implement {#title}, {#body} and {#labels}. The current
# language is always added to the labels.
#
# @example
#   class MyIssue < GithubIssue
#     private
#
#     def title = 'Something happened'
#     def body = "#{quote(text)}\n\n#{FOOTER}"
#     def labels = %w[anomaly]
#   end
class GithubIssue < ApplicationService
  FOOTER = '*Note: this issue has been automatically opened from bank-exit website using the Github API.*'.freeze

  def call
    GithubAPI.new.create_issue!(
      title: title,
      body: body,
      labels: [*labels, language_label]
    )
  end

  private

  def title
    raise NotImplementedError, "#{self.class} must implement #title"
  end

  def body
    raise NotImplementedError, "#{self.class} must implement #body"
  end

  def labels
    raise NotImplementedError, "#{self.class} must implement #labels"
  end

  # Formats a text as a Markdown blockquote.
  def quote(text)
    text.to_s.lines(chomp: true).map { "> #{it}" }.join("\n")
  end

  # Route helpers to build links to the website in the issue body,
  # called explicitly rather than included in the service.
  def routes
    Rails.application.routes.url_helpers
  end

  def language_label
    I18n.t(I18n.locale, scope: 'languages', locale: :en)
  end
end
