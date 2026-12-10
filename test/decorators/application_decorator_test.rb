require 'test_helper'

class ApplicationDecoratorTest < ActiveSupport::TestCase
  CREATED_AT = Time.zone.local(2025, 1, 1, 12, 0, 0)

  test 'should not consider a record updated less than a second after its creation as updated' do
    merchant = FactoryBot.build(:merchant, created_at: CREATED_AT, updated_at: CREATED_AT + 0.5.seconds)

    assert_not ApplicationDecorator.new(merchant).updated?
  end

  test 'should consider a record updated later as updated' do
    merchant = FactoryBot.build(:merchant, created_at: CREATED_AT, updated_at: CREATED_AT + 1.minute)

    assert_predicate ApplicationDecorator.new(merchant), :updated?
  end
end
