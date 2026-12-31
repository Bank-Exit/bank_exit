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

  # Simulates an article not translated in a locale while the block runs:
  # its row comes from the default locale, as `Findable` does for the
  # locales whose YAML file misses it.
  #
  # @param model [Class] an `Article` subclass, e.g. `Blog`
  # @param identifier [String] the article to simulate as untranslated
  # @param locale [Symbol] the locale missing the translation
  def stub_untranslated(model, identifier, locale, &)
    stub_method(model, :rows_for, lambda { |original, requested|
      rows = original.call(requested)
      next rows unless requested.to_sym == locale

      rows.map do |row|
        row['identifier'] == identifier ? row.merge('missing_content_for_locale' => true) : row
      end
    }, &)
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
