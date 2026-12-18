require 'test_helper'

class MerchantSearchQueryTest < ActiveSupport::TestCase
  test 'should split the text and the filters' do
    query = MerchantSearchQuery.new('organic coins:xmr,btc bakery country:fr')

    assert_equal 'organic bakery', query.text
    assert_equal({ coins: %w[monero bitcoin], country: ['FR'] }, query.filters)
  end

  test 'should parse the continent and the category filters' do
    query = MerchantSearchQuery.new('continent:eu category:Bakery')

    assert_equal({ continent: ['EU'], category: ['bakery'] }, query.filters)
  end

  {
    'fr' => %w[FR], 'Allemagne' => %w[DE], 'royaume-uni' => %w[GB], 'allem' => %w[DE],
    'fr,belgique' => %w[FR BE], 'xk' => %w[XK], 'zz' => %w[ZZ]
  }.each do |value, codes|
    test "should read the #{value} country as #{codes.to_sentence} in French" do
      I18n.with_locale(:fr) do
        assert_equal codes, MerchantSearchQuery.new("country:#{value}").filters[:country]
      end
    end
  end

  {
    'eu' => %w[EU], 'Océanie' => %w[OC], 'amerique-du-sud' => %w[SA],
    'amerique' => %w[NA SA], 'xx' => %w[XX]
  }.each do |value, codes|
    test "should read the #{value} continent as #{codes.to_sentence} in French" do
      I18n.with_locale(:fr) do
        assert_equal codes, MerchantSearchQuery.new("continent:#{value}").filters[:continent]
      end
    end
  end

  {
    'sage-femme' => %w[midwife], 'Café' => %w[cafe], 'boulang' => %w[bakery],
    'mobile_phone' => %w[mobile_phone], 'boulangerie,patisserie' => %w[bakery pastry],
    'bar' => %w[bar], 'unknown_category' => %w[unknown_category]
  }.each do |value, keys|
    test "should read the #{value} category as #{keys.to_sentence} in French" do
      I18n.with_locale(:fr) do
        assert_equal keys, MerchantSearchQuery.new("category:#{value}").filters[:category]
      end
    end
  end

  {
    'btc' => 'bitcoin', 'xbt' => 'bitcoin', 'Bitcoin' => 'bitcoin',
    'LN' => 'lightning', 'XMR' => 'monero',
    'g1' => 'june', 'xg1' => 'june', 'xau' => 'gold', 'xag' => 'silver'
  }.each do |value, coin|
    test "should read the #{value} coin as #{coin}" do
      assert_equal [coin], MerchantSearchQuery.new("coins:#{value}").filters[:coins]
    end
  end

  test 'should ignore the unknown coins' do
    assert_equal ['monero'], MerchantSearchQuery.new('coins:doge,xmr,monero').filters[:coins]
  end

  test 'should only have unknown values without a known coin or state' do
    assert_predicate MerchantSearchQuery.new('coins:doge'), :only_unknown_values?
    assert_predicate MerchantSearchQuery.new('coins:xmr is:closed'), :only_unknown_values?
    assert_not_predicate MerchantSearchQuery.new('coins:doge,xmr is:closed,open'), :only_unknown_values?
    assert_not_predicate MerchantSearchQuery.new('bakery'), :only_unknown_values?
  end

  {
    'open' => %w[open], 'NoKYC' => %w[nokyc], 'new,delivery' => %w[new delivery],
    'ouvert' => %w[open], 'sans-kyc' => %w[nokyc], 'livraison' => %w[delivery],
    'closed,onchain' => %w[onchain], 'closed' => []
  }.each do |value, states|
    test "should read the #{value} states as #{states.to_sentence.presence || 'none'} in French" do
      I18n.with_locale(:fr) do
        assert_equal states, MerchantSearchQuery.new("is:#{value}").filters[:is]
      end
    end
  end

  test 'should give the states as options of FilterMerchants' do
    query = MerchantSearchQuery.new('coins:xmr is:open,new,delivery,nokyc,onchain')

    expected = {
      coins: ['monero'],
      open_now: true, recently_added: true, delivery: true, no_kyc: true, onchain_only: true
    }

    assert_equal expected, query.merchant_filters
  end

  test 'should give the parameters of the map listing the same merchants' do
    query = MerchantSearchQuery.new('bio coins:xmr,btc country:FR category:bakery is:open,nokyc')

    expected = {
      search: 'bio', coins: %w[monero bitcoin], country: 'FR', category: 'bakery',
      open_now: '1', no_kyc: '1'
    }

    assert_equal expected, query.map_params
  end

  test 'should leave out the filters without value' do
    query = MerchantSearchQuery.new('continent: bio coins:, category:wood')

    assert_equal 'bio', query.text
    assert_equal({ category: ['wood'] }, query.filters)
  end

  test 'should give no parameters of the map without filter' do
    assert_nil MerchantSearchQuery.new('bio').map_params
  end

  test 'should give no parameters of the map with several countries' do
    assert_nil MerchantSearchQuery.new('country:FR,BE').map_params
  end

  test 'should give the filters without state as options of FilterMerchants' do
    query = MerchantSearchQuery.new('country:FR')

    assert_equal({ country: ['FR'] }, query.merchant_filters)
  end

  test 'should keep the last value of a filter given twice' do
    assert_equal({ country: ['DE'] }, MerchantSearchQuery.new('country:FR country:DE').filters)
  end

  test 'should keep the unknown filters in the text, without the empty ones' do
    query = MerchantSearchQuery.new('city:Paris country:')

    assert_equal 'city:Paris', query.text
    assert_empty query.filters
  end

  test 'should be present with a text or a filter only' do
    assert_predicate MerchantSearchQuery.new('bakery'), :present?
    assert_predicate MerchantSearchQuery.new('country:FR'), :present?
    assert_not_predicate MerchantSearchQuery.new(nil), :present?
  end
end
