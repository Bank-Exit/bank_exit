module ImagesHelper
  # Image of the light theme, followed by its `-dark` variant (e.g.
  # `banner-dark.jpg` for `banner.jpg`) shown on the dark theme, when the
  # variant exists. Both are lazy by default: the browser does not load the
  # image hidden by the current theme.
  #
  # @param source [String] path of the light image, in `app/assets/images`
  # @return [ActiveSupport::SafeBuffer]
  def themed_image_tag(source, **options)
    dark_source = source.sub(/(?=\.\w+\z)/, '-dark')

    return image_tag(source, **options) unless Rails.root.join('app/assets/images', dark_source).exist?

    options = options.reverse_merge(loading: :lazy)

    safe_join(
      [
        image_tag(source, **options, class: class_names(options[:class], 'dark:hidden')),
        image_tag(dark_source, **options, class: class_names(options[:class], 'hidden dark:block'))
      ]
    )
  end
end
