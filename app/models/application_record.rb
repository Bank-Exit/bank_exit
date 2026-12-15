class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  def self.human_enum_name(enum_name, enum_value, locale: I18n.locale)
    I18n.t("activerecord.attributes.#{model_name.i18n_key}.#{enum_name.to_s.pluralize}.#{enum_value}", locale: locale)
  end

  # @param locale [Symbol, nil] only to the visitors browsing in this locale
  # @param admin [Boolean] only to the admins, whose layout follows this stream
  # @param exception [Exception, nil] shown with its backtrace in the flash
  def self.broadcast_flash(type, message, locale: nil, disappear: true, admin: false, exception: nil)
    Turbo::StreamsChannel.broadcast_prepend_to(
      [(:admin if admin), :flashes, locale].compact,
      target: 'flashes',
      partial: 'flash',
      locals: {
        flash_type: type.to_s,
        message: message,
        disappear: disappear,
        exception: exception
      }
    )
  end

  # Broadcasts an error to the admins only, in each locale, with the raw
  # exception and its backtrace: it stays displayed until they close it.
  #
  # @param message_key [String] translation key of the message
  # @param exception [Exception]
  def self.broadcast_admin_error(message_key, exception)
    I18n.available_locales.each do |locale|
      I18n.with_locale(locale) do
        broadcast_flash(
          :alert, I18n.t(message_key),
          locale: locale, disappear: false, admin: true, exception: exception
        )
      end
    end
  end

  def decorate
    decorator = "#{model_name}Decorator".constantize
    decorator.new(self)
  end
end
