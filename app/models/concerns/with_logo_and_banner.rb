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

  # Deterministic color derived from a stable identifier, used for the
  # initials placeholder background and the banner fallback. Unlike the name,
  # the identifier does not change with the locale or edits, so the color
  # stays consistent across languages and name updates.
  #
  # @return [String] CSS hex color, e.g. "#10A686"
  def identity_color
    identity_color_source.to_rgb
  end

  private

  # Stable string used to derive the identity color. Models with a better
  # stable identifier (e.g. an OSM reference) should override this.
  #
  # @return [String]
  def identity_color_source
    "#{model_name.singular}/#{id}"
  end
end
