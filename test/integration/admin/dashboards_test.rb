require 'test_helper'

module Admin
  class DashboardsTest < ActionDispatch::IntegrationTest
    setup do
      FactoryBot.create_list(:merchant, 2, bitcoin: true, monero: true)
      FactoryBot.create(:merchant, country: 'FR', category: 'restaurant')
      FactoryBot.create(:merchant, country: 'FR', june: true)
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should display the dashboard to a #{role}" do
        sign_in_with_role(role)

        get '/admin/dashboard'

        assert_response :ok
      end
    end

    test 'should highlight what is waiting for a decision' do
      FactoryBot.create_list(:directory, 2, enabled: false)
      sign_in_with_role(:super_admin)

      get '/en/admin/dashboard'

      assert_select '#to_do a', count: 1
      assert_equal '2 disabled directory entries, to publish or delete', css_select('#to_do a').text.squish
    end

    test 'should not mention the disabled merchants when none accepts Monero' do
      FactoryBot.create(:merchant, :deleted, bitcoin: true)
      sign_in_with_role(:super_admin)

      get '/en/admin/dashboard'

      assert_select '#to_do a', count: 0
      assert_select '#popover-bell a', count: 0
    end

    test 'should only highlight the disabled merchants accepting Monero' do
      FactoryBot.create(:merchant, :deleted, monero: true)
      FactoryBot.create(:merchant, :deleted, monero: false, bitcoin: true)
      sign_in_with_role(:super_admin)

      get '/en/admin/dashboard'

      assert_select '#to_do a', count: 1
      assert_equal '1 disabled Monero merchant, to check manually', css_select('#to_do a').text.squish
      assert_select '#popover-bell a', count: 1, text: 'Disabled Monero merchants'
    end

    test 'should show the merchants added by day and country over a year' do
      FactoryBot.create_list(:merchant, 2, country: 'CH', created_at: 2.months.ago)
      FactoryBot.create(:merchant, country: 'IT', created_at: 2.months.ago)
      FactoryBot.create(:merchant, created_at: 2.years.ago)
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      assert_select '#calendar h2', text: /7 merchants added in a year/

      tooltip = css_select('#calendar .chart-calendar-tooltip').find { it.text.include?('3 additions') }

      assert_match(/Switzerland 2 .*Italy 1\z/, tooltip.text.squish)
    end

    test 'should ignore the merchants added just before the first day in UTC' do
      travel_to Time.zone.local(2026, 12, 24, 12)
      # Midnight in Paris is still the previous day in UTC.
      FactoryBot.create(:merchant, created_at: Time.zone.local(2025, 12, 24, 0, 30))
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      assert_response :ok
      assert_select '#calendar .chart-calendar-tooltip', count: 366
    end

    test 'should show the merchants added over the selected year' do
      travel_to Time.zone.local(2026, 12, 24, 12)
      FactoryBot.create(:merchant, created_at: Time.utc(2023, 12, 31, 23, 59))
      FactoryBot.create(:merchant, created_at: Time.utc(2024, 1, 1))
      FactoryBot.create(:merchant, created_at: Time.utc(2024, 12, 31, 23, 59))
      FactoryBot.create(:merchant, created_at: Time.utc(2025, 1, 1))
      sign_in_with_role(:admin)

      get '/en/admin/dashboard', params: { year: 2024 }

      assert_equal ['', '2026', '2025', '2024', '2023'], css_select('#calendar option').pluck('value')
      assert_select '#calendar option[selected]', count: 1, text: '2024'
      assert_select '#calendar h2', text: /2 merchants added in 2024/
      assert_select '#calendar .chart-calendar-tooltip', count: 366
    end

    test 'should show the last twelve months when the year is unknown' do
      sign_in_with_role(:admin)

      get '/en/admin/dashboard', params: { year: '1900' }

      assert_response :ok
      assert_select '#calendar option[selected]', count: 0
      assert_select '#calendar h2', text: /4 merchants added in a year/
    end

    test 'should show the additions of the last 30 days below the key figures' do
      FactoryBot.create(:merchant, monero: true, created_at: 10.days.ago)
      FactoryBot.create(:merchant, monero: true, created_at: 40.days.ago)
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      trends = css_select('.admin-stats .stat').map { it.text.squish }

      # Added today, Monero in France, Monero worldwide, June and directory.
      assert_equal([5, 3, 3, 1, 0], trends.map { it[/\+(\d+) in 30 days/, 1].to_i })
    end

    test 'should show the last activities, the most recent first' do
      sync = FactoryBot.create(:merchant_sync, :success, added_merchants_count: 3, created_at: 1.hour.ago)
      comment = FactoryBot.create(:comment, created_at: 2.hours.ago)
      FactoryBot.create(:comment, :flagged)
      FactoryBot.create(:directory, created_at: 3.hours.ago)
      sign_in_with_role(:super_admin)

      get '/en/admin/dashboard'

      activities = css_select('#activities li').map { it.text.squish }

      assert_equal 3, activities.size
      assert_match(/##{sync.id} .*3 added/, activities.first)
      assert_match(%r{#{comment.commentable.name}, rated 4/5}, activities.second)
      assert_match(/Title en .*Added to the directory/, activities.third)
    end

    test 'should show the relative time of an activity with the absolute date on hover' do
      travel_to Time.zone.local(2026, 12, 24, 12)
      directory = FactoryBot.create(:directory, created_at: 5.minutes.ago)
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      time = css_select('#activities time').first

      assert_equal '5 minutes ago', time.text.squish
      assert_equal I18n.l(directory.created_at, locale: :en), time['title']

      get '/fr/admin/dashboard'

      assert_equal 'il y a 5 minutes', css_select('#activities time').first.text.squish

      get '/it/admin/dashboard'

      assert_equal '5 minuti fa', css_select('#activities time').first.text.squish
    end

    { super_admin: '/en/admin/directory/%s/edit', moderator: '/en/directory/%s' }.each do |role, path|
      test "should link the comment of a directory to a page opened to a #{role}" do
        directory = FactoryBot.create(:directory)
        FactoryBot.create(:comment, commentable: directory)
        sign_in_with_role(role)

        get '/en/admin/dashboard'

        link = css_select('#activities a').find { it.text.include?('rated') }

        assert_equal format(path, directory.to_param), link['href']

        get link['href']

        assert_response :ok
      end
    end

    test 'should not show to a publisher the activities they can not manage' do
      FactoryBot.create(:merchant_sync, :success)
      FactoryBot.create(:comment)
      FactoryBot.create(:directory)
      sign_in_with_role(:publisher)

      get '/en/admin/dashboard'

      assert_select '#activities li', count: 1, text: /Added to the directory/
    end

    test 'should show the merchants added and disabled by the synchronizations of each month' do
      FactoryBot.create(:merchant_sync, :success, added_merchants_count: 3, soft_deleted_merchants_count: 1)
      FactoryBot.create(:merchant_sync, :success, added_merchants_count: 2)
      # Deletes for good merchants which are already disabled.
      FactoryBot.create(:merchant_sync, :success, mode: :clear, soft_deleted_merchants_count: 9)
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      assert_select '#balance li .tooltip-content[tabindex="0"]', count: 12
      assert_match(/Added 5 Disabled 1\z/, css_select('#balance .tooltip-content').last.text.squish)
    end

    test 'should show the 20 most represented categories' do
      categories = I18n.t('categories', locale: :en).keys.map(&:to_s).without('yes').first(21)
      categories.each { FactoryBot.create_list(:merchant, 2, category: it) }
      FactoryBot.create_list(:merchant, 3, category: 'yes')
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      chart = css_select('figure').find { it.text.include?('Top 20 merchant categories') }

      assert_equal 20, chart.css('.chart-bars li').size
      assert_not_includes chart.text, I18n.t('categories.yes', locale: :en)
    end

    test 'should show the completeness of the OpenStreetMap data' do
      FactoryBot.create(:merchant, :with_opening_hours)
      sign_in_with_role(:admin)

      get '/en/admin/dashboard'

      assert_select '#quality li', count: 4
      # One of the five merchants has opening hours.
      assert_select '#quality progress[value="20"]', count: 1
      assert_match(/4 merchants without this information/, css_select('#quality li').first.text.squish)
    end

    test 'should only show the icons of the sidebar until it is expanded' do
      sign_in_with_role(:admin)

      get '/admin/dashboard'

      assert_select '#admin_sidebar_expanded:not([checked])'

      cookies['admin_sidebar_expanded'] = 'true'
      get '/admin/dashboard'

      assert_select '#admin_sidebar_expanded[checked]'
    end

    test 'should only link to the comments in the sidebar when they are enabled' do
      sign_in_with_role(:super_admin)

      with_feature(:comments, true) { get '/en/admin/dashboard' }

      assert_select '.admin-sidebar a[href="/en/admin/comments"]'

      with_feature(:comments, false) { get '/en/admin/dashboard' }

      assert_select '.admin-sidebar a[href="/en/admin/comments"]', count: 0
    end

    test 'should show the environment ribbon in the back-office when the feature is enabled' do
      sign_in_with_role(:admin)

      with_feature(:ribbon, true) { get '/admin/dashboard' }

      assert_select '#ribbon .env', text: 'Test'
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display the dashboard' do
      get '/admin/dashboard'
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should display the dashboard at the root of the admin to a #{role}" do
        sign_in_with_role(role)

        get '/admin'

        assert_response :ok
      end
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display the root of the admin' do
      get '/admin'
    end

    test 'should log out a user disabled since the login' do
      user = sign_in_with_role(:admin)
      # Skips the callbacks, as for an account disabled before they existed.
      user.update_column(:enabled, false)

      get '/admin/dashboard'

      assert_access_unauthenticated
    end

    test 'should log out an expired session' do
      user = sign_in_with_role(:admin)
      user.sessions.update_all(created_at: (Session::DURATION + 1.minute).ago)

      get '/admin/dashboard'

      assert_access_unauthenticated
    end

    test 'should open the language dropdown upwards from the footer' do
      sign_in_with_role(:admin)

      get '/admin/dashboard'

      assert_includes response.parsed_body.at_css('footer #popover-language')['class'], 'dropdown-top'
    end
  end
end
