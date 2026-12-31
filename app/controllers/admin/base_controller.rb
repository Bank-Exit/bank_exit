module Admin
  class BaseController < ApplicationController
    include Localizable
    include Themable

    layout 'admin'

    before_action :render_whole_page, if: :render_whole_page?
    before_action :set_bell_counter

    add_breadcrumb proc { I18n.t('admin.dashboards.show.title') }, :admin_dashboard_path

    private

    # Turbo follows the redirect of a form by asking for a Turbo Stream: a list
    # would only answer with its filtered results, and the form would stay
    # displayed without the flash message. The downloaded formats keep theirs:
    # rewriting them as HTML would make the export actions answer with an
    # unknown format.
    def render_whole_page?
      request.get? && flash.any? && (request.format.html? || request.format.turbo_stream?)
    end

    def render_whole_page
      request.format = :html
    end

    # Counts of what is waiting for a decision, `nil` when there is nothing.
    def set_bell_counter
      @bell_counter = {}

      if allowed_to?(:index?, Merchant, with: Admin::MerchantPolicy)
        # Never removed by `Merchants::ClearOutdated`: to check manually.
        @bell_counter[:deleted_monero_merchants] = Merchant.deleted.monero.count.nonzero?
      end

      if allowed_to?(:index?, Directory, with: Admin::DirectoryPolicy)
        @bell_counter[:disabled_directories] = Directory.disabled.count.nonzero?
      end

      return unless allowed_to?(:index?, Comment, with: Admin::CommentPolicy)

      @bell_counter[:flagged_comments] = Comment.flagged.count.nonzero?
    end

    # Permitted Mobility attributes for every available locale.
    #
    # @example
    #   localized_attributes(:name) #=> [:name_fr, :name_es, ..., :name_en]
    def localized_attributes(*attributes)
      I18n.available_locales.flat_map do |locale|
        attributes.map { :"#{it}_#{Mobility.normalize_locale(locale)}" }
      end
    end

    def should_redirect_to_localized_path?
      false
    end
  end
end
