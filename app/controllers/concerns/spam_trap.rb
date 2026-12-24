# Detects bots through the invisible honeypot field of public
# forms (see {WithCaptcha}). Controllers keep answering bots as
# if their submission succeeded, so they do not try again.
module SpamTrap
  extend ActiveSupport::Concern

  RATE_LIMIT = 10
  SUBMISSIONS_PERIOD = 3.minutes

  class_methods do
    # Limits the submissions of a public form by IP, since each one sends
    # emails or opens a Github issue. Bots ignoring the honeypot field are
    # answered with a `429 Too Many Requests`, or with the given `with`.
    #
    # Without its own name, the limit shares the counter of the global one, so
    # the pages viewed are counted as submissions.
    def rate_limit_submissions(**)
      rate_limit to: RATE_LIMIT, within: SUBMISSIONS_PERIOD, only: :create,
                 name: 'submissions', by: -> { hashed_ip }, **
    end
  end

  private

  # Shows the limit among the errors of the form.
  def add_rate_limit_error(record)
    minutes = SUBMISSIONS_PERIOD.in_minutes.to_i
    record.errors.add(:base, t('proposals.rate_limited', minutes: minutes))
  end

  # @param honeypot [String, nil] the honeypot field value, only filled by bots
  # @return [Boolean]
  def spam?(honeypot)
    return false if honeypot.blank?

    Rails.logger.warn { "[#{self.class}] Spam detected nickname: #{honeypot}" }
    true
  end
end
