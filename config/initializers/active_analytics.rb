# Always loaded, as the feature is enabled or disabled while the application
# runs: see `Analyticable` for the records and `Admin::UserPolicy` for the access.
Rails.application.configure do
  ActiveAnalytics.base_controller_class = 'Admin::BaseController'

  config.middleware.use Rack::CrawlerDetect

  config.after_initialize do
    require 'patches/active_analytics'
  end
end
