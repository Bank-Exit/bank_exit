require 'test_helper'

module Admin
  module MerchantSyncSteps
    class RerunsTest < ActionDispatch::IntegrationTest
      include ActiveJob::TestHelper

      setup do
        merchant_sync = FactoryBot.create(:merchant_sync, :success_with_error, mode: :sync)
        @step = FactoryBot.create(:merchant_sync_step, :assign_country, :error, merchant_sync: merchant_sync)
      end

      test 'should let a super_admin run a failed step again in the background' do
        sign_in_with_role(:super_admin)

        assert_enqueued_with(job: CallableJob, args: ['MerchantSyncSteps::Rerun', @step]) { rerun }

        assert_predicate @step.reload, :pending?
        assert_redirected_to admin_merchant_syncs_path
        assert_equal notice, flash[:notice]
      end

      test 'should show the notice and close the modal as a Turbo Stream' do
        sign_in_with_role(:super_admin)

        post "/admin/merchant_sync_steps/#{@step.id}/rerun", as: :turbo_stream

        assert_response :ok
        assert_select 'turbo-stream[action="update"][target="modal"]'
        assert_select 'turbo-stream[action="prepend"][target="flashes"]',
                      text: /#{Regexp.escape(notice)}/
      end

      test 'should not run again a step which can not' do
        @step.success!
        sign_in_with_role(:super_admin)

        assert_no_enqueued_jobs { rerun }

        assert_access_denied
      end

      test 'should offer to run a failed step again next to its failure icon' do
        sign_in_with_role(:super_admin)

        get "/en/admin/merchant_syncs/#{@step.merchant_sync_id}", as: :turbo_stream

        assert_select "##{ActionView::RecordIdentifier.dom_id(@step)}" do
          assert_select %(a[data-turbo-method="post"][href="/en/admin/merchant_sync_steps/#{@step.id}/rerun"])
        end
      end

      test 'should not offer to run again a step which can not' do
        @step.success!
        sign_in_with_role(:super_admin)

        get "/en/admin/merchant_syncs/#{@step.merchant_sync_id}", as: :turbo_stream

        assert_select %(a[href$="/rerun"]), count: 0
      end

      test_access_restricted_to %i[super_admin], 'run a failed step again' do
        rerun
      end

      private

      def rerun
        post "/admin/merchant_sync_steps/#{@step.id}/rerun"
      end

      def notice
        I18n.t('admin.merchant_sync_steps.reruns.create.notice', step: @step.message_for_step)
      end
    end
  end
end
