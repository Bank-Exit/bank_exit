# This class acts as a model (not related to the database)
# to interact more elegantly with the FAQs data.
class FAQ
  include ActiveModel::Model
  include ActiveModel::Attributes
  include Findable

  attribute :question, :string
  attribute :identifier, :string

  attr_accessor :content, :categories, :answer

  # @param category [String] e.g. "merchant", "directory", "kyc", "map"
  # @return [Array<FAQ>]
  def self.by_category(category)
    all.select { Array(it.categories).include?(category) }
  end
end
