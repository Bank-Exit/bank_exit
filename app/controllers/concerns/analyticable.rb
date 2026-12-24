module Analyticable
  extend ActiveSupport::Concern

  included do
    after_action :record_page_view, if: :record_page?

    helper_method :analytics_enabled?
  end

  private

  def record_page_view
    analytics_request = AnalyticsRequest.new(request)
    return unless new_visit?(analytics_request.path)

    ActiveAnalytics.record_request(analytics_request)
  end

  def record_page?
    analytics_enabled? &&
      request.get? &&
      !turbo_frame_request? &&
      !browser_prefetch? &&
      !authenticated? &&
      !request.is_crawler? &&
      response.content_type&.start_with?('text/html') &&
      params[:debug].blank? # from Github issue
  end

  # The page is loaded in advance: the visitor may never open it.
  def browser_prefetch?
    request.headers['Sec-Purpose'].to_s.include?('prefetch')
  end

  # Counts an IP once an hour for each page. Only a digest is stored: it changes
  # every day, and the path prevents from linking the pages seen by an IP.
  def new_visit?(path)
    key = Rails.application.key_generator.generate_key('page_visit')
    visit = [Date.current, path, request.remote_ip].join('|')
    digest = OpenSSL::HMAC.hexdigest('SHA256', key, visit)

    Rails.cache.write("page_visit:#{digest}", true, unless_exist: true, expires_in: 1.hour)
  end

  def analytics_enabled?
    FeatureFlag.enabled?(:analytics)
  end
end
