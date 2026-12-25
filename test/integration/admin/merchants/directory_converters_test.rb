require 'test_helper'

module Admin
  module Merchants
    class DirectoryConvertersTest < ActionDispatch::IntegrationTest
      setup do
        @merchant = FactoryBot.create(:merchant, name: 'John Doe', description: 'Lorem Ipsum', full_address: 'Paris',
                                                 coins: [:bitcoin], contact_twitter: 'https://x.com/johnDoe')
      end

      %i[super_admin admin publisher].each do |role|
        test "should let a #{role} convert a merchant into a disabled directory" do
          sign_in_with_role(role)

          assert_difference(-> { Directory.count }, 1) { convert }

          assert_redirected_to edit_admin_directory_path(Directory.last)
          assert_equal I18n.t('admin.merchants.directory_converters.create.notice'), flash[:notice]
        end

        test "should not let a #{role} convert a merchant into a directory twice" do
          FactoryBot.create(:directory, merchant: @merchant)
          sign_in_with_role(role)

          assert_no_difference(-> { Directory.count }) { convert }

          assert_access_denied
        end
      end

      test_access_restricted_to %i[super_admin admin publisher], 'convert a merchant into a directory' do
        convert
      end

      test 'should copy the attributes of the merchant into the directory' do
        sign_in_with_role(:admin)

        convert

        directory = Directory.last

        assert_equal 'John Doe', directory.name
        assert_equal 'Lorem Ipsum', directory.description
        assert_nil directory.category
        assert_not directory.enabled
        assert_equal 'Paris', directory.address.label
      end

      test 'should geocode the address of the directory in the background' do
        sign_in_with_role(:admin)

        perform_enqueued_jobs(only: GeocodeJob) { convert }

        assert_equal 'Paris', Directory.last.address.city
      end

      test 'should copy the contacts and the coins of the merchant into the directory' do
        sign_in_with_role(:admin)

        convert

        directory = Directory.last

        assert_equal ['https://x.com/johnDoe'], directory.contact_ways.map(&:value)
        assert_equal([['bitcoin', nil]], directory.coin_wallets.map { [it.coin, it.public_address] })
        assert_empty directory.delivery_zones
      end

      private

      def convert
        post "/admin/merchants/#{@merchant.to_param}/directory_converters"
      end
    end
  end
end
