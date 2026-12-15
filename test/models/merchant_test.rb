require 'test_helper'

class MerchantTest < ActiveSupport::TestCase
  test 'should only find the merchants with the French country code in France' do
    in_france = FactoryBot.create(:merchant, country: 'FR')
    FactoryBot.create(:merchant, country: 'France')
    FactoryBot.create(:merchant, country: 'BE')

    assert_equal [in_france], Merchant.in_france
  end

  test 'should average the ratings of the comments which are not flagged' do
    merchant = FactoryBot.create(:merchant)
    FactoryBot.create(:comment, commentable: merchant, rating: 5)
    FactoryBot.create(:comment, commentable: merchant, rating: 4)
    FactoryBot.create(:comment, :flagged, commentable: merchant, rating: 1)

    assert_in_delta 4.5, merchant.average_rating
  end

  test 'should not average the ratings of flagged comments only' do
    merchant = FactoryBot.create(:merchant)
    FactoryBot.create(:comment, :flagged, commentable: merchant)

    assert_nil merchant.average_rating
  end

  test 'should list the deleted and the available merchants apart' do
    available = FactoryBot.create_list(:merchant, 2)
    deleted = FactoryBot.create(:merchant, :deleted)

    assert_equal [deleted], Merchant.deleted
    assert_contains_exactly available, Merchant.available
  end

  test 'should be available until deleted' do
    merchant = FactoryBot.create(:merchant)

    assert_predicate merchant, :available?
    assert_not_predicate merchant, :deleted?
  end

  test 'should not be available once deleted' do
    merchant = FactoryBot.create(:merchant, :deleted)

    assert_predicate merchant, :deleted?
    assert_not_predicate merchant, :available?
  end

  test 'should be deleted now by default' do
    freeze_time
    merchant = FactoryBot.create(:merchant)

    merchant.soft_delete!

    assert_equal Time.current, merchant.deleted_at
  end

  test 'should be deleted at the given time' do
    freeze_time
    merchant = FactoryBot.create(:merchant)

    merchant.soft_delete!(at: 2.days.ago)

    assert_equal 2.days.ago, merchant.deleted_at
  end

  test 'should be undeleted' do
    merchant = FactoryBot.create(:merchant, :deleted)

    merchant.undelete!

    assert_nil merchant.deleted_at
  end

  {
    name: ['The DENTIST show', 'The dentist show', 'The DenTist show'],
    full_address: ['1 street dentist, MyCity', '1 DENTIST street, MyCity'],
    description: ['Lorem ipsum dentist dolor sit amet', 'Lorem ipsum DeNtIsT sit amet'],
    category: %w[dentist DENTIST]
  }.each do |attribute, matching_values|
    test "should search the merchants by #{attribute}, whatever the case" do
      matching = matching_values.map { FactoryBot.create(:merchant, attribute => it) }
      FactoryBot.create(:merchant, attribute => 'Does not match')

      assert_contains_exactly matching, Merchant.by_query('dentist')
    end
  end

  test 'should search the merchants by exact identifier' do
    merchant = FactoryBot.create(:merchant, identifier: 'dentist')
    FactoryBot.create(:merchant, identifier: 'dent')
    FactoryBot.create(:merchant, identifier: 'hotel')

    assert_equal [merchant], Merchant.by_query('dentist')
  end

  test 'should list the merchants of a category' do
    merchant = FactoryBot.create(:merchant, category: 'handicraft')
    FactoryBot.create(:merchant, category: 'restaurant')

    assert_equal [merchant], Merchant.by_category('handicraft')
  end

  test 'should list the sorted countries of the available merchants' do
    FactoryBot.create_list(:merchant, 2, country: 'FR')
    FactoryBot.create(:merchant, country: 'CH')
    FactoryBot.create(:merchant, country: nil)
    FactoryBot.create(:merchant, :deleted, country: 'DE')

    assert_equal %w[CH FR], Merchant.available_countries
  end

  test 'should keep the same cache version until the cache expires' do
    with_memory_cache do
      assert_equal Merchant.cache_version, Merchant.cache_version
    end
  end

  test 'should change the cache version when the cache expires' do
    with_memory_cache do
      assert_changes -> { Merchant.cache_version } do
        Merchant.expire_cache!
      end
    end
  end

  test 'should expire the caches built from the merchants' do
    with_memory_cache do
      Merchant.available_countries # Caches an empty list
      FactoryBot.create(:merchant, country: 'FR')

      assert_changes -> { Merchant.available_countries }, from: [], to: %w[FR] do
        Merchant.expire_cache!
      end
    end
  end

  %i[bitcoin monero june].each do |coin|
    test "should list the #{coin} merchants" do
      merchant = FactoryBot.create(:merchant, coin => true)
      (%i[bitcoin monero june] - [coin]).each do |other_coin|
        FactoryBot.create(:merchant, other_coin => true, coin => false)
      end

      assert_equal [merchant], Merchant.public_send(coin)
    end
  end

  private

  # The test environment uses a null store, which caches nothing.
  def with_memory_cache
    original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    yield
  ensure
    Rails.cache = original_cache
  end
end
