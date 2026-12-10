require 'test_helper'

module Admin
  class MerchantSyncsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    setup do
      @merchant_sync = FactoryBot.create(:merchant_sync, :success, :with_payloads)
    end

    test 'should not update a sync with an invalid JSON payload' do
      sign_in_with_role(:super_admin)

      patch "/admin/merchant_syncs/#{@merchant_sync.id}", params: { merchant_sync: { payload_added_merchants: '{' } }

      assert_response :unprocessable_content
      assert_equal({ 'foo' => 'bar' }, @merchant_sync.reload.payload_added_merchants)
    end

    test 'should not update a sync with an invalid JSON Nostr payload' do
      nostr_event = FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync)
      sign_in_with_role(:super_admin)

      patch "/admin/merchant_syncs/#{@merchant_sync.id}",
            params: { merchant_sync: { nostr_event_attributes: { id: nostr_event.id, payload_event: '{' } } }

      assert_response :unprocessable_content
    end

    test 'should list the syncs to a super_admin' do
      FactoryBot.create(:merchant_sync, :pending)
      FactoryBot.create(:merchant_sync, :error)
      sign_in_with_role(:super_admin)

      get '/admin/merchant_syncs'

      assert_response :ok
    end

    { 'with' => 'foo', 'without' => nil }.each do |description, query|
      test "should search the syncs #{description} query" do
        FactoryBot.create(:merchant_sync, :success, payload_added_merchants: { foo: 'bar' })
        sign_in_with_role(:super_admin)

        get '/admin/merchant_syncs', params: { query: query }, as: :turbo_stream

        assert_response :ok
      end
    end

    test 'should display a sync to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

      assert_response :ok
    end

    test 'should require a filter to download the payload of a sync' do
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}.json"

      assert_response :bad_request
    end

    {
      { new: true } => { 'payload_added_merchants' => { 'foo' => 'bar' } },
      { updated: true } => { 'payload_updated_merchants' => { 'foo' => 'bar2' } },
      { deleted: true } => { 'payload_soft_deleted_merchants' => { 'foo2' => 'bar' } }
    }.each do |filter, payload|
      test "should download the payload of a sync filtered by #{filter.keys.sole}" do
        sign_in_with_role(:super_admin)

        get "/admin/merchant_syncs/#{@merchant_sync.id}.json", params: filter

        assert_equal payload, response.parsed_body
      end
    end

    test 'should display the form of a sync to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}/edit"

      assert_response :ok
    end

    test 'should let a super_admin update a sync and its Nostr event' do
      nostr_event = FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync, payload_event: { foo: 'bar' },
                                                    payload_response: { foo: 'baz' })
      sign_in_with_role(:super_admin)

      update_sync(nostr_event)

      assert_equal({ 'foo' => 'bar edit' }, nostr_event.reload.payload_response)
      assert_redirected_to admin_merchant_syncs_path
      assert_equal I18n.t('admin.merchant_syncs.update.notice'), flash[:notice]
    end

    test 'should let a super_admin delete a sync' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { MerchantSync.count }, -1) { delete "/admin/merchant_syncs/#{@merchant_sync.id}" }

      assert_redirected_to admin_merchant_syncs_path
      assert_equal I18n.t('admin.merchant_syncs.destroy.notice'), flash[:notice]
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the syncs' do
      get '/admin/merchant_syncs'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display a sync' do
      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of a sync' do
      get "/admin/merchant_syncs/#{@merchant_sync.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update a sync' do
      update_sync(FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync))
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete a sync' do
      delete "/admin/merchant_syncs/#{@merchant_sync.id}"
    end

    private

    def update_sync(nostr_event)
      patch "/admin/merchant_syncs/#{@merchant_sync.id}", params: {
        merchant_sync: {
          added_merchants_count: 9999,
          payload_countries: { foo: 'bar edit' }.to_json,
          nostr_event_attributes: { id: nostr_event.id, payload_response: { foo: 'bar edit' }.to_json }
        }
      }
    end
  end
end
