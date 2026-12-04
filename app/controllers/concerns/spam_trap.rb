# Detects bots through the invisible honeypot field of public
# forms (see {WithCaptcha}). Controllers keep answering bots as
# if their submission succeeded, so they do not try again.
module SpamTrap
  extend ActiveSupport::Concern

  class_methods do
    # Limits the submissions of a public form by IP, since each one sends
    # emails or opens a Github issue. Bots ignoring the honeypot field are
    # answered with a `429 Too Many Requests`.
    def rate_limit_submissions
      rate_limit to: 5, within: 10.minutes, only: :create, by: -> { encrypted_ip }
    end
  end

  private

  # @param honeypot [String, nil] the honeypot field value, only filled by bots
  # @return [Boolean]
  def spam?(honeypot)
    return false if honeypot.blank?

    Rails.logger.warn { "[#{self.class}] Spam detected nickname: #{honeypot}" }
    true
  end
end
