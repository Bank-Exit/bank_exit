require 'test_helper'

module Mixin
  class CallableTest < ActiveJob::TestCase
    test 'should return the result of the service' do
      assert_equal 'foo,bar', build_service.call('foo', 'bar')
    end

    test 'should require the service to implement call' do
      service = build_service
      service.remove_method(:call)

      assert_raises(NotImplementedError) { service.call('foo') }
    end

    test 'should enqueue the service with its arguments' do
      assert_enqueued_with(job: CallableJob, args: %w[FooBar foo], queue: 'default') do
        build_service.call_later('foo')
      end
    end

    test 'should enqueue the service on its own queue' do
      service = build_service
      service.queue('foobar')

      assert_enqueued_with(job: CallableJob, args: %w[FooBar foo], queue: 'foobar') do
        service.call_later('foo')
      end
    end

    private

    # A new class for each test, as `queue` changes it.
    def build_service
      Class.new do
        include Mixin::Callable

        def self.name = 'FooBar'

        def initialize(*args)
          @args = args
        end

        def call
          @args.join(',')
        end
      end
    end
  end
end
