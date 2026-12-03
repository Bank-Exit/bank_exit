class PublicController < ApplicationController
  allow_unauthenticated_access

  include Localizable
  include Analyticable
  include Themable
  include SpamTrap

  # Only full pages render the layout (header and footer) using them.
  before_action :set_projects, :set_contacts, :set_tutorials, if: :full_page_request?

  private

  def set_projects
    @projects = Project.all(decorate: true)
  end

  def set_contacts
    @contacts = Contact.all
  end

  def set_tutorials
    @tutorials = Tutorial.all(decorate: true)
    @bitcoin_tutorial = @tutorials.find(&:bitcoin_nokyc?)
    @highlighted_tutorials = @tutorials.select(&:highlight?)
  end

  # Remove empty GET params from URL
  def url_without_blank_params(url)
    uri = URI.parse(url)
    query = Rack::Utils.parse_nested_query(uri.query).compact_blank
    uri.query = query.to_query.presence
    uri.to_s
  end
end
