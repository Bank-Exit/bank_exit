module MerchantSyncsHelper
  # Beyond this count of merchants, a payload is too heavy to display: it is
  # downloaded as JSON instead, unless in debug mode.
  MAX_DISPLAYED_MERCHANTS = 100

  # @param count [Integer] merchants of the payload
  def merchant_sync_payload_displayed?(count)
    count <= MAX_DISPLAYED_MERCHANTS || params[:debug] == 'true'
  end

  # @return [String] daisyUI `status-*` class
  def merchant_sync_status_class(merchant_sync)
    {
      pending: 'status-primary motion-safe:animate-pulse',
      success: 'status-success',
      error: 'status-error',
      success_with_error: 'status-warning'
    }.fetch(merchant_sync.status.to_sym)
  end

  # Links the URLs of a colorized payload, then highlights the searched
  # query: highlighted first, a URL would be cut by the `<mark>` tags.
  #
  # @param html [String] payload colorized by {JSONHighlighter} or {JSONDiff}
  def merchant_sync_payload_html(html)
    linked_html = AutoLinker.call(html, link: :urls, attributes: { target: :_blank, rel: 'noopener' })
    return linked_html if params[:query].blank?

    highlight(linked_html, params[:query], sanitize: false)
  end
end
