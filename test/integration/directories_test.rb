require 'test_helper'

class DirectoriesTest < ActionDispatch::IntegrationTest
  # More contact ways than the grid and the table show.
  SOCIAL_ROLES = %i[twitter facebook instagram tiktok youtube odysee].freeze

  setup do
    @directory = FactoryBot.create(:directory)
    FactoryBot.create(:coin_wallet, :bitcoin, walletable: @directory)
    FactoryBot.create(:contact_way, :twitter, contactable: @directory)
    FactoryBot.create(:delivery_zone, :department_75, deliverable: @directory)
  end

  ['/directory', '/directory/new'].each do |path|
    test "should redirect #{path} to its English version" do
      get path

      assert_redirected_to "/en#{path}"
    end
  end

  test 'should redirect a directory without locale to its English page' do
    get "/directory/#{@directory.id}"

    assert_redirected_to "/en/directory/#{@directory.id}"
  end

  test 'should describe the filters button by its tooltip' do
    get '/en/directory'

    button = css_select('.tooltip button[aria-describedby]').first

    assert_equal 'tooltip', css_select("##{button['aria-describedby']}").sole['role']
    assert_equal 'Details', button['aria-label']
  end

  test 'should link the contact ways with a safe scheme only' do
    FactoryBot.create(:contact_way, :nostr, contactable: @directory, value: 'https://njump.to/osm')
    # Saved before the scheme validation existed.
    FactoryBot.build(:contact_way, :substack, contactable: @directory,
                                              value: 'javascript:alert(1)').save!(validate: false)

    get "/en/directory/#{@directory.id}"

    assert_select 'a[href="https://njump.to/osm"]'
    assert_select 'a[href^="javascript"]', count: 0
    assert_includes response.parsed_body.text, 'javascript:alert(1)'
  end

  test 'should list the delivery zones of a directory by mode' do
    FactoryBot.create(:delivery_zone, :department_77, deliverable: @directory)
    FactoryBot.create(:delivery_zone, :country_japan, deliverable: @directory)
    FactoryBot.create(:delivery_zone, mode: :continent, value: 'AS', deliverable: @directory)
    FactoryBot.create(:delivery_zone, :world, deliverable: @directory)

    get "/en/directory/#{@directory.id}"

    text = response.parsed_body.text.squish

    [*I18n.t(%w[FR-75 FR-77], scope: 'departments'), 'Japan', I18n.t('AS', scope: 'continents'),
     DeliveryZone.human_enum_name(:modes, :world)].each do |zone|
      assert_includes text, zone
    end
  end

  test 'should name the delivery zones which are not geocoded yet' do
    @directory.delivery_zones.create!(mode: :city, value: 'Foobar, Cahors, Lot, France')
    @directory.delivery_zones.create!(mode: :department, value: 'FR-77 France')

    get "/fr/directory/#{@directory.id}"

    names = css_select('main li.badge').map { it.text.squish }

    assert_includes names, 'Foobar'
    assert_includes names, I18n.t('FR-77', scope: 'departments', locale: :fr)
  end

  test 'should show the delivery zones of a directory on a map' do
    get "/en/directory/#{@directory.id}"

    assert_select '[data-controller="map--delivery-zones"]', count: 1
  end

  test 'should not show the map of a directory delivering worldwide' do
    FactoryBot.create(:delivery_zone, :world, deliverable: @directory)

    get "/en/directory/#{@directory.id}"

    assert_select '[data-controller="map--delivery-zones"]', count: 0
  end

  test 'should display the address, the contact ways and the links of a directory' do
    FactoryBot.create(:address, addressable: @directory, label: 'Madrid')
    FactoryBot.create(:contact_way, :email, contactable: @directory, value: 'shop@example.com')
    FactoryBot.create(:contact_way, :phone, contactable: @directory, value: '+33100000000')
    FactoryBot.create(:contact_way, :session, contactable: @directory, value: '05abcdef')
    FactoryBot.create(:weblink, weblinkable: @directory, url: 'https://example.com/a', title: 'Our shop')
    FactoryBot.create(:weblink, weblinkable: @directory, url: 'https://example.com/b')

    get "/en/directory/#{@directory.id}"

    assert_includes response.parsed_body.text, 'Madrid'
    assert_select 'a[href="mailto:shop@example.com"]'
    assert_select 'a[href^="tel:"]', text: '+33100000000'
    assert_includes response.parsed_body.text, '05abcdef'
    assert_select 'li a[href="https://example.com/a"]', text: 'Our shop'
  end

  test 'should share the link of a directory, or by email without share sheet' do
    url = "http://www.example.com/en/directory/#{@directory.to_param}"

    get "/en/directory/#{@directory.id}"

    link = css_select('a[data-controller~="share"]').sole

    assert_equal @directory.name, link['data-share-title-value']
    assert_includes link['data-share-text-value'], @directory.name
    assert_equal url, link['data-share-url-value']
    assert_includes CGI.unescape(link['href']), url
  end

  test 'should display when a directory was updated' do
    @directory.update!(created_at: 1.year.ago, updated_at: 1.day.ago)

    get "/en/directory/#{@directory.id}"

    assert_includes response.parsed_body.text.squish, I18n.t('updated_on', date: '1 day')
  end

  {
    publisher: %w[edit destroy],
    nil => []
  }.each do |role, actions|
    test "should offer the actions allowed #{role ? "to a #{role}" : 'without login'} on a directory" do
      sign_in_with_role(role) if role

      get "/en/directory/#{@directory.id}"

      {
        'edit' => "/en/admin/directory/#{@directory.to_param}/edit",
        'destroy' => "/en/admin/directory/#{@directory.to_param}"
      }.each do |action, href|
        assert_select %(a[href="#{href}"]), count: action.in?(actions) ? 1 : 0, message: action
      end
    end
  end

  %w[grid table].each do |display|
    test "should display the directories as a #{display} and remember it" do
      get '/en/directory', params: { display: display }

      assert_response :ok
      assert_equal display, session[:directories_display]
    end
  end

  test 'should update the filtered directories and their count as a Turbo Stream' do
    get '/en/directory', params: { query: @directory.name }, as: :turbo_stream

    assert_select 'turbo-stream[action="update"][target="directories"]'
    assert_select 'turbo-stream[action="update"][target="directories"] #directories_count'
    assert_select 'turbo-stream[target="geocoder_details"]', count: 0
  end

  test 'should filter the directories by the country given in the URL' do
    japan = FactoryBot.create(:directory, name_en: 'Japan directory')
    FactoryBot.create(:delivery_zone, :country_japan, deliverable: japan)

    get '/en/directory', params: { country: 'JP' }

    assert_select '#directories a.card', count: 1
    assert_select '#directories a.card h2', text: 'Japan directory'
  end

  {
    '48.857,2.352' => ['.alert-success', 'Paris, Île-de-France, 🇫🇷 France, Europe'],
    '0.0,-30.0' => ['.alert-error', 'No place found for your position.']
  }.each do |position, (selector, location)|
    test "should display the location of #{position} around which the directories are filtered" do
      get '/en/directory', params: { around_me: '1' }, headers: { 'X-My-Position' => position }, as: :turbo_stream

      assert_select %(turbo-stream[action="update"][target="geocoder_details"] #{selector}) do |alerts|
        assert_includes alerts.text, location
      end
    end
  end

  # The test cache store is a null store, so the count is stubbed.
  { 30 => :ok, 31 => :too_many_requests }.each do |count, status|
    test "should answer #{status} to the request #{count} around a position within a minute" do
      stub_method(Rails.cache, :increment, ->(*) { count }) do
        get '/en/directory', params: { around_me: '1' }, headers: { 'X-My-Position' => '48.857,2.352' },
                             as: :turbo_stream
      end

      assert_response status
    end
  end

  test 'should not rate limit the directories without position' do
    stub_method(Rails.cache, :increment, ->(*) { 31 }) { get '/en/directory' }

    assert_response :ok
  end

  test 'should not display the location around me without position' do
    get '/en/directory', params: { around_me: '1' }, as: :turbo_stream

    assert_select 'turbo-stream[target="geocoder_details"]', count: 0
  end

  test 'should not read the position from the URL' do
    get '/en/directory', params: { around_me: '1', latitude: '48.857', longitude: '2.352' }, as: :turbo_stream

    assert_select 'turbo-stream[target="geocoder_details"]', count: 0
  end

  test 'should filter the position out of the logs' do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)
    position = { 'latitude' => '48.857', 'longitude' => '2.352' }

    assert_equal({ 'latitude' => '[FILTERED]', 'longitude' => '[FILTERED]' }, filter.filter(position))
  end

  test 'should not let Turbo cache the directories changed by the filters and the pagination' do
    FactoryBot.create_list(:directory, Pagy::OPTIONS[:limit])

    get '/en/directory'

    assert_select 'nav.pagy'
    assert_select 'meta[name="turbo-cache-control"]', count: 1
    assert_select 'meta[name="turbo-cache-control"][content="no-cache"]'
  end

  test 'should put the spotlight directories forward with their logo' do
    spotlight = FactoryBot.create(:directory, :with_logo, spotlight: true, name_en: 'Bright shop')

    get '/en/directory'

    assert_select %(header a[href="/en/directory/#{spotlight.to_param}"] img[alt="Logo for Bright shop"])
  end

  test 'should link to the back-office directories when allowed' do
    sign_in_with_role(:publisher)

    get '/en/directory'

    assert_select 'a[href="/en/admin/directory"]'
  end

  {
    # Contact ways shown before the others are grouped in a tooltip.
    'grid' => 5,
    'table' => 3
  }.each do |display, shown_contact_ways|
    test "should group the contact ways beyond #{shown_contact_ways} in a tooltip in the #{display}" do
      directory = FactoryBot.create(:directory, :with_banner, name_en: 'Reachable shop')
      SOCIAL_ROLES.each do |role|
        FactoryBot.create(:contact_way, role, contactable: directory)
      end

      get '/en/directory', params: { display: display, query: 'Reachable shop' }

      # Odysee, the last contact way, is always beyond the shown ones.
      assert_select '.tooltip-content svg title', text: I18n.t('activerecord.attributes.contact_way.roles.odysee')
    end
  end

  test 'should show the grid card banner and the table row without delivery zone' do
    FactoryBot.create(:directory, :with_banner, name_en: 'Remote shop')

    get '/en/directory', params: { display: 'grid', query: 'Remote shop' }

    assert_select %(img[alt="Directory's banner"])

    get '/en/directory', params: { display: 'table', query: 'Remote shop' }

    assert_select %([role="img"][aria-label="#{I18n.t('disabled')}"])
  end

  test 'should not show the disabled contact ways in the table' do
    directory = FactoryBot.create(:directory, name_en: 'Reachable shop')
    FactoryBot.create(:contact_way, :facebook, contactable: directory)
    FactoryBot.create(:contact_way, :odysee, contactable: directory, value: 'hidden-channel', enabled: false)

    get '/en/directory', params: { display: 'table', query: 'Reachable shop' }

    assert_select 'td svg title', text: I18n.t('activerecord.attributes.contact_way.roles.facebook')
    assert_select 'td svg title', text: I18n.t('activerecord.attributes.contact_way.roles.odysee'), count: 0
    assert_not_includes response.body, 'hidden-channel'
  end

  test 'should show every delivery zone of the same mode in the table' do
    directory = FactoryBot.create(:directory, name_en: 'Traveling shop')
    %w[FR DE AT].each do |country_code|
      FactoryBot.create(:delivery_zone, mode: :country, value: country_code, country_code: country_code,
                                        deliverable: directory)
    end

    get '/en/directory', params: { display: 'table', query: 'Traveling shop' }

    assert_select 'tbody tr td:nth-of-type(2)' do |cells|
      assert_includes cells.text, 'France'
    end
    assert_select 'tbody [role="tooltip"]' do |tooltips|
      assert_includes tooltips.text, 'Germany'
      assert_includes tooltips.text, 'Austria'
    end
  end

  test 'should display the directories as a grid by default' do
    get '/en/directory', params: { display: 'unknown' }

    assert_response :ok
    assert_equal 'grid', session[:directories_display]
  end

  test 'should guide the first payment of a directory' do
    get "/en/directory/#{@directory.id}"

    assert_select '#first_payment a[href="/en/journey#pay"]'
  end

  test 'should not guide the first payment of a directory without coin' do
    directory = FactoryBot.create(:directory)

    get "/en/directory/#{directory.id}"

    assert_select '#first_payment', count: 0
  end

  test 'should keep the remembered display mode when the given one is unknown' do
    get '/en/directory', params: { display: 'table' }
    get '/en/directory', params: { display: 'unknown' }

    assert_equal 'table', session[:directories_display]
  end

  test 'should propose a disabled directory and send it by email' do
    assert_enqueued_mail(DirectoryMailer, :send_new_directory) do
      assert_difference -> { Directory.count }, 1 do
        post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                       address_attributes: { label: 'Paris' })
      end
    end

    assert_not Directory.last.enabled
    assert_redirected_to directories_path
    assert_equal I18n.t('directories.create.notice'), flash[:notice]
  end

  test 'should still show the directories page when Nominatim fails' do
    stub_method(Geocoder, :search, ->(*) { raise Geocoder::LookupTimeout }) do
      get '/en/directory', params: { city: 'Paris' }
    end

    assert_response :ok
  end

  test 'should not make the visitor wait for the geocoding of a proposal' do
    stub_method(Geocoder, :search, ->(*) { flunk 'The proposal must be geocoded in the background' }) do
      assert_difference(-> { Directory.count }, 1) { post_located_directory }
    end
  end

  test 'should geocode the address and the delivery zones of a proposal in the background' do
    perform_enqueued_jobs(only: GeocodeJob) { post_located_directory }

    directory = Directory.last

    assert_equal 'Paris', directory.address.city
    assert_equal 'FR-77', directory.delivery_zones.sole.department_code
  end

  {
    'invalid' => { category: :food },
    'with an invalid email' => FactoryBot.attributes_for(:directory).merge(proposition_from: 'fake')
  }.each do |description, directory|
    test "should not propose a directory #{description}" do
      assert_no_enqueued_mail(DirectoryMailer, :send_new_directory) do
        assert_no_difference(-> { Directory.count }) { post_directory(directory) }
      end

      assert_response :unprocessable_content
      assert_nil flash[:notice]
    end
  end

  test 'should keep the nested details of a rejected directory proposal' do
    post_directory(FactoryBot.attributes_for(:directory, name_en: '').merge(
                     coin_wallets_attributes: { '0' => { coin: 'monero', public_address: 'kept-address' } },
                     delivery_zones_attributes: { '0' => { mode: 'country', value: 'JP' } },
                     contact_ways_attributes: { '0' => { role: 'email', value: 'kept@example.com' } },
                     weblinks_attributes: { '0' => { url: 'https://example.com/kept' } }
                   ))

    assert_response :unprocessable_content
    %w[kept-address kept@example.com https://example.com/kept].each do |value|
      assert_select %(input[value="#{value}"])
    end
  end

  {
    delivery_zones: { mode: 'city', value: 'Paris' },
    weblinks: { url: 'https://example.com' }
  }.each do |association, attributes|
    test "should not geocode nor save a directory with too many #{association}" do
      maximum = Directory::MAX_NESTED_RECORDS.fetch(association)
      records = (0..maximum).to_h { [it.to_s, attributes] }

      assert_no_difference(-> { Directory.count }) do
        stub_method(Geocoder, :search, ->(*) { flunk 'The zones must not be geocoded' }) do
          post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                         "#{association}_attributes": records)
        end
      end

      message = too_many_message(association)

      assert_response :unprocessable_content
      assert_select 'main [role="alert"]', text: /#{Regexp.escape(message)}/
    end
  end

  test 'should show the errors of the fields along with the exceeded limits' do
    zones = (0..Directory::MAX_NESTED_RECORDS[:delivery_zones]).to_h { [it.to_s, { mode: 'city', value: 'Paris' }] }
    links = (0..Directory::MAX_NESTED_RECORDS[:weblinks]).to_h { [it.to_s, { url: 'https://example.com' }] }

    stub_method(Geocoder, :search, ->(*) { flunk 'The zones must not be geocoded' }) do
      post_directory(name_en: '', description_en: 'Foobar', category: :food, proposition_from: 'fake',
                     delivery_zones_attributes: zones, weblinks_attributes: links)
    end

    errors = css_select('main [role="alert"] li').map { it.text.squish }

    assert_response :unprocessable_content
    assert_equal 4, errors.size, errors.inspect
    %i[delivery_zones weblinks].each { assert_includes errors, too_many_message(it) }
  end

  {
    delivery_zones: { mode: 'country', value: 'FR' },
    weblinks: { url: 'https://example.com' }
  }.each do |association, attributes|
    test "should only outline the section of the #{association} beyond their limit" do
      maximum = Directory::MAX_NESTED_RECORDS.fetch(association)

      post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                     "#{association}_attributes": (0..maximum).to_h { [it.to_s, attributes] })

      hint = I18n.t(association, scope: 'proposals.limits', count: maximum, locale: :en)

      assert_select 'main form .border-error', count: 1
      assert_select 'main form details.border-error .text-error-strong', text: /#{Regexp.escape(hint)}/
    end
  end

  test 'should outline the section of a contact way left blank' do
    post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                   contact_ways_attributes: { '0' => { role: 'telegram', value: '' } })

    assert_select 'main [role="alert"] li', text: /Contact method can't be blank/
    assert_select 'main form details.border-error [data-role="telegram"] input.input-error', count: 1
  end

  test 'should name the delivery zone left blank' do
    post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                   delivery_zones_attributes: { '0' => { mode: 'city', value: '' } })

    assert_response :unprocessable_content
    assert_select 'main [role="alert"] li', text: /Delivery zone can't be blank/
  end

  test 'should show the limits of a directory proposal' do
    get '/fr/directory/new'

    paragraphs = css_select('main form p').map { it.text.squish }

    Directory::MAX_NESTED_RECORDS.each do |association, maximum|
      assert_includes paragraphs, I18n.t(association, scope: 'proposals.limits', count: maximum, locale: :fr)
    end
  end

  test 'should describe the expected address of each coin of a directory proposal' do
    get '/fr/directory/new'

    CoinWallet.coins.each_key do |coin|
      hint = I18n.t("proposals.address_format.#{coin}", locale: :fr)

      assert_select %(input[name$="[public_address]"][aria-describedby="#{coin}-address-format"])
      assert_select "##{coin}-address-format", text: /#{Regexp.escape(hint)}/
    end
  end

  test 'should only save the wallets of the checked coins of a directory proposal' do
    post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                   coin_wallets_attributes: {
                     '0' => { public_address: '' },
                     '1' => { coin: 'monero', public_address: '' }
                   })

    assert_redirected_to directories_path
    assert_equal ['monero'], Directory.last.coin_wallets.map(&:coin)
  end

  test 'should pretend to propose the directory when the captcha is filled' do
    assert_no_enqueued_mail(DirectoryMailer, :send_new_directory) do
      assert_no_difference -> { Directory.count } do
        post_directory(FactoryBot.attributes_for(:directory).merge(nickname: 'bot'))
      end
    end

    assert_redirected_to directories_path
    assert_equal I18n.t('directories.create.notice'), flash[:notice]
  end

  private

  # @return [String] the full error of an association with too many records
  def too_many_message(association)
    I18n.with_locale(:en) do
      message = I18n.t('errors.messages.too_many', count: Directory::MAX_NESTED_RECORDS.fetch(association))

      "#{Directory.human_attribute_name(association)} #{message}"
    end
  end

  def post_located_directory
    post_directory(name_en: 'Foobar', description_en: 'Foobar', category: :food,
                   address_attributes: { label: 'Paris' },
                   delivery_zones_attributes: { '0' => { mode: 'city', value: 'Jossigny' } })
  end

  def post_directory(directory)
    post '/en/directory', params: { directory: directory }
  end
end
