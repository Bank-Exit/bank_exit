module AssertionsTestHelper
  # Like `assert_equal`, whatever the order of the elements.
  def assert_contains_exactly(expected, actual)
    assert_equal expected.tally, actual.to_a.tally
  end

  # Counts the calls to a method of an object while the block runs. The
  # method keeps its behavior, as Minitest has no spy.
  #
  # @return [Integer]
  # @raise [ArgumentError] when a module prepended to the object (e.g. by
  #   Bootsnap on `YAML`) defines the method, as it would hide the spy
  def count_calls(object, method_name)
    calls = 0
    original = object.method(method_name)
    raise ArgumentError, "#{original.owner} hides the spy of #{method_name}" if prepended?(object, original.owner)

    singleton_method = original.owner == object.singleton_class

    object.define_singleton_method(method_name) do |*args, **kwargs, &block|
      calls += 1
      original.call(*args, **kwargs, &block)
    end

    begin
      yield
    ensure
      if singleton_method
        object.define_singleton_method(method_name, original)
      else
        object.singleton_class.remove_method(method_name)
      end
    end

    calls
  end

  private

  def prepended?(object, mod)
    ancestors = object.singleton_class.ancestors

    ancestors.index(mod) < ancestors.index(object.singleton_class)
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include AssertionsTestHelper
end
