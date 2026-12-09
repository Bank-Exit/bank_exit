module FeatureFlagTestHelper
  # Enables or disables a feature of `config/features.yml` while the block runs.
  def with_feature(key, enabled)
    features = Rails.configuration.x.features
    original = features[key]
    features[key] = { enabled: enabled }
    yield
  ensure
    original.nil? ? features.delete(key.to_sym) : features[key] = original
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include FeatureFlagTestHelper
end
