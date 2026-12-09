require 'test_helper'

module Admin
  module Merchants
    class RefreshesTest < ActionDispatch::IntegrationTest
      include ActiveJob::TestHelper

      setup do
        sign_in_as(FactoryBot.create(:user, role: :super_admin))
      end

      teardown do
        sign_out
      end

      test 'should refresh when the last sync ended long enough ago' do
        FactoryBot.create(:merchant_sync, :success, ended_at: 11.minutes.ago)

        assert_refreshed
      end

      test 'should refresh when the last sync failed' do
        FactoryBot.create(:merchant_sync, :error, ended_at: 1.minute.ago)

        assert_refreshed
      end

      test 'should ignore the clear syncs' do
        FactoryBot.create(:merchant_sync, :success, mode: :clear, ended_at: 1.minute.ago)

        assert_refreshed
      end

      test 'should not refresh when the last sync has just ended' do
        FactoryBot.create(:merchant_sync, :success, ended_at: 9.minutes.ago)

        assert_not_refreshed
      end

      test 'should not refresh when a sync is pending' do
        FactoryBot.create(:merchant_sync, :pending, ended_at: nil)

        assert_not_refreshed
      end

      private

      def assert_refreshed
        assert_difference -> { MerchantSync.pending.manual.count }, 1 do
          assert_enqueued_with(job: CallableJob, args: ['FetchMerchants', :manual]) { refresh }
        end

        assert_response :ok
        assert_equal I18n.t('admin.merchants.refreshes.create.notice'), flash[:notice]
      end

      def assert_not_refreshed
        assert_no_difference -> { MerchantSync.count } do
          assert_no_enqueued_jobs(only: CallableJob) { refresh }
        end

        assert_response :unprocessable_content
        assert_equal I18n.t('admin.merchants.refreshes.create.alert', minutes: 10), flash[:alert]
      end

      def refresh
        post '/admin/merchants/refresh', as: :turbo_stream
      end
    end
  end
end
