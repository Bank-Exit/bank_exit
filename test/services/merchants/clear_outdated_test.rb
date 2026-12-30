require 'test_helper'

module Merchants
  class ClearOutdatedTest < ActiveSupport::TestCase
    setup do
      @recently_deleted = %i[bitcoin monero june].map { FactoryBot.create(:merchant, it, deleted_at: 1.day.ago) }
      @deleted_long_ago = %i[bitcoin monero june].index_with do |coin|
        FactoryBot.create(:merchant, coin, deleted_at: 1.month.ago)
      end
      @available_merchant = FactoryBot.create(:merchant, :monero, deleted_at: nil)
    end

    test 'should destroy every merchant without Monero or June deleted long ago' do
      destroyed = [
        @deleted_long_ago[:bitcoin],
        FactoryBot.create(:merchant, :lightning, deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, :lightning_contactless, deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, silver: true, coins: %w[silver], deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, gold: true, coins: %w[gold], deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, coins: [], deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, :bitcoin, silver: true, coins: %w[silver], deleted_at: 1.month.ago)
      ]

      cache_expiration_count = count_calls(Merchant, :expire_cache!) do
        assert_difference(-> { Merchant.count }, -destroyed.size) { ClearOutdated.call }
      end

      assert_equal 1, cache_expiration_count
      destroyed.each { |merchant| assert_not Merchant.exists?(merchant.id) }
    end

    test 'should keep the recent, available, Monero and June merchants' do
      kept = [
        *@recently_deleted,
        @deleted_long_ago[:monero],
        @deleted_long_ago[:june],
        @available_merchant,
        FactoryBot.create(:merchant, :bitcoin, :monero, deleted_at: 1.month.ago),
        FactoryBot.create(:merchant, :lightning, :june, deleted_at: 1.month.ago)
      ]

      ClearOutdated.call

      assert_equal kept.map(&:id).sort, Merchant.ids.sort
    end

    test 'should track the sync and its steps as succeeded' do
      ClearOutdated.call

      assert_equal %w[success success success], sync_statuses
    end

    test 'should track the clearing as failed when the destruction fails' do
      # The service memoizes its outdated merchants: make their destruction fail.
      failing_service = lambda do |original, *args|
        original.call(*args).tap do |service|
          service.send(:outdated_merchants).define_singleton_method(:destroy_all) do
            raise StandardError, 'Foobar error'
          end
        end
      end

      stub_method(ClearOutdated, :new, failing_service) do
        cache_expiration_count = count_calls(Merchant, :expire_cache!) do
          assert_no_difference(-> { Merchant.count }) { ClearOutdated.call }
        end

        assert_equal 1, cache_expiration_count
      end

      assert_equal %w[error success error], sync_statuses
    end

    private

    # @return [Array<String>] the statuses of the sync, of its fetch step and of its clear step
    def sync_statuses
      merchant_sync = MerchantSync.last
      steps = merchant_sync.merchant_sync_steps

      [merchant_sync.status, steps.fetch_outdated.first.status, steps.clear_outdated.first.status]
    end
  end
end
