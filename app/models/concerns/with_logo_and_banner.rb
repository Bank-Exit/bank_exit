module WithLogoAndBanner
  extend ActiveSupport::Concern

  ACCEPTED_CONTENT_TYPES = ['image/png', 'image/jpeg'].freeze

  included do
    include RemovableAttachments

    has_one_attached :logo do |attachable|
      attachable.variant :thumb, resize_to_limit: [100, 100], preprocessed: true
    end
    has_one_attached :banner do |attachable|
      attachable.variant :thumb, resize_to_limit: [1024, 768], preprocessed: true
    end

    validates :logo, :banner,
              content_type: {
                in: ACCEPTED_CONTENT_TYPES,
                spoofing_protection: true
              },
              size: { less_than: 1.megabyte }

    removable_attachments :logo, :banner
  end
end
