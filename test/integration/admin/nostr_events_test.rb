require 'test_helper'

module Admin
  class NostrEventsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    test 'should list the publications, the most recent first' do
      Setting.current.update!(nostr_base_url: 'https://nostr.example.org/')
      FactoryBot.create(:nostr_event, :success, published_on: '2026-12-24', event_identifier: 'note1abc')
      FactoryBot.create(:nostr_event, :error, published_on: '2026-12-25', payload_error: { message: 'Relay timeout' })
      sign_in_with_role(:super_admin)

      get '/en/admin/nostr_events'

      failed, published = css_select('.admin-table tbody tr').to_a

      assert_includes failed.text, 'Relay timeout'
      assert_equal 'https://nostr.example.org/note1abc', published.at_css('a[target=_blank]')['href']
    end

    test 'should display the content sent to Nostr' do
      nostr_event = FactoryBot.create(:nostr_event, :success, payload_event: { content: 'Foo merchant' })
      sign_in_with_role(:super_admin)

      get "/admin/nostr_events/#{nostr_event.id}", as: :turbo_stream

      assert_includes response.body, 'Foo merchant'
    end

    test 'should hide the publications when Nostr is disabled' do
      sign_in_with_role(:super_admin)

      with_feature(:nostr, true) { get '/en/admin/dashboard' }

      assert_select '.admin-sidebar a[href="/en/admin/nostr_events"]'

      with_feature(:nostr, false) { get '/en/admin/dashboard' }

      assert_select '.admin-sidebar a[href="/en/admin/nostr_events"]', count: 0
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the Nostr publications' do
      get '/admin/nostr_events'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display a Nostr publication' do
      get "/admin/nostr_events/#{FactoryBot.create(:nostr_event).id}", as: :turbo_stream
    end
  end
end
