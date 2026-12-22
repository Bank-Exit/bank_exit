# Wraps a model in the decorator named after it, e.g. `BlogDecorator` for a
# `Blog`.
module Decoratable
  extend ActiveSupport::Concern

  class_methods do
    # Also available on a relation, whose records are then the only decorated.
    #
    # @return [Array<ApplicationDecorator>]
    def decorated
      all.map(&:decorate)
    end
  end

  def decorate
    decorator = "#{model_name}Decorator".constantize
    decorator.new(self)
  end
end
