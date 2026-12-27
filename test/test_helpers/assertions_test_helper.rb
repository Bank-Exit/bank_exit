module AssertionsTestHelper
  # Like `assert_equal`, whatever the order of the elements.
  def assert_contains_exactly(expected, actual)
    assert_equal expected.tally, actual.to_a.tally
  end

  # Replaces a method of an object while the block runs, as Minitest 6 no
  # longer ships mocks, e.g. `stub_method(Rails.cache, :increment) { 6 }`.
  # The implementation gets the original method and its arguments.
  #
  # @raise [ArgumentError] when a module prepended to the object (e.g. by
  #   Bootsnap on `YAML`) defines the method, as it would hide the stub
  def stub_method(object, method_name, implementation)
    original = object.method(method_name)
    raise ArgumentError, "#{original.owner} hides the stub of #{method_name}" if prepended?(object, original.owner)

    object.define_singleton_method(method_name) do |*args, **kwargs, &block|
      implementation.call(original, *args, **kwargs, &block)
    end

    begin
      yield
    ensure
      restore_method(object, method_name, original)
    end
  end

  # Counts the calls to a method of an object while the block runs. The
  # method keeps its behavior.
  #
  # @return [Integer]
  def count_calls(object, method_name, &)
    method_call_count = 0
    spy = lambda do |original, *args, **kwargs, &block|
      method_call_count += 1
      original.call(*args, **kwargs, &block)
    end
    stub_method(object, method_name, spy, &)

    method_call_count
  end

  private

  def prepended?(object, mod)
    ancestors = object.singleton_class.ancestors

    ancestors.index(mod) < ancestors.index(object.singleton_class)
  end

  def restore_method(object, method_name, original)
    if original.owner == object.singleton_class
      object.define_singleton_method(method_name, original)
    else
      object.singleton_class.remove_method(method_name)
    end
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include AssertionsTestHelper
end
