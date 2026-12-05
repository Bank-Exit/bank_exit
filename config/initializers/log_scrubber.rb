require 'log_scrubber'

# Replace requests log such as
#   > Started GET "/" for 127.0.0.1 at 2012-03-10 14:28:14 +0100
# by
#   > Started GET "/" for [FILTERED] at 2012-03-10 14:28:14 +0100
Rails.logger.formatter = LogScrubber.new(Rails.logger.formatter)
