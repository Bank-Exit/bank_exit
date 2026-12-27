class EcosystemItem < ApplicationRecord
  extend Mobility
  include RemovableAttachments

  translates :name, type: :string
  translates :description, type: :text

  has_one_attached :picture do |attachable|
    attachable.variant :small, resize_to_limit: [200, 200]
    attachable.variant :thumb, resize_to_limit: [100, 100]
  end

  removable_attachments :picture

  validates :url, safe_link: true
  validates :name_en, presence: true
  validates :description_en, presence: true
  validates :picture,
            content_type: {
              in: ['image/png', 'image/jpeg'],
              spoofing_protection: true
            },
            size: { less_than: 1.megabyte }

  scope :enabled, -> { where(enabled: true) }
end

# == Schema Information
#
# Table name: ecosystem_items
# Database name: primary
#
#  id         :integer          not null, primary key
#  url        :string
#  enabled    :boolean          default(TRUE), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
