require 'test_helper'

module Admin
  module MerchantSyncs
    class FailedStepsRerunsTest < ActionDispatch::IntegrationTest
      include ActiveJob::TestHelper

      setup do
        @merchant_sync = FactoryBot.create(:merchant_sync, :success_with_error, mode: :sync)
        @country_step = create_step(:assign_country, :error)
        @time_zone_step = create_step(:assign_time_zone, :error)
      end

      test 'should offer to run the failed steps again from the details of the sync' do
        sign_in_with_role(:super_admin)

        get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

        assert_select 'a[href$="/failed_steps_rerun"]', count: 1
      end

      test 'should let a super_admin run the failed steps again in a single job' do
        diff_step = create_step(:diff_change, :error)
        sign_in_with_role(:super_admin)

        assert_enqueued_with(job: CallableJob, args: ['MerchantSyncSteps::Rerun', @country_step, @time_zone_step]) do
          rerun
        end

        assert_predicate @country_step.reload, :pending?
        assert_predicate diff_step.reload, :error?
        assert_redirected_to admin_merchant_syncs_path
        assert_equal notice(count: 2), flash[:notice]
      end

      test 'should show the notice and close the modal as a Turbo Stream' do
        sign_in_with_role(:super_admin)

        post "/admin/merchant_syncs/#{@merchant_sync.id}/failed_steps_rerun", as: :turbo_stream

        assert_response :ok
        assert_select 'turbo-stream[action="update"][target="modal"]'
        assert_select 'turbo-stream[action="prepend"][target="flashes"]',
                      text: /#{Regexp.escape(notice(count: 2))}/
      end

      test 'should not run again the steps of a sync without failed step which can run again' do
        [@country_step, @time_zone_step].each(&:success!)
        sign_in_with_role(:super_admin)

        assert_no_enqueued_jobs { rerun }

        assert_access_denied
      end

      test 'should offer to run the failed steps again at the bottom of the details of the sync' do
        sign_in_with_role(:super_admin)

        get "/en/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

        path = "/en/admin/merchant_syncs/#{@merchant_sync.id}/failed_steps_rerun"

        assert_select %(a[data-turbo-method="post"][href="#{path}"])
      end

      test_access_restricted_to %i[super_admin], 'run the failed steps of a sync again' do
        rerun
      end

      private

      def create_step(step, status)
        FactoryBot.create(:merchant_sync_step, step, status, merchant_sync: @merchant_sync)
      end

      def rerun
        post "/admin/merchant_syncs/#{@merchant_sync.id}/failed_steps_rerun"
      end

      def notice(count:)
        I18n.t('admin.merchant_syncs.failed_steps_reruns.create.notice', count: count)
      end
    end
  end
end
