require 'test_helper'

class MerchantProposalTest < ActiveSupport::TestCase
  %i[name street postcode city country].each do |attribute|
    test "should require #{attribute}" do
      assert_matches validate_presence_of(attribute), MerchantProposal.new
    end
  end

  test 'should require a known category' do
    assert_matches validate_presence_of(:category), MerchantProposal.new
    assert_matches allow_values(*I18n.t('categories').keys.push(:other).map(&:to_s)).for(:category),
                   MerchantProposal.new
  end

  test 'should require known coins' do
    assert_matches validate_presence_of(:coins), MerchantProposal.new
    assert_matches allow_values(*MerchantProposal::ALLOWED_COINS.map(&:to_s)).for(:coins), MerchantProposal.new
    assert_not_matches allow_values(nil, '').for(:coins), MerchantProposal.new
  end

  test 'should accept a valid email address or none for its author' do
    assert_matches validate_presence_of(:proposition_from).allow_blank, MerchantProposal.new
    assert_matches allow_values(nil, '', 'foobar@example.com').for(:proposition_from), MerchantProposal.new
    assert_not_matches allow_value('foobar').for(:proposition_from), MerchantProposal.new
  end

  test 'should reject a contact selected without value' do
    [:phone, :email, :website, *MerchantProposal::CONTACT_ATTRIBUTES].each do |attribute|
      assert_matches allow_values(nil, 'foobar').for(attribute), MerchantProposal.new
      assert_not_matches allow_value('').for(attribute), MerchantProposal.new
    end
  end

  test 'should be invalid when the captcha is filled' do
    assert_matches validate_absence_of(:nickname), MerchantProposal.new
  end

  test 'should require the other category only when the category is other' do
    assert_not_matches validate_presence_of(:other_category),
                       FactoryBot.build_stubbed(:merchant_proposal, category: :bakery)
    assert_matches validate_presence_of(:other_category), FactoryBot.build_stubbed(:merchant_proposal, category: :other)
  end
end
