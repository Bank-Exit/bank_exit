module Mixin
  # This concern adds class methods to execute a service immediately or later.
  #
  # +.call+ returns the service result. +.call_later+ enqueues it in a
  # {CallableJob} without returning this result. +.queue+ changes the queue.
  #
  # @example Call a service
  #   class MyService
  #     include Mixin::Callable
  #
  #     def call
  #       # do stuff
  #     end
  #   end
  #
  #   MyService.call
  #
  # @example Enqueue a service
  #   class MyService
  #     include Mixin::Callable
  #
  #     def call
  #       # do stuff
  #     end
  #   end
  #
  #   MyService.call_later
  #
  # @example Enqueue a service in a specific queue
  #   class MyService
  #     include Mixin::Callable
  #
  #     queue :my_service
  #
  #     def call
  #       # do stuff
  #     end
  #   end
  #
  #   MyService.call_later
  module Callable
    extend ActiveSupport::Concern

    module ClassMethods
      # @param ... any service parameters
      def call(...)
        service = new(...)
        service.prepare
        result = service.call
        service.finish
        result
      end

      # @param ... any service parameters
      def call_later(...)
        options = {}
        options[:queue] = @queue if @queue

        CallableJob.set(options).perform_later(name, ...)
      end

      # @param queue [String, nil] the queue
      def queue(queue = nil)
        @queue = queue
      end
    end

    def prepare; end

    def call
      raise NotImplementedError, "#{self.class} must implement #call"
    end

    def finish; end
  end
end
