require 'test_helper'

# Public pages in every locale. The behavior of each page is tested in one
# locale by its own test.
class PublicPagesTest < ActionDispatch::IntegrationTest
  # Pages redirected to their English version when requested without locale.
  PAGES = [
    '',
    '/announcements',
    '/blogs',
    *Blog.all.map { "/blogs/#{it.identifier}" },
    '/collective',
    '/ecosystem',
    '/faq',
    '/glossaries',
    '/local_groups',
    '/media',
    '/risks',
    '/stats',
    '/stats/daily_merchants',
    '/projects',
    *Project.all.map { "/projects/#{it.identifier}" },
    '/tutorials',
    *Tutorial.all.map { "/tutorials/#{it.identifier}" }
  ].freeze

  # Pages without redirection, or redirected elsewhere.
  OTHER_PAGES = [
    '/map',
    '/map?country=IT',
    '/map/6/123.45/-678.90',
    '/map/embed',
    '/directories',
    '/directories/new',
    '/contacts/Session',
    '/merchant_proposals/new',
    '/session/new'
  ].freeze

  TURBO_STREAM_PAGES = [
    *Coin.all.map { "/coins/#{it.identifier}" },
    '/contacts/Session',
    '/contacts/Nostr',
    '/contacts/Email',
    '/tutorials/session-messaging/report/new',
    '/blogs/nostr-protocol/report/new',
    '/projects/map/report/new'
  ].freeze

  NOT_FOUND_PAGES = %w[/blogs/fake /projects/fake /tutorials/fake].freeze
  NOT_FOUND_TURBO_STREAM_PAGES = %w[/coins/shitcoin /contacts/fakeID].freeze

  setup do
    FactoryBot.create_list(:ecosystem_item, 3)
    FactoryBot.create_list(:directory, 3)
    FactoryBot.create_list(:merchant, 3, country: 'FR')
  end

  I18n.available_locales.each do |locale|
    [*PAGES, *OTHER_PAGES].each do |path|
      test "should display /#{locale}#{path}" do
        get "/#{locale}#{path}"

        assert_response :ok
      end
    end

    TURBO_STREAM_PAGES.each do |path|
      test "should display /#{locale}#{path} as a Turbo Stream" do
        get "/#{locale}#{path}", as: :turbo_stream

        assert_response :ok
      end
    end

    test "should display the announcements of every mode in #{locale}" do
      Announcement.modes.each_key { FactoryBot.create(:announcement, mode: it, locale: locale) }

      get "/#{locale}/announcements"

      assert_response :ok
    end

    test "should display the search results in #{locale}" do
      FactoryBot.create(:directory, name: 'Monero')
      FactoryBot.create(:merchant, name: 'Monero')

      get "/#{locale}/search", params: { query: 'Monero' }

      assert_response :ok
    end

    test "should display the search results in #{locale} as a Turbo Stream" do
      FactoryBot.create(:directory, name: 'Monero')
      FactoryBot.create(:merchant, name: 'Monero')

      get "/#{locale}/search", params: { query: 'Monero' }, as: :turbo_stream

      assert_response :ok
    end

    test "should display a merchant and its comments in #{locale}" do
      merchant = FactoryBot.create(:merchant, :with_address, :with_opening_hours, :with_geometry_polygon,
                                   :with_all_contacts)
      FactoryBot.create_list(:comment, 3, commentable: merchant)
      FactoryBot.create(:comment, :flagged)

      get "/#{locale}/merchants/#{merchant.identifier}"

      assert_response :ok
    end

    test "should display the popup of a merchant in #{locale}" do
      merchant = FactoryBot.create(:comment).commentable

      get "/#{locale}/merchants/#{merchant.identifier}/popup"

      assert_response :ok
    end

    test "should display the itinerary form of a merchant in #{locale}" do
      merchant = FactoryBot.create(:merchant, :with_geometry_point)

      get "/#{locale}/merchants/#{merchant.identifier}/itinerary/new"

      assert_response :ok
    end

    test "should display the itinerary to a merchant in #{locale}" do
      stub_osrm_success
      merchant = FactoryBot.create(:merchant, :with_geometry_point)

      post "/#{locale}/merchants/#{merchant.identifier}/itinerary", params: { itinerary: { my_address: 'Paris' } },
                                                                    as: :turbo_stream

      assert_response :ok
    end

    test "should display the report form of a merchant in #{locale}" do
      merchant = FactoryBot.create(:merchant)

      get "/#{locale}/merchants/#{merchant.identifier}/report/new", as: :turbo_stream

      assert_response :ok
    end

    test "should display a directory and its details in #{locale}" do
      directory = FactoryBot.create(:directory)
      FactoryBot.create(:coin_wallet, :bitcoin, walletable: directory)
      FactoryBot.create(:contact_way, :twitter, contactable: directory)
      FactoryBot.create(:delivery_zone, :department_75, deliverable: directory)
      FactoryBot.create(:weblink, weblinkable: directory)

      get "/#{locale}/directories/#{directory.id}"

      assert_response :ok
    end

    test "should display a coin wallet in #{locale}" do
      get "/#{locale}/coin_wallets/#{FactoryBot.create(:coin_wallet).id}", as: :turbo_stream

      assert_response :ok
    end

    test "should list the merchants of the day as JSON in #{locale}" do
      get "/#{locale}/stats/daily_merchants", params: { date: Date.current.to_s }, as: :json

      merchant = MerchantDecorator.new(Merchant.order(created_at: :desc, id: :desc).first)

      assert_equal I18n.with_locale(locale) { merchant.to_osm_map.as_json }, response.parsed_body.first
    end

    {
      merchant: ->(merchant) { "/merchants/#{merchant.identifier}" },
      directory: ->(directory) { "/directories/#{directory.id}" }
    }.each do |factory, commentable_path|
      test "should display the comments of a #{factory} in #{locale}" do
        commentable = FactoryBot.create(factory)
        FactoryBot.create_list(:comment, 3, commentable: commentable)

        get "/#{locale}#{commentable_path.call(commentable)}/comments"

        assert_response :ok
      end

      test "should display the comment form of a #{factory} in #{locale}" do
        get "/#{locale}#{commentable_path.call(FactoryBot.create(factory))}/comments/new", as: :turbo_stream

        assert_response :ok
      end

      test "should display the report form of a comment of a #{factory} in #{locale}" do
        comment = FactoryBot.create(:comment, commentable: FactoryBot.create(factory))

        get "/#{locale}#{commentable_path.call(comment.commentable)}/comments/#{comment.id}/report/new",
            as: :turbo_stream

        assert_response :ok
      end
    end

    test "should list the values of a delivery zone mode in #{locale}" do
      get "/#{locale}/delivery_zones/mode_values", params: { mode: :department, target: 'foo', name: 'bar' },
                                                   as: :turbo_stream

      assert_response :ok
    end
  end

  [*PAGES, *NOT_FOUND_PAGES].each do |path|
    test "should redirect #{path.presence || '/'} to its English version" do
      get path.presence || '/'

      assert_redirected_to "/en#{path}"
    end
  end

  [*TURBO_STREAM_PAGES.grep(%r{\A/coins/}), *NOT_FOUND_TURBO_STREAM_PAGES.grep(%r{\A/coins/})].each do |path|
    test "should redirect the #{path} Turbo Stream to its English version" do
      get path, as: :turbo_stream

      assert_redirected_to "/en#{path}"
    end
  end

  NOT_FOUND_PAGES.each do |path|
    test "should not find /en#{path}" do
      get "/en#{path}"

      assert_response :not_found
    end
  end

  NOT_FOUND_TURBO_STREAM_PAGES.each do |path|
    test "should not find /en#{path} as a Turbo Stream" do
      get "/en#{path}", as: :turbo_stream

      assert_response :not_found
    end
  end

  test 'should display the license without locale' do
    get '/license'

    assert_response :ok
  end
end
