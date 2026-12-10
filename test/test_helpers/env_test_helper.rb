module EnvTestHelper
  # Sets the environment variables while the block runs; a nil value
  # removes the variable.
  def with_env(variables)
    originals = variables.keys.index_with { ENV.fetch(it, nil) }
    ENV.update(variables)
    yield
  ensure
    ENV.update(originals)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include EnvTestHelper
end
