class ApplicationDecorator < SimpleDelegator
  def self.wrap(collection)
    collection.map do |model|
      new(model)
    end
  end

  def object
    __getobj__
  end

  # Ignores sub-second differences between both timestamps on creation.
  def updated?
    updated_at.to_i != created_at.to_i
  end
end
