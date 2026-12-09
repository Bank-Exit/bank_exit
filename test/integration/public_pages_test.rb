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
    *Project.all.map { "/projects/#{it.identifier}" },
    '/tutorials',
    *Tutorial.all.map { "/tutorials/#{it.identifier}" }
  ].freeze

  TURBO_STREAM_PAGES = [
    *Coin.all.map { "/coins/#{it.identifier}" },
    '/contacts/Session',
    '/contacts/Nostr',
    '/contacts/Email'
  ].freeze

  NOT_FOUND_PAGES = %w[/blogs/fake /projects/fake /tutorials/fake].freeze
  NOT_FOUND_TURBO_STREAM_PAGES = %w[/coins/shitcoin /contacts/fakeID].freeze

  setup do
    FactoryBot.create_list(:ecosystem_item, 3)
    FactoryBot.create_list(:directory, 3)
    FactoryBot.create_list(:merchant, 3, country: 'FR')
  end

  I18n.available_locales.each do |locale|
    PAGES.each do |path|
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
