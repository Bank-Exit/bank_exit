ENV['RAILS_ENV'] ||= 'test'

# Started before the application loads, to measure all its files. The
# `rails` profile, loaded by `.simplecov`, merges the coverage of the
# parallel workers.
if ENV['COVERAGE']
  require 'simplecov'
  SimpleCov.start { command_name 'Minitest' }
end

require_relative '../config/environment'
require 'rails/test_help'

Rails.root.glob('test/test_helpers/**/*.rb').each { |f| require f }

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    # fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
