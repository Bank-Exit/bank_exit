require 'csv'
require 'test_helper'

module Admin
  class DirectoriesTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin admin publisher].freeze

    setup do
      @directory = FactoryBot.create(:directory)
    end

    test 'should not create an invalid directory' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { Directory.count }) do
        post '/admin/directory', params: { directory: FactoryBot.attributes_for(:directory, name_en: '') }
      end

      assert_response :unprocessable_content
    end

    test 'should not update a directory with invalid attributes' do
      sign_in_with_role(:super_admin)

      patch "/admin/directory/#{@directory.id}", params: { directory: { name_en: '' } }

      assert_response :unprocessable_content
      assert_predicate @directory.reload.name_en, :present?
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should list the directories to a #{role}" do
        sign_in_with_role(role)

        get '/admin/directory'

        assert_response :ok
      end
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'list the directories' do
      get '/admin/directory'
    end

    {
      'grocery' => ['Local grocery'],
      '' => ['Local grocery', 'Italian restaurant']
    }.each do |query, names|
      test "should search the directories with the query #{query.inspect}" do
        FactoryBot.create(:directory, name_en: 'Local grocery')
        FactoryBot.create(:directory, name_en: 'Italian restaurant')
        sign_in_with_role(:super_admin)

        get '/en/admin/directory', params: { query: query }

        text = response.parsed_body.text.squish

        names.each { assert_includes text, it }
        (['Local grocery', 'Italian restaurant'] - names).each { assert_not_includes text, it }
      end
    end

    {
      'the category' => { category: 'food' },
      'the disabled ones' => { show_disabled: '1' },
      'the spotlight' => { spotlight: '1' },
      'the coins' => { coins: ['june'] }
    }.each do |description, filter|
      test "should filter the directories by #{description}" do
        directory = FactoryBot.create(:directory, name_en: 'Filtered shop', spotlight: true,
                                                  enabled: filter.exclude?(:show_disabled))
        directory.update_columns(category: 'food')
        FactoryBot.create(:coin_wallet, :june, walletable: directory)
        @directory.update_columns(category: 'health')
        sign_in_with_role(:super_admin)

        get '/en/admin/directory', params: filter

        assert_select 'tbody tr', count: 1
        assert_select 'tbody a', text: 'Filtered shop'
      end
    end

    test 'should go back to the filtered directories after an update' do
      sign_in_with_role(:super_admin)
      get '/en/admin/directory', params: { category: 'food' }

      patch "/en/admin/directory/#{@directory.id}", params: { directory: { name_en: 'Name updated' } }

      assert_redirected_to '/en/admin/directory?category=food'
    end

    { true => 'Disable', false => 'Publish' }.each do |enabled, label|
      test "should #{label.downcase} a directory from the list" do
        @directory.update!(enabled: enabled)
        sign_in_with_role(:super_admin)
        get '/en/admin/directory', params: { show_disabled: enabled ? nil : '1' }.compact
        link = css_select('a[data-turbo-method="patch"]').find { it.text.squish == label }

        patch link['href']

        assert_equal !enabled, @directory.reload.enabled?
      end
    end

    test 'should ask for a confirmation before publishing a directory' do
      @directory.update!(enabled: false)
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { show_disabled: '1' }

      assert_select 'a[data-turbo-method="patch"][data-turbo-confirm^="Do you want to publish"]', count: 1
    end

    test 'should list only the enabled directories by default' do
      FactoryBot.create(:directory, name_en: 'Pending shop', enabled: false)
      sign_in_with_role(:super_admin)

      get '/en/admin/directory'

      assert_select 'tbody tr', count: 1
      assert_select 'tbody a', text: 'Pending shop', count: 0
      assert_select '.tab[aria-current="page"]', text: /Enabled\s+1/
      assert_select '.tab', text: /Pending review\s+1/
    end

    test 'should search the directories in both tabs' do
      FactoryBot.create(:directory, name_en: 'Searched shop')
      FactoryBot.create_list(:directory, 2, name_en: 'Searched shop', enabled: false)
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { query: 'Searched' }

      assert_select 'tbody tr', count: 1
      assert_select '.tab', text: /Enabled\s+1/
      assert_select '.tab[href="/en/admin/directory?query=Searched&show_disabled=1"]', text: /Pending review\s+2/
    end

    test 'should filter the directories within the current tab' do
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { show_disabled: '1' }

      assert_select 'form[role="search"] input[type="hidden"][name="show_disabled"][value="1"]'
      assert_select '.admin-filters-reset[href="/en/admin/directory?show_disabled=1"]'
    end

    test 'should update the filtered directories and their count as a Turbo Stream' do
      sign_in_with_role(:super_admin)

      get '/admin/directory', params: { spotlight: '1' }, as: :turbo_stream

      assert_select 'turbo-stream[action="update"][target="directories"]'
      assert_select 'turbo-stream[action="update"][target="directories_count"]'
      assert_select 'turbo-stream[action="replace"][target="directories_tabs"]'
    end

    test 'should list the most represented categories' do
      @directory.update!(category: 'food')
      sign_in_with_role(:super_admin)

      get '/en/admin/directory'

      assert_select '.admin-stats a[href$="category=food"]', count: 1
    end

    test 'should notify of the disabled directories' do
      sign_in_with_role(:super_admin)

      get '/en/admin/directory'

      assert_select '#popover-bell a[href$="show_disabled=1"]', count: 0

      @directory.update!(enabled: false)
      get '/en/admin/directory'

      assert_select '#popover-bell a[href$="show_disabled=1"]', count: 1
    end

    test 'should warn on the form of a disabled directory linked to a merchant' do
      merchant = FactoryBot.create(:merchant, name: 'Linked shop')
      @directory.update!(enabled: false, merchant: merchant)
      sign_in_with_role(:super_admin)

      get "/en/admin/directory/#{@directory.id}/edit", params: { debug: 'true' }

      assert_select '.admonition-error', count: 1
      assert_select '.admonition-warning a', text: 'Linked shop'
      assert_select 'input[name="directory[position]"]'
    end

    test 'should fill the form with the details of a directory' do
      directory = FactoryBot.create(:directory, :with_logo, :with_banner)
      FactoryBot.create(:address, addressable: directory)
      FactoryBot.create(:coin_wallet, :bitcoin, walletable: directory)
      FactoryBot.create(:delivery_zone, :department_75, deliverable: directory)
      FactoryBot.create(:contact_way, :twitter, contactable: directory)
      FactoryBot.create(:weblink, weblinkable: directory)
      sign_in_with_role(:super_admin)

      get "/en/admin/directory/#{directory.id}/edit"

      assert_select 'img[alt="Logo"]'
      assert_select 'img[alt="Banner"]'
      assert_select 'li', text: 'City: Paris'
      %w[coin_wallets delivery_zones contact_ways weblinks].each do |association|
        assert_select %([name^="directory[#{association}_attributes][0]"]), minimum: 1, message: association
      end
    end

    test 'should geocode the updated address of a directory in the background' do
      sign_in_with_role(:super_admin)

      stub_method(Geocoder, :search, ->(*) { flunk 'The address must be geocoded in the background' }) do
        patch "/en/admin/directory/#{@directory.id}", params: {
          directory: { address_attributes: { label: 'Madrid' } }
        }
      end
      perform_enqueued_jobs(only: GeocodeJob)

      assert_equal 'Madrid', @directory.reload.address.city
    end

    test 'should list the spotlight, the coins and the update of a directory' do
      @directory.update!(spotlight: true)
      FactoryBot.create(:coin_wallet, :bitcoin, walletable: @directory)
      @directory.update_columns(updated_at: 1.day.from_now)
      sign_in_with_role(:super_admin)

      get '/en/admin/directory'

      assert_select %([title="#{I18n.t('spotlight')}"])
      assert_select 'img[alt="bitcoin"]'
      assert_select %(p[title="#{Merchant.human_attribute_name(:updated_at)}"])
    end

    {
      # Geocoded with its country.
      'Paris' => ['span[title="Paris"]', /France/],
      # Not found by the geocoder: only its label is known.
      'Atlantis' => ['span:not([title])', 'Atlantis']
    }.each do |label, (selector, text)|
      test "should list the address of a directory located at #{label}" do
        FactoryBot.create(:address, addressable: @directory, label: label)
        sign_in_with_role(:super_admin)

        get '/en/admin/directory'

        assert_select "tbody td #{selector}", text: text
      end
    end

    ALLOWED_ROLES.each do |role|
      test "should display the new directory form to a #{role}" do
        sign_in_with_role(role)

        get '/admin/directory/new'

        assert_response :ok
      end

      test "should let a #{role} create a directory" do
        sign_in_with_role(role)

        assert_difference(-> { Directory.count }, 1) do
          post '/admin/directory', params: { directory: FactoryBot.attributes_for(:directory) }
        end

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.create.notice'), flash[:notice]
      end

      test "should display the form of a directory to a #{role}" do
        sign_in_with_role(role)

        get "/admin/directory/#{@directory.id}/edit"

        assert_response :ok
      end

      test "should let a #{role} update a directory" do
        sign_in_with_role(role)

        patch "/admin/directory/#{@directory.id}", params: { directory: { name_en: 'Name updated' } }

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.update.notice'), flash[:notice]
      end

      test "should let a #{role} delete a directory" do
        sign_in_with_role(role)

        assert_difference(-> { Directory.count }, -1) { delete "/admin/directory/#{@directory.id}" }

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.destroy.notice'), flash[:notice]
      end

      test "should let a #{role} move a directory" do
        FactoryBot.create_list(:directory, 5)
        sign_in_with_role(role)

        update_position

        assert_response :ok
        assert_equal 5, @directory.reload.position
      end
    end

    test 'should ignore a blank coin' do
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { coins: [''] }

      assert_select 'tbody tr[data-position]', count: 1
      assert_select 'td.handle', count: 1
      assert_select '.tab[href="/en/admin/directory"]', count: 1
    end

    test 'should be able to move the directories of a filtered tab' do
      pending = FactoryBot.create_list(:directory, 2, name_en: 'Pending shop', enabled: false)
      sign_in_with_role(:super_admin)
      get '/en/admin/directory', params: { show_disabled: '1', query: 'Pending' }

      assert_select 'td.handle', count: 2

      patch css_select('tbody tr').last['data-update-url'],
            params: { directory: { position: pending.first.position } },
            as: :turbo_stream

      assert_operator pending.last.reload.position, :<, pending.first.reload.position
      assert_select 'tbody tr', count: 2
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new directory form' do
      get '/admin/directory/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create a directory' do
      post '/admin/directory', params: { directory: FactoryBot.attributes_for(:directory) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of a directory' do
      get "/admin/directory/#{@directory.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update a directory' do
      patch "/admin/directory/#{@directory.id}", params: { directory: { name_en: 'Name updated' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete a directory' do
      delete "/admin/directory/#{@directory.id}"
    end

    test_access_restricted_to ALLOWED_ROLES, 'move a directory' do
      update_position
    end

    test 'should export the directories as CSV' do
      FactoryBot.create(:coin_wallet, :june, walletable: @directory)
      sign_in_with_role(:super_admin)

      get '/admin/directory/export.csv'

      assert_response :ok
      assert_equal 'text/csv', response.media_type

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_equal @directory.category, csv['category'].first
      assert_equal 'june', csv['coins'].first
    end

    test 'should export the directories as JSON' do
      sign_in_with_role(:super_admin)

      get '/admin/directory/export.json'

      assert_response :ok
      assert_equal 'application/json', response.media_type

      exported = response.parsed_body

      assert_equal 1, exported.size
      assert_equal @directory.category, exported.first['category']
      assert_equal @directory.name, exported.first['name']
    end

    test 'should export only the directories matching the search and the filters' do
      FactoryBot.create(:directory, name_en: 'Searched shop')
      sign_in_with_role(:super_admin)

      get '/en/admin/directory/export.csv', params: { query: 'Searched' }

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_equal 'Searched shop', csv['name'].first
    end

    test 'should export the directories of the current tab' do
      FactoryBot.create(:directory, name_en: 'Pending shop', enabled: false)
      sign_in_with_role(:super_admin)

      get '/en/admin/directory/export.csv'

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_not_includes csv['name'], 'Pending shop'

      get '/en/admin/directory/export.csv', params: { show_disabled: '1' }

      csv = CSV.parse(response.body, headers: true)

      assert_equal 1, csv.size
      assert_includes csv['name'], 'Pending shop'
    end

    test 'should display the export links with the current filters' do
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { query: 'Searched' }

      assert_select '#directories_export a', count: 2
      assert_select '#directories_export a[href*="query=Searched"]', count: 2
    end

    test 'should remove the blank params from the export links' do
      sign_in_with_role(:super_admin)

      get '/en/admin/directory', params: { query: '', spotlight: '', coins: ['june', ''] }

      hrefs = css_select('#directories_export a').pluck('href')

      assert_equal 2, hrefs.size
      assert(hrefs.all? { |href| href.include?('coins%5B%5D=june') })
      assert(hrefs.none? { |href| href.match?(/query=|spotlight=/) })
    end

    test 'should refresh the export links as a Turbo Stream' do
      sign_in_with_role(:super_admin)

      get '/admin/directory', params: { query: 'Searched' }, as: :turbo_stream

      assert_select 'turbo-stream[action="replace"][target="directories_export"]', count: 1
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'export the directories' do
      get '/admin/directory/export.csv'
    end

    private

    def update_position
      patch "/admin/directory/#{@directory.id}/update_position", params: { directory: { position: 5 } },
                                                                 as: :turbo_stream
    end
  end
end
