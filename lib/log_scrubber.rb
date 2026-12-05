# Logger formatter hiding personal data in the logs: passwords in URLs,
# emails, credit card, phone and social security numbers, IP and MAC
# addresses.
#
#   Rails.logger.formatter = LogScrubber.new(Rails.logger.formatter)
#
# Port of the `logstop` gem (MIT License, copyright (c) 2018 Andrew Kane).
class LogScrubber < Logger::Formatter
  FILTERED = '[FILTERED]'.freeze

  # Applied in this order: e.g. the password of an URL before the email
  # filter, which would match its `user:password@host` part.
  FILTERS = {
    %r{((?://|%2F%2F)[^\s/]+(?::|%3A))[^\s/]+(@|%40)} => "\\1#{FILTERED}\\2",
    /\b\w([\w+.-]|%2B)+(?:@|%40)[a-z\d-]+(?:\.[a-z\d-]+)*\.[a-z]+\b/i => FILTERED,
    /\b[3456]\d{15}\b/ => FILTERED,
    /\b[3456]\d{3}[\s+-]\d{4}[\s+-]\d{4}[\s+-]\d{4}\b/ => FILTERED,
    /(?:\+|%2B)[1-9]\d{6,14}\b/ => FILTERED,
    /\b(?:\+\d{1,2}\s)?\(?\d{3}\)?[\s+.-]\d{3}[\s+.-]\d{4}\b/ => FILTERED,
    /\b\d{3}[\s+-]\d{2}[\s+-]\d{4}\b/ => FILTERED,
    /\b\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b/ => FILTERED,
    /\b[0-9a-f]{2}(?:(?::|%3A)[0-9a-f]{2}){5}\b/i => FILTERED
  }.freeze

  def self.scrub(message)
    FILTERS.reduce(message.to_s) do |scrubbed, (regex, replacement)|
      scrubbed.gsub(regex, replacement)
    end
  end

  # @param formatter [Logger::Formatter] formatter whose output is scrubbed
  def initialize(formatter = nil)
    super()
    @formatter = formatter || Logger::Formatter.new
  end

  def call(...)
    self.class.scrub(@formatter.call(...))
  end

  # Tagged logging calls `tagged`, `push_tags`... on the formatter.
  def method_missing(name, ...)
    @formatter.respond_to?(name) ? @formatter.public_send(name, ...) : super
  end

  def respond_to_missing?(name, include_private = false)
    @formatter.respond_to?(name, include_private) || super
  end
end
