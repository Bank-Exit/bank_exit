class StaticContent
  include ActiveModel::Model
  include ActiveModel::Attributes
  include Decoratable
  include Findable

  attr_accessor :model

  def initialize(model)
    super
    @model = model.with_indifferent_access
  end

  def to_param
    identifier
  end

  def persisted?
    true
  end

  def render_template
    @render_templates ||= {}
    @render_templates[I18n.locale] ||= ApplicationController.renderer.render(
      template: template,
      formats: [:html],
      layout: false,
      assigns: {
        record: self
      }
    )

    @render_templates[I18n.locale]
  end

  # Locales whose content is really translated: the other ones display the
  # title or the text of the default locale.
  #
  # @return [Array<Symbol>]
  def translated_locales
    @translated_locales ||= I18n.available_locales.select do |locale|
      self.class.row_in?(locale, identifier) && template_in?(locale)
    end
  end

  private

  def template_in?(locale)
    template_paths(locale).any?
  end

  # A template without locale in its name is shared by all of them.
  def template_paths(locale)
    Rails.root.glob("app/views/#{template}.{#{locale}.html,html}.*")
  end

  # Template of the current locale as written, or the one of the default
  # locale shown in its place.
  def template_source
    paths = template_paths(I18n.locale).presence || template_paths(I18n.default_locale)

    paths.first.read
  end

  def template
    @template ||= "#{self.class.model_name.plural}/#{identifier.underscore}/show"
  end
end
