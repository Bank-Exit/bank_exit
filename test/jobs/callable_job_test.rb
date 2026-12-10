require 'test_helper'

class CallableJobTest < ActiveJob::TestCase
  # Keeps the arguments it is called with.
  class DummyService < ApplicationService
    class << self
      attr_accessor :result
    end

    def initialize(positional, keyword:)
      @positional = positional
      @keyword = keyword
    end

    def call
      self.class.result = [@positional, @keyword]
    end
  end

  setup do
    DummyService.result = nil
  end

  test 'should call the service with its positional and keyword arguments' do
    CallableJob.perform_now(DummyService.name, 'foo', keyword: 'bar')

    assert_equal %w[foo bar], DummyService.result
  end

  test 'should keep the positional and keyword arguments through the queue' do
    perform_enqueued_jobs { DummyService.call_later('foo', keyword: 'bar') }

    assert_equal %w[foo bar], DummyService.result
  end
end
