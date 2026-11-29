# Detects bots through the invisible honeypot field of public
# forms (see {WithCaptcha}). Controllers keep answering bots as
# if their submission succeeded, so they do not try again.
module SpamTrap
  extend ActiveSupport::Concern

  private

  # @param honeypot [String, nil] the honeypot field value, only filled by bots
  # @return [Boolean]
  def spam?(honeypot)
    return false if honeypot.blank?

    Rails.logger.warn { "[#{self.class}] Spam detected nickname: #{honeypot}" }
    true
  end
end
