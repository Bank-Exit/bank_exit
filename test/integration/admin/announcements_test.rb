require 'test_helper'

module Admin
  class AnnouncementsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin].freeze

    setup do
      @announcement = FactoryBot.create(:announcement)
    end

    test 'should not create an invalid announcement' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { Announcement.count }) do
        post '/admin/announcements', params: { announcement: FactoryBot.attributes_for(:announcement, title_en: '') }
      end

      assert_response :unprocessable_content
    end

    test 'should not update an announcement with invalid attributes' do
      sign_in_with_role(:super_admin)

      patch "/admin/announcements/#{@announcement.id}", params: { announcement: { title_en: '' } }

      assert_response :unprocessable_content
      assert_predicate @announcement.reload.title_en, :present?
    end

    test 'should not update an announcement with an unsafe link in any locale' do
      sign_in_with_role(:super_admin)

      patch "/admin/announcements/#{@announcement.id}",
            params: { announcement: { link_to_visit_fr: 'javascript:alert(1)' } }

      assert_response :unprocessable_content
      assert_nil @announcement.reload.link_to_visit_fr
    end

    test 'should list the announcements of every mode to a super_admin' do
      %i[default success info warning error].each { FactoryBot.create(:announcement, it) }
      sign_in_with_role(:super_admin)

      get '/admin/announcements'

      assert_response :ok
    end

    test 'should list and edit the details of a disabled announcement' do
      announcement = FactoryBot.create(
        :announcement,
        enabled: false, link_to_visit: 'https://example.com', published_at: 1.day.ago, unpublished_at: 1.day.from_now,
        picture: Rack::Test::UploadedFile.new(file_fixture('1x1.png'), 'image/png')
      )
      sign_in_with_role(:super_admin)

      get '/en/admin/announcements', params: { status: 'disabled' }

      assert_select 'a[href="https://example.com"]'
      assert_select '.status-error'
      assert_select %(img[alt="#{announcement.title}"])

      get "/en/admin/announcements/#{announcement.id}/edit"

      assert_select 'img[alt="Picture"]'
    end

    test 'should not list an expired announcement as online' do
      @announcement.update!(unpublished_at: 1.day.ago)
      sign_in_with_role(:super_admin)

      get '/en/admin/announcements', params: { status: 'expired' }

      assert_select 'tbody td', text: 'Expired'
      assert_select 'tbody td', text: 'Online', count: 0
    end

    { nil => 'Enabled 1', 'expired' => 'Expired 2', 'disabled' => 'Disabled 3' }.each do |status, tab|
      test "should list only the announcements of the tab #{tab}" do
        FactoryBot.create_list(:announcement, 2, unpublished_at: 1.day.ago)
        FactoryBot.create_list(:announcement, 3, enabled: false)
        sign_in_with_role(:super_admin)

        get '/en/admin/announcements', params: { status: status }.compact

        assert_equal tab, css_select('.tab[aria-current="page"]').text.squish
        assert_select 'tbody tr', count: tab[/\d+/].to_i
      end
    end

    test 'should go to the tab of a disabled announcement' do
      sign_in_with_role(:super_admin)

      patch "/en/admin/announcements/#{@announcement.id}", params: { announcement: { enabled: '0' } }

      assert_redirected_to '/en/admin/announcements?status=disabled'
    end

    test 'should display the new announcement form to a super_admin' do
      sign_in_with_role(:super_admin)

      get '/admin/announcements/new'

      assert_response :ok
    end

    test 'should let a super_admin create an announcement' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { Announcement.count }, 1) do
        post '/admin/announcements', params: { announcement: FactoryBot.attributes_for(:announcement) }
      end

      assert_redirected_to admin_announcements_path
      assert_equal I18n.t('admin.announcements.create.notice'), flash[:notice]
    end

    test 'should display an announcement to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/announcements/#{@announcement.id}", as: :turbo_stream

      assert_response :ok
    end

    test 'should display the form of an announcement to a super_admin' do
      sign_in_with_role(:super_admin)

      get "/admin/announcements/#{@announcement.id}/edit"

      assert_response :ok
    end

    test 'should let a super_admin update an announcement' do
      sign_in_with_role(:super_admin)

      patch "/admin/announcements/#{@announcement.id}", params: { announcement: { title_en: 'Name updated' } }

      assert_redirected_to admin_announcements_path
      assert_equal I18n.t('admin.announcements.update.notice'), flash[:notice]
    end

    test 'should let a super_admin delete an announcement' do
      sign_in_with_role(:super_admin)

      assert_difference(-> { Announcement.count }, -1) { delete "/admin/announcements/#{@announcement.id}" }

      assert_redirected_to admin_announcements_path
      assert_equal I18n.t('admin.announcements.destroy.notice'), flash[:notice]
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the announcements' do
      get '/admin/announcements'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new announcement form' do
      get '/admin/announcements/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create an announcement' do
      post '/admin/announcements', params: { announcement: FactoryBot.attributes_for(:announcement) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display an announcement' do
      get "/admin/announcements/#{@announcement.id}", as: :turbo_stream
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of an announcement' do
      get "/admin/announcements/#{@announcement.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update an announcement' do
      patch "/admin/announcements/#{@announcement.id}", params: { announcement: { title_en: 'Name updated' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete an announcement' do
      delete "/admin/announcements/#{@announcement.id}"
    end
  end
end
