module MerchantSyncStepsHelper
  # Failed attempts of a step and, while it is retrying, a countdown
  # to the next attempt. Built with tags only, as it is rendered inside
  # a `<pre>` where line breaks show.
  #
  # @param merchant_sync_step [MerchantSyncStep]
  def merchant_sync_step_retries(merchant_sync_step)
    return unless merchant_sync_step.retried?

    tag.span(class: 'text-xs text-warning-strong') do
      safe_join(
        [
          t('merchant_sync_steps.failed_attempts', count: merchant_sync_step.retries_count),
          (merchant_sync_step_next_retry(merchant_sync_step) if merchant_sync_step.retrying?)
        ].compact,
        ' · '
      )
    end
  end

  private

  def merchant_sync_step_next_retry(merchant_sync_step)
    seconds = merchant_sync_step.seconds_before_retry

    tag.span(
      data: {
        controller: 'retry-countdown',
        retry_countdown_at_value: merchant_sync_step.next_retry_at.iso8601
      }
    ) do
      safe_join(
        [
          tag.span(
            t(
              'merchant_sync_steps.next_retry_html',
              seconds: tag.span(seconds, data: { retry_countdown_target: 'seconds' })
            ),
            hidden: seconds.zero?,
            data: { retry_countdown_target: 'waiting' }
          ),
          tag.span(
            t('merchant_sync_steps.retry_running'),
            hidden: seconds.positive?,
            data: { retry_countdown_target: 'running' }
          )
        ]
      )
    end
  end
end
