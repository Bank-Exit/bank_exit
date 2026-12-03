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
  def self.on(*exception_classes, times: DEFAULT_RETRIES_TIME, waiting_time: DEFAULT_WAITING_TIME, &)
    new(exception_classes, times: times, waiting_time: waiting_time).run(&)
  end

  # @param exception_classes [Array<Error>] the exceptions to retry
  # @param times [Integer] number of retries before raise the exception
  # @param waiting_time [Integer, Float] delay in seconds before retrying ; for millis, use a float value
  def initialize(exception_classes, times:, waiting_time:)
    @exception_classes = Array(exception_classes)
    @times = times
    @waiting_time = waiting_time
  end

  # Execute the block in a retry context
  def run
    retries ||= 0
    yield retries
  rescue *exception_classes
    retries += 1

    raise if retries >= times

    sleep(waiting_time(retries))

    retry
  end

  private

  # Exponential backoff: the waiting time doubles after each retry
  # (e.g. 15 s, 30 s, 60 s…), with a ±10 % jitter.
  def waiting_time(retries)
    @waiting_time * (2**(retries - 1)) * random_offset
  end

  def random_offset
    0.9 + (rand * 0.2)
  end
end
