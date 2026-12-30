# Staging configuration is identical to production with some
# overrides.
require_relative 'production'

url_options = { host: 'staging.bank-exit.org', protocol: 'https' }

Rails.application.configure do
  config.action_controller.default_url_options = url_options.dup
  config.action_mailer.default_url_options = url_options.dup
end

Rails.application.routes.default_url_options.merge!(url_options)
