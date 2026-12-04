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

  def announcement_color_by_mode(mode)
    case mode
    when 'success' then 'badge-success'
    when 'info' then 'badge-info'
    when 'warning' then 'badge-warning'
    when 'error' then 'badge-error'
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
