module AnnouncementsHelper
  def announcement_alert_type(mode)
    case mode
    when 'success' then 'alert-success'
    when 'info' then 'alert-info'
    when 'warning' then 'alert-warning'
    when 'error' then 'alert-error'
    else
      ''
    end
  end

  def announcement_status_by_mode(mode)
    case mode
    when 'success' then 'status-success'
    when 'info' then 'status-info'
    when 'warning' then 'status-warning'
    when 'error' then 'status-error'
    else
      ''
    end
  end

  def announcement_publication_status(status)
    case status
    when :online then 'status-success'
    when :scheduled then 'status-info'
    when :disabled then 'status-error'
    else
      ''
    end
  end

  # Whether the announcement link leads outside of the website.
  # Relative paths and links to bank-exit.org are internal.
  def announcement_external_link?(url)
    url.match?(%r{\Ahttps?://}i) &&
      !url.match?(%r{\Ahttps?://bank-exit\.org/}i)
  end
end
