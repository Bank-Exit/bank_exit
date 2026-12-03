require 'rails_helper'

RSpec.describe EcosystemItem do
  it { is_expected.to validate_presence_of(:name_en) }
  it { is_expected.to validate_presence_of(:description_en) }

  it { is_expected.to validate_content_type_of(:picture).allowing('image/png', 'image/jpeg') }
  it { is_expected.to validate_size_of(:picture).less_than(1.megabyte) }
end
