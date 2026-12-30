require 'test_helper'

class MobilitySearchableTest < ActiveSupport::TestCase
  test 'should assign a new attribute hash instead of mutating the inherited one' do
    parent = searchable_class
    child = Class.new(parent)
    inherited_attributes = parent.searchable_mobility_attributes

    parent.searchable_by(name: :string)
    child.searchable_by(description: :text)

    assert_empty inherited_attributes
    assert_equal({ name: :string }, parent.searchable_mobility_attributes)
    assert_equal({ name: :string, description: :text }, child.searchable_mobility_attributes)
  end

  private

  def searchable_class
    Class.new(ApplicationRecord) do
      include MobilitySearchable

      def self.mobility_attributes = %w[name description]
    end
  end
end
