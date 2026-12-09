# This class help to retry a piece of code that could raise an exception.
class Retry
  # By default, try 5 times, waiting 15 s, 30 s, 60 s then 120 s
  # (about 4 minutes in all), e.g. for Overpass at capacity.
  DEFAULT_RETRIES_TIME = 5
  DEFAULT_WAITING_TIME = 15

  attr_reader :exception_classes, :times

  # Execute the block in a retry context.
  # @param exception_classes [Array<Error>] the exceptions to retry
  # @param times [Integer] number of retries before raise the exception
  # @param waiting_time [Integer, Float] delay in seconds before the first retry, doubled for each next one ;
  #   for millis, use a float value
  # @param on_retry [#call, nil] called before waiting, with the number of retries
  def self.on(*exception_classes, times: DEFAULT_RETRIES_TIME, waiting_time: DEFAULT_WAITING_TIME, on_retry: nil, &)
    new(exception_classes, times: times, waiting_time: waiting_time, on_retry: on_retry).run(&)
  end

  # Exponential backoff: the waiting time doubles after each retry
  # (e.g. 15 s, 30 s, 60 s…). The actual delay adds a ±10 % jitter.
  #
  # @param retries [Integer] number of retries so far, from 1
  # @param waiting_time [Integer, Float] delay in seconds before the first retry
  # @return [Integer, Float] delay in seconds before the next retry, without the jitter
  def self.backoff(retries, waiting_time: DEFAULT_WAITING_TIME)
    waiting_time * (2**(retries - 1))
  end

  # @param exception_classes [Array<Error>] the exceptions to retry
  # @param times [Integer] number of retries before raise the exception
  # @param waiting_time [Integer, Float] delay in seconds before retrying ; for millis, use a float value
  # @param on_retry [#call, nil] called before waiting, with the number of retries
  def initialize(exception_classes, times:, waiting_time:, on_retry: nil)
    @exception_classes = Array(exception_classes)
    @times = times
    @waiting_time = waiting_time
    @on_retry = on_retry
  end

  # Execute the block in a retry context
  def run
    retries ||= 0
    yield retries
  rescue *exception_classes
    retries += 1

    raise if retries >= times

    @on_retry&.call(retries)
    sleep(waiting_time(retries))

    retry
  end

  private

  # Backoff with a ±10 % jitter.
  def waiting_time(retries)
    self.class.backoff(retries, waiting_time: @waiting_time) * random_offset
  end

  def random_offset
    0.9 + (rand * 0.2)
  end
end
