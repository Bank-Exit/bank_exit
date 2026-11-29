class MerchantReportIssue < GithubIssue
  include Rails.application.routes.url_helpers

  attr_reader :merchant, :merchant_report

  def initialize(merchant, merchant_report)
    @merchant = merchant
    @merchant_report = merchant_report
  end

  private

  def title
    "Anomaly on merchant: `#{merchant.name}`"
  end

  def body
    <<~MARKDOWN
      An anomaly has been identified on the **#{merchant.name}** merchant. Please take a look and update on OpenStreetMap accordingly:

      #{quote(merchant_report.description)}

      ---

      - Merchant on Bank-Exit: #{merchant_en_url(merchant)}
      - Merchant on OpenStreetMap: #{merchant.osm_link}

      #{FOOTER}
    MARKDOWN
  end

  def labels
    %w[merchant anomaly]
  end
end
