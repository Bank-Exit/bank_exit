require 'test_helper'

class DirectoriesTest < ActionDispatch::IntegrationTest
  setup do
    @directory = FactoryBot.create(:directory)
    FactoryBot.create(:coin_wallet, :bitcoin, walletable: @directory)
    FactoryBot.create(:contact_way, :twitter, contactable: @directory)
    FactoryBot.create(:delivery_zone, :department_75, deliverable: @directory)
  end

  ['/directories', '/directories/new'].each do |path|
    test "should redirect #{path} to its English version" do
      get path

      assert_redirected_to "/en#{path}"
    end
  end

  test 'should redirect a directory without locale to its English page' do
    get "/directories/#{@directory.id}"

    assert_redirected_to "/en/directories/#{@directory.id}"
  end

  test 'should describe the filters button by its tooltip' do
    get '/en/directories'

    button = css_select('.tooltip button[aria-describedby]').first

    assert_equal 'tooltip', css_select("##{button['aria-describedby']}").sole['role']
    assert_equal 'Details', button['aria-label']
  end

  test 'should link the contact ways with a safe scheme only' do
    FactoryBot.create(:contact_way, :nostr, contactable: @directory, value: 'https://njump.to/osm')
    # Saved before the scheme validation existed.
    FactoryBot.build(:contact_way, :substack, contactable: @directory, value: 'javascript:alert(1)').save!(validate: false)

    get "/en/directories/#{@directory.id}"

    assert_select 'a[href="https://njump.to/osm"]'
    assert_select 'a[href^="javascript"]', count: 0
    assert_includes response.parsed_body.text, 'javascript:alert(1)'
  end

  test 'should list the delivery zones of a directory by mode' do
    FactoryBot.create(:delivery_zone, :department_77, deliverable: @directory)
    FactoryBot.create(:delivery_zone, :country_japan, deliverable: @directory)
    FactoryBot.create(:delivery_zone, mode: :continent, value: 'AS', deliverable: @directory)
    FactoryBot.create(:delivery_zone, :world, deliverable: @directory)

    get "/en/directories/#{@directory.id}"

    text = response.parsed_body.text.squish

    [*I18n.t(%w[FR-75 FR-77], scope: 'departments'), 'Japan', I18n.t('AS', scope: 'continents'),
     DeliveryZone.human_enum_name(:modes, :world)].each do |zone|
      assert_includes text, zone
    end
  end

  test 'should display the address, the contact ways and the links of a directory' do
    FactoryBot.create(:address, addressable: @directory, label: 'Madrid')
    FactoryBot.create(:contact_way, :email, contactable: @directory, value: 'shop@example.com')
    FactoryBot.create(:contact_way, :phone, contactable: @directory, value: '+33100000000')
    FactoryBot.create(:contact_way, :session, contactable: @directory, value: '05abcdef')
    FactoryBot.create(:weblink, weblinkable: @directory, url: 'https://example.com/a', title: 'Our shop')
    FactoryBot.create(:weblink, weblinkable: @directory, url: 'https://example.com/b')

    get "/en/directories/#{@directory.id}"

    assert_includes response.parsed_body.text, 'Madrid'
    assert_select 'a[href="mailto:shop@example.com"]'
    assert_select 'a[href^="tel:"]', text: '+33100000000'
    assert_includes response.parsed_body.text, '05abcdef'
    assert_select 'li a[href="https://example.com/a"]', text: 'Our shop'
  end

  test 'should display when a directory was updated' do
    @directory.update!(created_at: 1.year.ago, updated_at: 1.day.ago)

    get "/en/directories/#{@directory.id}"

    assert_includes response.parsed_body.text.squish, I18n.t('updated_on', date: '1 day')
  end

  {
    publisher: %w[edit destroy],
    nil => []
  }.each do |role, actions|
    test "should offer the actions allowed #{role ? "to a #{role}" : 'without login'} on a directory" do
      sign_in_with_role(role) if role

      get "/en/directories/#{@directory.id}"

      {
        'edit' => "/en/admin/directories/#{@directory.to_param}/edit",
        'destroy' => "/en/admin/directories/#{@directory.to_param}"
      }.each do |action, href|
        assert_select %(a[href="#{href}"]), count: action.in?(actions) ? 1 : 0, message: action
      end
    end
  end

  %w[grid table].each do |display|
    test "should display the directories as a #{display} and remember it" do
      get '/en/directories', params: { display: display }

      assert_response :ok
      assert_equal display, session[:directories_display]
    end
  end

  test 'should update the filtered directories and their count as a Turbo Stream' do
    get '/en/directories', params: { query: @directory.name }, as: :turbo_stream

    assert_select 'turbo-stream[action="update"][target="directories"]'
    assert_select 'turbo-stream[action="update"][target="directories_count"]'
    assert_select 'turbo-stream[target="geocoder_details"]', count: 0
  end

  {
    '127.0.0.1' => ['.alert-info', 'Paris'],
    '127.0.0.3' => ['.alert-warning', 'Unknown geolocation']
  }.each do |ip, (selector, location)|
    test "should display the location of #{ip} around which the directories are filtered" do
      get '/en/directories', params: { around_me: '1' }, env: { 'REMOTE_ADDR' => ip }, as: :turbo_stream

      assert_select %(turbo-stream[action="update"][target="geocoder_details"] #{selector}) do |alerts|
        assert_includes alerts.text, location
      end
    end
  end

  test 'should display the directories as a grid by default' do
    get '/en/directories', params: { display: 'unknown' }

    assert_response :ok
    assert_equal 'grid', session[:directories_display]
  end

  test 'should keep the remembered display mode when the given one is unknown' do
    get '/en/directories', params: { display: 'table' }
    get '/en/directories', params: { display: 'unknown' }

    assert_equal 'table', session[:directories_display]
  end

  test 'should propose a disabled directory and send it by email' do
    assert_enqueued_mail(DirectoryMailer, :send_new_directory) do
      assert_difference -> { Directory.count }, 1 do
        post_directory(name_en: 'Nouveau', description_en: 'Desc', category: :food, address_attributes: { label: 'Paris' })
      end
    end

    assert_not Directory.last.enabled
    assert_redirected_to directories_path
    assert_equal I18n.t('directories.create.notice'), flash[:notice]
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

  test 'should pretend to propose the directory when the captcha is filled' do
    assert_no_enqueued_mail(DirectoryMailer, :send_new_directory) do
      assert_no_difference -> { Directory.count } do
        post_directory(FactoryBot.attributes_for(:directory).merge(nickname: 'iamabot'))
      end
    end

    assert_redirected_to directories_path
    assert_equal I18n.t('directories.create.notice'), flash[:notice]
  end

  private

  def post_directory(directory)
    post '/en/directories', params: { directory: directory }
  end
end
