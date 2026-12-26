module NostrEventsHelper
  # @return [String] daisyUI `status-*` class
  def nostr_event_status_class(nostr_event)
    {
      pending: 'status-primary',
      success: 'status-success',
      error: 'status-error'
    }.fetch(nostr_event.status.to_sym)
  end
end
