class DirectoryBlueprint < Blueprinter::Base
  identifier :id

  field :name
  field :description
  field :category

  field :directory_url do |directory, _|
    url_helpers = Rails.application.routes.url_helpers
    url_helpers.directory_url(directory.to_param)
  end

  field :last_survey_on do |directory, _|
    directory.updated_at.iso8601
  end

  field :logo_url,
        if: ->(_, directory, _) { directory.logo.attached? } do |directory, _|
    url_helpers = Rails.application.routes.url_helpers
    url_helpers.rails_blob_url(directory.logo)
  end

  field :banner_url,
        if: ->(_, directory, _) { directory.banner.attached? } do |directory, _|
    url_helpers = Rails.application.routes.url_helpers
    url_helpers.rails_blob_url(directory.banner)
  end

  association :coin_wallets,
              name: :coins,
              blueprint: CoinWalletBlueprint, &:enabled_coin_wallets

  association :contact_ways,
              name: :contacts,
              blueprint: ContactWayBlueprint, &:enabled_contact_ways

  association :delivery_zones,
              blueprint: DeliveryZoneBlueprint, &:enabled_delivery_zones

  view :with_comments do
    association :comments,
                blueprint: CommentBlueprint do |record|
      record.available_comments.sort_by(&:created_at).reverse
    end
  end
end
