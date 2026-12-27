module Merchants
  # Some trolls could remove data for nothing on OSM. This service
  # helps to identify if a removal is legit or a dirty one by opening
  # an issue at Github with removed merchant references.
  class CheckAndReportRemovedOnOSM < ApplicationService
    include Rails.application.routes.url_helpers

    # Raised instead of disabling a large part of the map at once.
    class TooManyRemovals < StandardError; end

    # Largest share of the available merchants disabled by a single sync.
    MAX_REMOVED_RATIO = 0.1

    # Always accepted, whatever their share of the merchants.
    ACCEPTED_REMOVALS = 50

    attr_reader :geojson_merchant_ids

    def initialize(geojson_merchant_ids)
      @geojson_merchant_ids = geojson_merchant_ids
    end

    # @raise [TooManyRemovals]
    def call
      @diff_ids = Merchant.pluck(:original_identifier) - geojson_merchant_ids

      ensure_plausible_removals!

      # Soft delete the merchants removed from OSM
      all_merchants.available.update_all(deleted_at: Time.current)

      return unless FeatureFlag.enabled?(:github)

      # Report to Github issue merchants removed from OSM
      # but still present in Bank-Exit map.
      GithubAPI.new.update_issue!(github_issue_id, body: body)
    end

    private

    def ensure_plausible_removals!
      removed_count = all_merchants.available.count
      return if removed_count <= ACCEPTED_REMOVALS

      available_count = Merchant.available.count
      return if removed_count <= available_count * MAX_REMOVED_RATIO

      raise TooManyRemovals, "#{removed_count} of the #{available_count} merchants are missing on OpenStreetMap"
    end

    def body
      if merchants_list.none?
        <<~MARKDOWN
          There are no Monero/June merchants disabled for now 🎉

          ---

          *Note: this issue has been automatically updated from bank-exit website using the Github API.*
        MARKDOWN
      else
        <<~MARKDOWN
          **#{merchants_list.count}** Monero and/or June merchants seems to have been removed on OpenStreetMap but are still present in Bank-Exit.org website.
          Please check the relevance of the information below:

          #{merchants_list.join("\n")}

          ---

          *Note: this issue has been automatically updated from bank-exit website using the Github API.*
        MARKDOWN
      end
    end

    def all_merchants
      @all_merchants ||=
        Merchant
        .where(original_identifier: @diff_ids)
        .order(deleted_at: :desc)
    end

    def monero_june_merchants
      all_merchants.merge(Merchant.monero.or(Merchant.june)).decorated
    end

    def merchants_list
      @merchants_list ||= monero_june_merchants.map do |merchant|
        <<~MARKDOWN
          - [ ] **#{merchant.name}** [##{merchant.public_identifier}] #{merchant.formatted_country}
            - Date: #{I18n.l(merchant.deleted_at)}
            - Coins: #{merchant.coins.map(&:capitalize).join(', ')}
            - [On Bank-Exit](#{merchant_url(merchant, debug: 'true')})
            - [On OpenStreetMap](#{merchant.osm_link})
        MARKDOWN
      end
    end

    def github_issue_id
      ENV.fetch('GITHUB_REPORT_REMOVED_MERCHANTS_ISSUE_ID')
    end
  end
end
