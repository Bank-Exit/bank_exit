require 'test_helper'

class APITokenTest < ActiveSupport::TestCase
  %i[name token].each do |attribute|
    test "should require #{attribute}" do
      assert_matches validate_presence_of(attribute), APIToken.new
    end
  end

  test 'should require a unique token' do
    assert_matches validate_uniqueness_of(:token), FactoryBot.create(:api_token)
  end

  test 'should encrypt the token and find it by its clear value' do
    api_token = FactoryBot.create(:api_token)
    clear_token = api_token.token
    encrypted_token = api_token.reload.read_attribute_before_type_cast(:token)

    assert_not_equal clear_token, encrypted_token
    assert_equal api_token, APIToken.find_by(token: clear_token)
  end

  { 'in the future' => 2.months.from_now, 'missing' => nil }.each do |description, expired_at|
    test "should be live when enabled and its expiration date is #{description}" do
      assert_predicate FactoryBot.create(:api_token, enabled: true, expired_at: expired_at), :live?
    end
  end

  test 'should not be live when expired' do
    assert_not_predicate FactoryBot.create(:api_token, enabled: true, expired_at: 2.days.ago), :live?
  end

  test 'should not be live when disabled' do
    assert_not_predicate FactoryBot.create(:api_token, enabled: false, expired_at: 2.days.from_now), :live?
  end
end
