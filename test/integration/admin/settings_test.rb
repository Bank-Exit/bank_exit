require 'test_helper'

module Admin
  class SettingsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    test 'should display the settings to a super_admin' do
      sign_in_with_role(:super_admin)

      get '/en/admin/setting/edit'

      assert_response :ok
    end

    test 'should let a super_admin update the settings' do
      sign_in_with_role(:super_admin)

      update_settings

      assert_redirected_to edit_admin_setting_path
      assert_equal I18n.t('admin.settings.update.notice'), flash[:notice]
      assert_not_predicate Setting.current, :merchants_sync_enabled?
      assert_equal [7, ['monero']], [Setting.current.map_zoom, Setting.current.embed_coins]
      assert FeatureFlag.enabled?(:ribbon)
    end

    test 'should not update the settings with an invalid value' do
      sign_in_with_role(:super_admin)

      patch '/admin/setting', params: { setting: { map_zoom: '30' } }

      assert_response :unprocessable_content
      assert_select '[role="alert"] li', count: 1
      assert_equal 5, Setting.current.map_zoom
    end

    test 'should save the Nostr relays, one per line' do
      sign_in_with_role(:super_admin)

      patch '/admin/setting', params: { setting: { nostr_relays: "wss://example.org\r\nwss://example.net\r\n" } }

      assert_equal ['wss://example.org', 'wss://example.net'], Setting.current.nostr_relays

      patch '/admin/setting', params: { setting: { nostr_relays: 'https://example.org' } }

      assert_response :unprocessable_content
    end

    test 'should only require the Nostr options when Nostr is enabled' do
      sign_in_with_role(:super_admin)
      options = { nostr_relays: '', nostr_base_url: '' }

      patch '/admin/setting', params: { setting: { nostr_enabled: '1', **options } }

      assert_response :unprocessable_content

      patch '/admin/setting', params: { setting: { nostr_enabled: '0', **options } }

      assert_not_predicate Setting.current, :nostr_enabled?
      assert_empty Setting.current.nostr_relays
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the settings' do
      get '/admin/setting/edit'
    end

    test_access_restricted_to ALLOWED_ROLES, 'update the settings' do
      update_settings
    end

    private

    def update_settings
      patch '/admin/setting', params: {
        setting: { merchants_sync_enabled: '0', map_zoom: '7', ribbon_enabled: '1', embed_coins: ['', 'monero'] }
      }
    end
  end
end
