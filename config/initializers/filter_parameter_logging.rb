# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += %i[
  passw email secret token _key crypt salt certificate otp ssn cvv cvc my_address remote_ip
  latitude longitude proposition_from
]

# The itineraries of the navigation apps (see `NavigationApp`) hold the start
# position in their URL, under other names than the parameters filtered above.
Rails.application.config.filter_redirect += %w[google.com/maps osmand.net mappy.com]
