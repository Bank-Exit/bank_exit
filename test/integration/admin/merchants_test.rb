require 'csv'
require 'test_helper'

module Admin
  class MerchantsTest < ActionDispatch::IntegrationTest
    setup do
      @merchant = FactoryBot.create(:merchant)
    end

    test 'should not attach a logo which is not an image' do
      sign_in_with_role(:super_admin)
      text_file = Rack::Test::UploadedFile.new(file_fixture('geocoder_stubs.yaml'), 'image/png')

      patch "/admin/merchants/#{@merchant.to_param}", params: { merchant: { logo: text_file } }

      assert_response :unprocessable_content
      assert_not_predicate @merchant.reload.logo, :attached?
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should list the merchants to a #{role}" do
        merchants = FactoryBot.create_list(:merchant, 3)
        FactoryBot.create_list(:comment, 2, commentable: merchants.first)
        FactoryBot.create(:merchant, :deleted)
        sign_in_with_role(role)

        get '/admin/merchants'

        assert_response :ok
      end

      test "should display a merchant to a #{role}" do
        sign_in_with_role(role)

        get "/admin/merchants/#{@merchant.to_param}"

        assert_response :ok
      end
    end

    test 'should update the searched merchants and their count as a Turbo Stream' do
      FactoryBot.create_list(:merchant, 2, name: 'Searched shop')
      sign_in_with_role(:admin)

      get '/admin/merchants', params: { query: 'Searched shop' }, as: :turbo_stream

      assert_select 'turbo-stream[action="update"][target="merchants"]'
      assert_select 'turbo-stream[action="update"][target="merchants_count"]' do |counts|
        assert_equal I18n.t('x_results', count: 2, formatted_count: '2'), counts.text.squish
      end
    end

    test 'should search the merchants in both tabs' do
      FactoryBot.create(:merchant, name: 'Searched shop')
      FactoryBot.create_list(:merchant, 2, :deleted, name: 'Searched shop')
      sign_in_with_role(:admin)

      get '/en/admin/merchants', params: { query: 'Searched' }

      assert_select 'tbody tr', count: 1
      assert_select '.tab', text: /Enabled\s+1/
      assert_select '.tab[href="/en/admin/merchants?query=Searched&show_deleted=true"]', text: /Disabled\s+2/
    end

    test 'should display and search a non-node merchant by its identifier' do
      FactoryBot.create(:merchant, identifier: '123', original_identifier: 'way/123')
      sign_in_with_role(:admin)

      get '/en/admin/merchants', params: { query: '123' }

      assert_response :ok
      assert_select 'tbody tr', count: 1
      assert_select 'tbody tr', text: /#123~/
    end

    test 'should display the banner and the comments of a merchant' do
      merchant = FactoryBot.create(:merchant, :with_banner)
      FactoryBot.create_list(:comment, 2, commentable: merchant)
      sign_in_with_role(:admin)

      get "/en/admin/merchants/#{merchant.to_param}"

      assert_select 'img[alt="Banner"]'
      assert_select 'h2', text: Comment.model_name.human(count: 2)
    end

    test 'should show the next runs of the recurring tasks run by Solid Queue' do
      next_runs = { 'periodic_fetch_merchants' => 1.hour.from_now, 'periodic_clear_merchants' => 2.days.from_now }
      find_task = ->(_original, key:) { Struct.new(:next_time).new(next_runs[key]) }
      sign_in_with_role(:admin)

      stub_method(ActiveJob::Base, :queue_adapter_name, ->(*) { 'solid_queue' }) do
        stub_method(SolidQueue::RecurringTask, :find_by, find_task) { get '/en/admin/merchants' }
      end

      next_runs.each_value { assert_select '.stat-value', text: I18n.l(it) }
    end

    test 'should not show the next runs of the recurring tasks without Solid Queue' do
      sign_in_with_role(:admin)

      get '/en/admin/merchants'

      %w[next_recurring_sync_at next_recurring_clean_at].each do |key|
        assert_select '.stat-title', text: I18n.t(key, scope: 'admin.merchants.stats'), count: 0
      end
    end

    test 'should check the coins the merchants are filtered by' do
      sign_in_with_role(:admin)

      get '/en/admin/merchants', params: { coins: ['monero'] }

      assert_select 'input[name="coins[]"][checked]', count: 1
      assert_select 'input[name="coins[]"][value="monero"][checked]'
    end

    test 'should offer the time zones of the country of the merchant first' do
      merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43)
      sign_in_with_role(:admin)

      get "/en/admin/merchants/#{merchant.to_param}/edit"

      assert_select 'select[name="merchant[time_zone]"]' do
        assert_select 'option[value=""]', text: 'Automatic detection'
        assert_select 'optgroup:first-of-type option', count: 3
        assert_select 'optgroup:first-of-type option[value="Atlantic/Canary"][selected]'
      end
    end

    test 'should fix the time zone of a merchant' do
      merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43)
      sign_in_with_role(:admin)

      patch "/admin/merchants/#{merchant.to_param}", params: { merchant: { time_zone: 'Europe/Madrid' } }

      assert_redirected_to admin_merchants_path
      assert_equal 'Europe/Madrid', merchant.reload.time_zone
    end

    test 'should go back to the filtered merchants after an update' do
      sign_in_with_role(:admin)
      get '/en/admin/merchants', params: { country: 'FR' }

      patch "/en/admin/merchants/#{@merchant.to_param}", params: { merchant: { remove_logo: '1' } }

      assert_redirected_to '/en/admin/merchants?country=FR'
    end

    test 'should detect again the time zone of a merchant left blank' do
      merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43,
                                              time_zone: 'Europe/Madrid')
      sign_in_with_role(:admin)

      patch "/admin/merchants/#{merchant.to_param}", params: { merchant: { time_zone: '' } }

      assert_equal 'Atlantic/Canary', merchant.reload.time_zone
    end

    test 'should not save an unknown time zone' do
      sign_in_with_role(:admin)

      cache_expiration_count = count_calls(Merchant, :expire_cache!) do
        patch "/admin/merchants/#{@merchant.to_param}", params: { merchant: { time_zone: 'Europe/Atlantis' } }
      end

      assert_equal 0, cache_expiration_count
      assert_response :unprocessable_content
    end

    test 'should preview the logo and the banner on the form of a merchant' do
      merchant = FactoryBot.create(:merchant, :with_logo, :with_banner)
      sign_in_with_role(:admin)

      get "/en/admin/merchants/#{merchant.to_param}/edit"

      assert_select 'img[alt="Logo"]'
      assert_select 'img[alt="Banner"]'
    end

    test 'should list the update date of an updated merchant' do
      @merchant.update_columns(updated_at: 1.day.from_now)
      sign_in_with_role(:admin)

      get '/en/admin/merchants'

      assert_select %(p.tooltip[data-tip="#{Merchant.human_attribute_name(:updated_at)}"])
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'list the merchants' do
      get '/admin/merchants'
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'display a merchant' do
      get "/admin/merchants/#{@merchant.to_param}"
    end

    {
      'the available merchants by default' => [{}, 'Available shop', 'Deleted shop'],
      'the deleted merchants on demand' => [{ show_deleted: true }, 'Deleted shop', 'Available shop']
    }.each do |description, (params, listed_name, hidden_name)|
      test "should list #{description}" do
        FactoryBot.create(:merchant, name: 'Available shop')
        FactoryBot.create(:merchant, :deleted, name: 'Deleted shop')
        sign_in_with_role(:admin)

        get '/admin/merchants', params: params

        assert_includes response.body, listed_name
        assert_not_includes response.body, hidden_name
        assert_select '.tab[aria-current="page"]', count: 1
      end
    end

    %i[super_admin admin publisher].each do |role|
      test "should display the form of a merchant to a #{role}" do
        sign_in_with_role(role)

        get "/admin/merchants/#{@merchant.to_param}/edit"

        assert_response :ok
      end

      test "should let a #{role} update a merchant" do
        sign_in_with_role(role)

        cache_expiration_count = count_calls(Merchant, :expire_cache!) do
          patch "/admin/merchants/#{@merchant.to_param}", params: { merchant: { remove_logo: '1' } }
        end

        assert_equal 1, cache_expiration_count
        assert_redirected_to admin_merchants_path
        assert_equal I18n.t('admin.merchants.update.notice'), flash[:notice]
      end
    end

    test_access_restricted_to %i[super_admin admin publisher], 'display the form of a merchant' do
      get "/admin/merchants/#{@merchant.to_param}/edit"
    end

    test_access_restricted_to %i[super_admin admin publisher], 'update a merchant' do
      patch "/admin/merchants/#{@merchant.to_param}", params: { merchant: { remove_logo: '1' } }
    end

    %i[super_admin admin moderator].each do |role|
      test "should let a #{role} delete a merchant" do
        merchant = FactoryBot.create(:merchant, :deleted)
        sign_in_with_role(role)

        cache_expiration_count = count_calls(Merchant, :expire_cache!) do
          assert_difference(-> { Merchant.count }, -1) { delete "/admin/merchants/#{merchant.to_param}" }
        end

        assert_equal 1, cache_expiration_count
        assert_redirected_to admin_merchants_path(show_deleted: true)
        assert_equal I18n.t('admin.merchants.destroy.notice'), flash[:notice]
      end
    end

    test_access_restricted_to %i[super_admin admin moderator], 'delete a merchant' do
      delete "/admin/merchants/#{FactoryBot.create(:merchant, :deleted).to_param}"
    end

    test 'should export the merchants as CSV' do
      sign_in_with_role(:admin)

      get '/admin/merchants/export.csv'

      assert_response :ok
      assert_equal 'text/csv', response.media_type

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_includes csv['identifier'], @merchant.identifier
    end

    test 'should export the merchants as JSON' do
      sign_in_with_role(:admin)

      get '/admin/merchants/export.json'

      assert_response :ok
      assert_equal 'application/json', response.media_type

      exported = response.parsed_body

      assert_equal 1, exported.size
      assert_equal @merchant.identifier, exported.first['identifier']
      assert_equal @merchant.name, exported.first['name']
    end

    test 'should export the merchants even with a flash in session' do
      sign_in_with_role(:admin)

      patch "/admin/merchants/#{@merchant.to_param}", params: { merchant: { remove_logo: '1' } }

      assert_equal I18n.t('admin.merchants.update.notice'), flash[:notice]

      get '/admin/merchants/export.csv'

      assert_response :ok
      assert_equal 'text/csv', response.media_type
    end

    test 'should export only the merchants matching the search and the filters' do
      FactoryBot.create(:merchant, name: 'Searched shop')
      FactoryBot.create(:merchant, :monero, name: 'Monero shop')
      sign_in_with_role(:admin)

      get '/admin/merchants/export.csv', params: { query: 'Searched', coins: ['monero'] }

      csv = CSV.parse(response.body, headers: true)

      assert_equal 0, csv.size

      get '/admin/merchants/export.csv', params: { query: 'Searched' }

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_equal 'Searched shop', csv['name'].first
    end

    {
      'the available merchants by default' => [{}, 'Available shop', 'Deleted shop'],
      'the deleted merchants on demand' => [{ show_deleted: true }, 'Deleted shop', 'Available shop']
    }.each do |description, (params, exported_name, hidden_name)|
      test "should export #{description}" do
        FactoryBot.create(:merchant, name: 'Available shop')
        FactoryBot.create(:merchant, :deleted, name: 'Deleted shop')
        sign_in_with_role(:admin)

        get '/admin/merchants/export.csv', params: params

        csv = CSV.parse(response.body, headers: true)

        assert_includes csv['name'], exported_name
        assert_not_includes csv['name'], hidden_name
      end
    end

    test 'should display the export links with the current filters' do
      sign_in_with_role(:admin)

      get '/en/admin/merchants', params: { query: 'Searched' }

      assert_select '#merchants_export a', count: 2
      assert_select '#merchants_export a[href*="query=Searched"]', count: 2
    end

    test 'should remove the blank params from the export links' do
      sign_in_with_role(:admin)

      get '/en/admin/merchants', params: { query: '', category: '', coins: ['monero', ''] }

      hrefs = css_select('#merchants_export a').pluck('href')

      assert_equal 2, hrefs.size
      assert(hrefs.all? { |href| href.include?('coins%5B%5D=monero') })
      assert(hrefs.none? { |href| href.match?(/query=|category=/) })
    end

    test 'should refresh the export links as a Turbo Stream' do
      sign_in_with_role(:admin)

      get '/admin/merchants', params: { query: 'Searched' }, as: :turbo_stream

      assert_select 'turbo-stream[action="replace"][target="merchants_export"]', count: 1
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'export the merchants' do
      get '/admin/merchants/export.csv'
    end
  end
end
