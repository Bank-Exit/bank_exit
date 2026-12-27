module Nostr
  class ParsedData
    def initialize(data)
      @data = data
    end

    def type
      @data[:type]
    end

    def method_missing(method_name, *_args, &)
      return @data[method_name] if @data.key?(method_name)

      super
    end

    def respond_to_missing?(method_name, include_private = false)
      @data.key?(method_name) || super
    end
  end
end
