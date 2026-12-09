require 'active_storage_validations/matchers'

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :minitest
    with.library :active_record
    with.library :active_model
  end
end

# Runs the shoulda-matchers and active_storage_validations matchers,
# e.g. `assert_matches validate_presence_of(:name), Weblink.new`.
module MatchersTestHelper
  include ActiveStorageValidations::Matchers

  def assert_matches(matcher, subject)
    assert matcher.matches?(subject), -> { matcher.failure_message }
  end

  def assert_not_matches(matcher, subject)
    rejected = matcher.respond_to?(:does_not_match?) ? matcher.does_not_match?(subject) : !matcher.matches?(subject)

    assert rejected, -> { matcher.failure_message_when_negated }
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include MatchersTestHelper
end
