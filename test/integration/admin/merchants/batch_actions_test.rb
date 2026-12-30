require 'test_helper'

module Admin
  module Merchants
    class BatchActionsTest < ActionDispatch::IntegrationTest
      setup do
        @merchants = FactoryBot.create_list(:merchant, 2, :deleted)
      end

      %i[super_admin admin moderator].each do |role|
        test "should let a #{role} reactivate merchants" do
          sign_in_with_role(role)

          cache_expiration_count = count_calls(Merchant, :expire_cache!) do
            patch '/admin/merchants/batch_actions', params: batch_params
          end

          assert_equal 1, cache_expiration_count
          assert_equal([nil, nil], @merchants.map { it.reload.deleted_at })
          assert_redirected_to admin_merchants_path(show_deleted: true)
          assert_equal I18n.t('admin.merchants.batch_actions.update.notice'), flash[:notice]
        end

        test "should let a #{role} delete merchants" do
          sign_in_with_role(role)

          cache_expiration_count = count_calls(Merchant, :expire_cache!) do
            assert_difference(-> { Merchant.count }, -2) do
              delete '/admin/merchants/batch_actions', params: batch_params
            end
          end

          assert_equal 1, cache_expiration_count
          assert_redirected_to admin_merchants_path(show_deleted: true)
          assert_equal I18n.t('admin.merchants.batch_actions.destroy.notice'), flash[:notice]
        end
      end

      test 'should accept a scalar merchant id' do
        sign_in_with_role(:admin)

        patch '/admin/merchants/batch_actions', params: {
          batch_actions: { merchant_ids: @merchants.first.id }
        }

        assert_nil @merchants.first.reload.deleted_at
        assert_predicate @merchants.second.reload.deleted_at, :present?
        assert_redirected_to admin_merchants_path(show_deleted: true)
      end

      test_access_restricted_to %i[super_admin admin moderator], 'reactivate merchants' do
        patch '/admin/merchants/batch_actions', params: batch_params
      end

      test_access_restricted_to %i[super_admin admin moderator], 'delete merchants' do
        delete '/admin/merchants/batch_actions', params: batch_params
      end

      private

      def batch_params
        { batch_actions: { merchant_ids: Merchant.ids.join(',') } }
      end
    end
  end
end
