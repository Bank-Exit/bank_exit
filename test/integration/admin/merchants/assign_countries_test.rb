require 'test_helper'

module Admin
  module Merchants
    class AssignCountriesTest < ActionDispatch::IntegrationTest
      %i[super_admin admin].each do |role|
        test "should let a #{role} assign the countries" do
          sign_in_with_role(role)

          post '/admin/merchants/assign_countries'

          assert_redirected_to admin_merchants_path
          assert_equal I18n.t('admin.merchants.assign_countries.create.notice'), flash[:notice]
        end
      end

      test_access_restricted_to %i[super_admin admin], 'assign the countries' do
        post '/admin/merchants/assign_countries'
      end
    end
  end
end
