module CategoryBadgesHelper
  # Badge and icon sizes of `#category_badge`.
  CATEGORY_BADGE_SIZES = {
    xs: %w[badge-xs size-3],
    sm: %w[badge-sm size-4],
    md: [nil, 'size-5']
  }.freeze

  # Badge of a category, on several lines when too long.
  #
  # @param label [String]
  # @param size [Symbol] :xs, :sm or :md
  # @param color [String] daisyUI color of the badge, e.g. "badge-secondary"
  # @param centered [Boolean] centered in a flex column
  # @yieldparam icon_size [String] size class of the icon to show before the
  #   label, if any
  def category_badge(label, size: :md, color: 'badge-warning', centered: false)
    badge_size, icon_size = CATEGORY_BADGE_SIZES.fetch(size)
    classes = ['badge h-auto py-0.5 whitespace-normal text-left', badge_size, color, { 'mx-auto': centered }]
    icon = yield(icon_size) if block_given?

    tag.span(class: class_names(classes)) do
      safe_join([icon, label].compact, ' ')
    end
  end
end
