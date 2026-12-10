require 'test_helper'

class RetryTest < ActiveSupport::TestCase
  class CustomError < StandardError; end
  class OtherError < StandardError; end

  test 'should try 5 times, waiting 15 s before the first retry by default' do
    arguments = nil
    spy = lambda do |original, *args, **kwargs|
      arguments = [args, kwargs]
      original.call(*args, **kwargs)
    end

    stub_method(Retry, :new, spy) { Retry.on(StandardError) { nil } }

    assert_equal [[[StandardError]], { times: 5, waiting_time: 15, on_retry: nil }], arguments
  end

  test 'should run the block once when it raises no exception' do
    runs = 0

    Retry.on(StandardError, times: 3) { runs += 1 }

    assert_equal 1, runs
  end

  test 'should not retry another exception' do
    runs = 0

    assert_raises(OtherError) do
      Retry.on(CustomError, times: 3, waiting_time: 0) do
        runs += 1
        raise OtherError
      end
    end
    assert_equal 1, runs
  end

  test 'should retry the exception the given number of times' do
    runs = 0

    assert_raises(RuntimeError) do
      Retry.on(StandardError, times: 2, waiting_time: 0) do
        runs += 1
        raise 'Error'
      end
    end
    assert_equal 2, runs
  end

  test 'should raise the exception of the last try' do
    error = assert_raises(OtherError) do
      Retry.on(CustomError, OtherError, times: 3, waiting_time: 0) { |retries| raise OtherError, "Try #{retries}" }
    end

    assert_equal 'Try 2', error.message
  end

  test 'should double the waiting time after each retry' do
    retry_context = Retry.new(StandardError, times: 4, waiting_time: 10)
    waiting_times = []

    stub_method(retry_context, :rand, ->(*) { 0.5 }) do # No jitter
      stub_method(retry_context, :sleep, ->(_original, time) { waiting_times << time }) do
        assert_raises(RuntimeError) { retry_context.run { raise 'Error' } }
      end
    end

    assert_equal [10, 20, 40], waiting_times.map(&:round)
  end
end
