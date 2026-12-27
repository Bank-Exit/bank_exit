class Announcement < ApplicationRecord
  extend Mobility
  include RemovableAttachments

  enum :mode,
       { default: 0, info: 1, success: 2, warning: 3, error: 4 },
       default: :default,
       validate: true

  has_one_attached :picture do |attachable|
    attachable.variant :small, resize_to_limit: [200, 200]
    attachable.variant :thumb, resize_to_limit: [100, 100]
  end

  removable_attachments :picture

  translates :title, type: :string
  translates :description, type: :text
  translates :link_to_visit, type: :string

  validates :title_en, presence: true
  validates :description_en, presence: true
  validates(*I18n.available_locales.map { :"link_to_visit_#{Mobility.normalize_locale(it)}" },
            safe_link: true)
  validates :picture,
            content_type: {
              in: ['image/png', 'image/jpeg'],
              spoofing_protection: true
            },
            size: { less_than: 1.megabyte }

  scope :enabled, -> { where(enabled: true) }
  scope :disabled, -> { where(enabled: false) }
  scope :expired, -> { where(unpublished_at: ...Time.current) }
  scope :unexpired, -> { where(unpublished_at: [nil, Time.current..]) }
  scope :published, lambda {
    where(
      arel_table[:published_at].lteq(Time.current).or(
        arel_table[:published_at].eq(nil)
      )
    ).where(
      arel_table[:unpublished_at].gt(Time.current).or(
        arel_table[:unpublished_at].eq(nil)
      )
    )
  }

  def expired?
    return false unless unpublished_at

    unpublished_at < Time.current
  end

  # @return [Symbol] what the visitors see, unlike `enabled` alone
  def status
    return :disabled unless enabled?
    return :expired if expired?
    return :scheduled if published_at&.future?

    :online
  end
end

# == Schema Information
#
# Table name: announcements
# Database name: primary
#
#  id             :integer          not null, primary key
#  locale         :string
#  mode           :integer
#  published_at   :datetime
#  unpublished_at :datetime
#  enabled        :boolean          default(TRUE), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
