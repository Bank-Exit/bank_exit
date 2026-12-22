class ApplicationDecorator < SimpleDelegator
  def object
    __getobj__
  end

  # Ignores sub-second differences between both timestamps on creation.
  def updated?
    updated_at.to_i != created_at.to_i
  end
end
