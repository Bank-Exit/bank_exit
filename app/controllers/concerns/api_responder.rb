module APIResponder
  extend ActiveSupport::Concern

  included do
    include Pagy::Method
  end

  # @param collection [ActiveRecord::Relation]
  def render_collection(collection, pagy:, blueprint: nil, type: nil, **)
    resource_class = collection.model

    blueprint ||= default_blueprint_for(resource_class)
    type      ||= default_type_for(resource_class)

    render json: {
      data: collection.map { |record| serialize_resource(record, blueprint, type: type, **) },
      meta: pagination_meta(pagy),
      links: pagy.urls_hash(absolute: true)
    }
  end

  def render_resource(resource, blueprint: nil, type: nil, **)
    resource_class = resource.class

    blueprint ||= default_blueprint_for(resource_class)
    type      ||= default_type_for(resource_class)

    render json: {
      data: serialize_resource(resource, blueprint, type: type, **),
      links: {
        self: request.url
      }
    }
  end

  private

  # The `id` is the one exposed by the blueprint `identifier`.
  def serialize_resource(record, blueprint, type:, **)
    attributes = blueprint.render_as_hash(record, **)

    {
      id: attributes[:id],
      type: type.to_s,
      attributes: attributes
    }
  end

  def pagination_meta(pagy)
    {
      current_page: pagy.page,
      total_pages: pagy.last,
      per_page: pagy.limit,
      items_count: pagy.count
    }
  end

  def default_type_for(klass)
    klass.name.underscore.pluralize.dasherize
  end

  def default_blueprint_for(klass)
    "#{klass.name}Blueprint".constantize
  rescue NameError
    raise ArgumentError, "Blueprint not found for #{klass.name}"
  end
end
