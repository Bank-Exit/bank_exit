require 'test_helper'

module Admin
  module Merchants
    class RefreshesTest < ActionDispatch::IntegrationTest
      AdminAccessTestHelper::ROLES.each do |role|
        test "should let a #{role} refresh the merchants" do
          sign_in_with_role(role)

          assert_refreshed
        end
      end

      test 'should require a login to refresh the merchants' do
        assert_no_enqueued_jobs(only: CallableJob) { refresh }

        assert_access_unauthenticated
      end

      test 'should refresh when the last sync ended long enough ago' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :success, ended_at: 11.minutes.ago)

        assert_refreshed
      end

      test 'should refresh when the last sync failed' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :error, ended_at: 1.minute.ago)

        assert_refreshed
      end

      test 'should ignore the clear syncs' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :success, mode: :clear, ended_at: 1.minute.ago)

        assert_refreshed
      end

      test 'should not refresh when the last sync has just ended' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :success, ended_at: 9.minutes.ago)

        assert_not_refreshed
      end

      test 'should not refresh when a sync is pending' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :pending, ended_at: nil)

        assert_not_refreshed
      end

      test 'should use the delay of the settings between two syncs' do
        sign_in_with_role(:super_admin)
        FactoryBot.create(:merchant_sync, :success, ended_at: 9.minutes.ago)

        Setting.current.update!(merchants_sync_delay: 5)

        assert_refreshed
      end

      test 'should not refresh when the synchronization is disabled' do
        sign_in_with_role(:super_admin)

        Setting.current.update!(merchants_sync_enabled: false)

        assert_not_refreshed(alert: I18n.t('admin.merchants.refreshes.create.disabled'))
      end

      private

      def assert_refreshed
        assert_difference -> { MerchantSync.pending.manual.count }, 1 do
          assert_enqueued_with(job: CallableJob, args: ['FetchMerchants', :manual]) { refresh }
        end

        assert_response :ok
        assert_equal I18n.t('admin.merchants.refreshes.create.notice'), flash[:notice]
      end

      def assert_not_refreshed(alert: I18n.t('admin.merchants.refreshes.create.alert', minutes: 10))
        assert_no_difference -> { MerchantSync.count } do
          assert_no_enqueued_jobs(only: CallableJob) { refresh }
        end

        assert_response :unprocessable_content
        assert_equal alert, flash[:alert]
      end

      def refresh
        post '/admin/merchants/refresh', as: :turbo_stream
      end
    end
  end
end
