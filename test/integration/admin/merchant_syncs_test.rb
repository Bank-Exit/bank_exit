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

    test 'should show the notes of a sync in the list' do
      @merchant_sync.update!(notes: 'Synced by hand')
      sign_in_with_role(:super_admin)

      get '/admin/merchant_syncs'

      assert_includes response.parsed_body.text, 'Synced by hand'
    end

    test 'should link to the Nostr event of a published sync' do
      FactoryBot.create(:merchant_sync_step, :publish_to_nostr, :success, merchant_sync: @merchant_sync)
      FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync, event_identifier: 'note1abc',
                                      payload_event: { kind: 1 })
      sign_in_with_role(:super_admin)

      get '/admin/merchant_syncs'

      assert_select 'a[href$="/note1abc"]'
    end

    test 'should list only the syncs matching the query' do
      other_sync = FactoryBot.create(:merchant_sync, :success, payload_added_merchants: { baz: 'bar' })
      sign_in_with_role(:super_admin)

      get '/admin/merchant_syncs', params: { query: 'foo' }, as: :turbo_stream

      assert_select "#merchant_sync_#{@merchant_sync.id}", count: 1
      assert_select "#merchant_sync_#{other_sync.id}", count: 0
    end

    test 'should list every sync without query' do
      other_sync = FactoryBot.create(:merchant_sync, :success, payload_added_merchants: { baz: 'bar' })
      sign_in_with_role(:super_admin)

      get '/admin/merchant_syncs', params: { query: '' }, as: :turbo_stream

      assert_select "#merchant_sync_#{@merchant_sync.id}", count: 1
      assert_select "#merchant_sync_#{other_sync.id}", count: 1
    end

    test 'should display a sync to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

      assert_response :ok
    end

    test 'should offer to download the raw JSON of a sync' do
      @merchant_sync.raw_json.attach(io: StringIO.new('{}'), filename: 'sync.json', content_type: 'application/json')
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

      assert_select 'a[href$="/sync.json?disposition=attachment"]'
    end

    test 'should link to the JSON of the payloads too large to display' do
      @merchant_sync.update!(added_merchants_count: 101, updated_merchants_count: 101,
                             soft_deleted_merchants_count: 101)
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

      %w[new updated deleted].each do |filter|
        assert_select %(a[href$="/merchant_syncs/#{@merchant_sync.id}.json?#{filter}=true"])
      end
    end

    test 'should display the payloads too large in debug mode' do
      @merchant_sync.update!(added_merchants_count: 101, updated_merchants_count: 101,
                             soft_deleted_merchants_count: 101)
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", params: { debug: true }, as: :turbo_stream

      assert_select 'a[href*=".json?"]', count: 0
      assert_select '.json-colorized', count: 3
    end

    {
      'the diff of the updated merchants' => [{ foo: 'bar2' }, '.json-diff'],
      'the updated merchants without diff' => [{ foo: 'bar' }, '.json-colorized']
    }.each do |description, (updated_payload, selector)|
      test "should display #{description}" do
        @merchant_sync.update!(added_merchants_count: 0, soft_deleted_merchants_count: 0,
                               payload_updated_merchants: updated_payload, payload_countries: {})
        sign_in_with_role(:super_admin)

        get "/admin/merchant_syncs/#{@merchant_sync.id}", params: { query: 'bar' }, as: :turbo_stream

        assert_select selector, count: 1
      end
    end

    test 'should display the Nostr payloads of a published sync' do
      FactoryBot.create(:merchant_sync_step, :publish_to_nostr, :success, merchant_sync: @merchant_sync)
      FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync, payload_event: { kind: 1 },
                                      payload_response: { ok: true })
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{@merchant_sync.id}", as: :turbo_stream

      assert_includes response.body, 'Nostr payload'
    end

    test 'should display the steps of a failed sync and their errors' do
      merchant_sync = FactoryBot.create(:merchant_sync, :error)
      FactoryBot.create(:merchant_sync_step, :init, :success, merchant_sync: merchant_sync)
      FactoryBot.create(:merchant_sync_step, :overpass_api, :error, merchant_sync: merchant_sync,
                                                                    payload_error: { message: 'Overpass is down' })
      sign_in_with_role(:super_admin)

      get "/admin/merchant_syncs/#{merchant_sync.id}", as: :turbo_stream

      assert_select '.mockup-code pre', count: 2
      assert_select 'details[class~="bg-error/10"]', count: 1
      assert_includes response.body, 'Overpass is down'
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
