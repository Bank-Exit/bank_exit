require 'test_helper'

module Admin
  module Merchants
    class ReactivatesTest < ActionDispatch::IntegrationTest
      setup do
        @merchant = FactoryBot.create(:merchant, :deleted)
      end

      %i[super_admin admin moderator].each do |role|
        test "should let a #{role} reactivate a merchant" do
          sign_in_with_role(role)

          cache_expiration_count = count_calls(Merchant, :expire_cache!) do
            post "/admin/merchants/#{@merchant.to_param}/reactivate"
          end

          assert_equal 1, cache_expiration_count
          assert_nil @merchant.reload.deleted_at
          assert_redirected_to admin_merchants_path(show_deleted: true)
          assert_equal I18n.t('admin.merchants.reactivates.create.notice'), flash[:notice]
        end
      end

      test_access_restricted_to %i[super_admin admin moderator], 'reactivate a merchant' do
        post "/admin/merchants/#{@merchant.to_param}/reactivate"
      end
    end
  end
end
