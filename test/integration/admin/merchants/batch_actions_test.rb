require 'test_helper'

module Admin
  module Merchants
    class BatchActionsTest < ActionDispatch::IntegrationTest
      setup do
        @merchants = FactoryBot.create_list(:merchant, 2, :deleted)
      end

      %i[super_admin admin publisher].each do |role|
        test "should let a #{role} reactivate merchants" do
          sign_in_with_role(role)

          patch '/admin/merchants/batch_actions', params: batch_params

          assert_equal([nil, nil], @merchants.map { it.reload.deleted_at })
          assert_redirected_to admin_merchants_path(show_deleted: true)
          assert_equal I18n.t('admin.merchants.batch_actions.update.notice'), flash[:notice]
        end

        test "should let a #{role} delete merchants" do
          sign_in_with_role(role)

          assert_difference(-> { Merchant.count }, -2) { delete '/admin/merchants/batch_actions', params: batch_params }

          assert_redirected_to admin_merchants_path(show_deleted: true)
          assert_equal I18n.t('admin.merchants.batch_actions.destroy.notice'), flash[:notice]
        end
      end

      test_access_restricted_to %i[super_admin admin publisher], 'reactivate merchants' do
        patch '/admin/merchants/batch_actions', params: batch_params
      end

      test_access_restricted_to %i[super_admin admin publisher], 'delete merchants' do
        delete '/admin/merchants/batch_actions', params: batch_params
      end

      private

      def batch_params
        { batch_actions: { directory_ids: Merchant.ids.join(',') } }
      end
    end
  end
end
