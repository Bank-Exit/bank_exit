require 'test_helper'

module Admin
  class NostrEventsTest < ActionDispatch::IntegrationTest
    setup do
      @merchant_sync = FactoryBot.create(:merchant_sync, mode: :sync, added_merchants_count: 3)
    end

    test 'should let a super_admin publish a sync on Nostr once' do
      sign_in_with_role(:super_admin)

      assert_equal 1, publish
      assert_redirected_to admin_merchant_syncs_path
      assert_equal I18n.t('admin.nostr_events.create.notice'), flash[:notice]
    end

    test 'should add the Nostr step to the sync' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { @merchant_sync.merchant_sync_steps.count }, 1) { publish }
    end

    { 'with' => true, 'without' => false }.each do |description, with_nostr_event|
      test "should succeed the failed Nostr step of a sync #{description} Nostr event" do
        nostr_step = FactoryBot.create(:merchant_sync_step, merchant_sync: @merchant_sync, step: :publish_to_nostr,
                                                            status: :error)
        FactoryBot.create(:nostr_event, nostr_eventable: @merchant_sync) if with_nostr_event
        sign_in_with_role(:super_admin)

        publish

        assert_equal 'success', nostr_step.reload.status
      end
    end

    test 'should fail the Nostr step when the publication fails' do
      sign_in_with_role(:super_admin)

      fail_publication

      assert_equal 'error', @merchant_sync.merchant_sync_steps.publish_to_nostr.first.status
      assert_redirected_to admin_merchant_syncs_path
      assert_equal I18n.t('admin.nostr_events.create.alert'), flash[:alert]
    end

    test 'should show the publication error until it is closed, with the focus' do
      sign_in_with_role(:super_admin)

      fail_publication(format: :turbo_stream)

      assert_response :unprocessable_content
      assert_includes response.body, I18n.t('admin.nostr_events.create.alert')
      assert_includes response.body, 'removals#forceRemove'
      assert_includes response.body, 'data-removals-focus-value="true"'
    end

    test 'should show the escaped publication error with its backtrace' do
      sign_in_with_role(:super_admin)

      fail_publication(format: :turbo_stream)

      assert_includes response.body, 'StandardError: Crash &lt;b&gt;Test&lt;/b&gt;'
      assert_includes response.body, 'nostr_events_test.rb'
      assert_includes response.body, '<details'
    end

    {
      'a clear sync' => { mode: :clear },
      'a sync without added merchant' => { added_merchants_count: 0 }
    }.each do |description, attributes|
      test "should not let a super_admin publish #{description} on Nostr" do
        @merchant_sync.update!(attributes)
        sign_in_with_role(:super_admin)

        publish

        assert_access_denied
      end
    end

    test 'should not let a super_admin publish on Nostr when it is disabled' do
      sign_in_with_role(:super_admin)

      with_feature(:nostr, false) do
        post "/admin/merchant_syncs/#{@merchant_sync.id}/nostr_events"
      end

      assert_access_denied
    end

    { true => 1, false => 0 }.each do |enabled, count|
      test "should offer to publish on Nostr #{count} time when it is #{enabled ? 'enabled' : 'disabled'}" do
        # The actions of a running sync are not displayed.
        @merchant_sync.success!
        sign_in_with_role(:super_admin)

        with_feature(:nostr, enabled) { get '/en/admin/merchant_syncs' }

        assert_select %(a[href="/en/admin/merchant_syncs/#{@merchant_sync.id}/nostr_events"]), count: count
      end
    end

    test_access_restricted_to %i[super_admin], 'publish a sync on Nostr' do
      publish
    end

    private

    # @return [Integer] the number of publications
    def publish
      publications = 0

      with_feature(:nostr, true) do
        stub_method(NostrPublisher, :call, ->(*) { publications += 1 }) do
          post "/admin/merchant_syncs/#{@merchant_sync.id}/nostr_events"
        end
      end

      publications
    end

    # @param format [Symbol] :html, or :turbo_stream as Turbo submits the link
    def fail_publication(format: :html)
      headers = format == :turbo_stream ? { 'Accept' => "#{Mime[:turbo_stream]}, text/html" } : {}

      with_feature(:nostr, true) do
        stub_method(NostrPublisher, :call, ->(*) { raise StandardError, 'Crash <b>Test</b>' }) do
          post "/admin/merchant_syncs/#{@merchant_sync.id}/nostr_events", headers: headers
        end
      end
    end
  end
end
