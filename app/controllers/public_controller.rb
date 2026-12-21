class PublicController < ApplicationController
  allow_unauthenticated_access

  include Localizable
  include Analyticable
  include Themable
  include SpamTrap
  include TurboStreamOnly

  helper_method :layout_projects, :layout_contacts, :layout_tutorials

  private

  # The layout data (header and footer) is loaded when the layout renders,
  # not from the request format: Turbo follows the redirection of a form
  # submission as a Turbo Stream request, which renders a full page.
  def layout_projects
    @layout_projects ||= Project.all(decorate: true)
  end

  def layout_contacts
    @layout_contacts ||= Contact.all
  end

  def layout_tutorials
    @layout_tutorials ||= Tutorial.all(decorate: true)
  end

  # Remove empty GET params from URL
  def url_without_blank_params(url)
    uri = URI.parse(url)
    query = Rack::Utils.parse_nested_query(uri.query).compact_blank
    uri.query = query.to_query.presence
    uri.to_s
  end
end
