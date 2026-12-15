module Admin
  class BaseController < ApplicationController
    include Localizable
    include Themable

    layout 'admin'

    before_action :set_bell_counter

    add_breadcrumb proc { I18n.t('admin.dashboards.show.title') }, :admin_dashboard_path

    private

    def set_bell_counter
      @bell_counter = {}

      if allowed_to?(:index?, Merchant, with: Admin::MerchantPolicy)
        @bell_counter[:deleted_merchants] = Merchant.deleted.any?
      end

      return unless allowed_to?(:index?, Comment, with: Admin::CommentPolicy)

      @bell_counter[:flagged_comments] = Comment.flagged.any?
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
