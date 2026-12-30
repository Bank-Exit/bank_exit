require 'test_helper'

class MerchantTest < ActiveSupport::TestCase
  test 'should only find the merchants with the French country code in France' do
    in_france = FactoryBot.create(:merchant, country: 'FR')
    FactoryBot.create(:merchant, country: 'France')
    FactoryBot.create(:merchant, country: 'BE')

    assert_equal [in_france], Merchant.in_france
  end

  test 'should find the merchants added in the last 14 days' do
    recent = FactoryBot.create(:merchant, created_at: 13.days.ago)
    FactoryBot.create(:merchant, created_at: 15.days.ago)

    assert_equal [recent], Merchant.recently_added
  end

  test 'should tell whether the merchant was added in the last 14 days' do
    assert_predicate FactoryBot.build(:merchant, created_at: 13.days.ago), :recently_added?
    assert_not_predicate FactoryBot.build(:merchant, created_at: 15.days.ago), :recently_added?
  end

  test 'should detect the Lightning companion app condition from the coins' do
    assert_predicate FactoryBot.build(:merchant, :lightning_companion_app), :lightning_companion_app?
    assert_not_predicate FactoryBot.build(:merchant, :lightning), :lightning_companion_app?
    assert_not_predicate FactoryBot.build(:merchant), :lightning_companion_app?
  end

  test 'should replace the classic Lightning name with the companion app variant in the displayed coins' do
    companion = FactoryBot.build(:merchant, :bitcoin, :lightning_companion_app)
    classic = FactoryBot.build(:merchant, :lightning)

    assert_equal %w[lightning_companion_app bitcoin], companion.displayed_coin_names
    assert_equal %w[lightning], classic.displayed_coin_names
  end

  test 'should count the available merchants of each valid country' do
    FactoryBot.create_list(:merchant, 2, country: 'FR')
    FactoryBot.create(:merchant, country: 'FR', deleted_at: Time.current)
    FactoryBot.create(:merchant, country: 'ZZ')
    FactoryBot.create(:merchant, country: nil)

    assert_equal({ 'FR' => 2 }, Merchant.count_by_country)
  end

  test 'should give a page to the countries with enough merchants' do
    FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS, country: 'FR')
    FactoryBot.create_list(:merchant, Merchant::COUNTRY_PAGE_MIN_MERCHANTS - 1, country: 'CH')

    assert_equal %w[FR], Merchant.countries_with_page
  end

  test 'should assign the opening slots from the opening hours' do
    merchant = FactoryBot.create(:merchant, opening_hours: 'Mo 10:00-12:00')

    assert_equal [[600, 720]], merchant.opening_slots

    merchant.update!(opening_hours: 'Mo 10:00-13:00')

    assert_equal [[600, 780]], merchant.opening_slots

    merchant.update!(opening_hours: nil)

    assert_nil merchant.opening_slots
  end

  test 'should detect the time zone from the country and the coordinates' do
    merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43)

    assert_equal 'Atlantic/Canary', merchant.time_zone
  end

  test 'should keep a time zone fixed by hand' do
    merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43,
                                            time_zone: 'Europe/Madrid')

    merchant.update!(name: 'Foo')

    assert_equal 'Europe/Madrid', merchant.time_zone
  end

  test 'should detect again a cleared time zone' do
    merchant = FactoryBot.create(:merchant, country: 'ES', latitude: 28.12, longitude: -15.43,
                                            time_zone: 'Europe/Madrid')

    merchant.update!(time_zone: '')

    assert_equal 'Atlantic/Canary', merchant.time_zone
  end

  test 'should reject an unknown time zone' do
    merchant = FactoryBot.build(:merchant, time_zone: 'Europe/Atlantis')

    assert_not_predicate merchant, :valid?
    assert_includes merchant.errors.details[:time_zone], { error: :inclusion, value: 'Europe/Atlantis' }
  end

  test 'should find the merchants open at a time in their own time zone' do
    # Wednesday, 9:30 in Paris and 3:30 in New York.
    time = Time.find_zone!('UTC').parse('2026-12-16 08:30')
    open_in_paris = FactoryBot.create(:merchant, country: 'FR', opening_hours: 'Mo-Fr 09:00-18:00')
    FactoryBot.create(:merchant, country: 'US', latitude: 40.71, longitude: -74.01, opening_hours: 'Mo-Fr 09:00-18:00')
    FactoryBot.create(:merchant, country: 'FR', opening_hours: 'Mo-Fr 10:00-18:00')
    FactoryBot.create(:merchant, country: nil, opening_hours: '24/7')

    assert_equal [open_in_paris], Merchant.open_at(time)
  end

  test 'should find the merchants open at a time among a relation' do
    time = Time.find_zone!('UTC').parse('2026-12-16 08:30')
    monero = FactoryBot.create(:merchant, :monero, country: 'FR', opening_hours: '24/7')
    FactoryBot.create(:merchant, :bitcoin, country: 'FR', opening_hours: '24/7')

    assert_equal [monero], Merchant.monero.order(:name_en).open_at(time)
  end

  test 'should find no merchant open without time zone' do
    FactoryBot.create(:merchant, country: nil, opening_hours: '24/7')

    assert_empty Merchant.open_at(Time.current)
  end

  test 'should average the ratings of the comments which are not flagged' do
    merchant = FactoryBot.create(:merchant)
    FactoryBot.create(:comment, commentable: merchant, rating: 5)
    FactoryBot.create(:comment, commentable: merchant, rating: 4)
    FactoryBot.create(:comment, :flagged, commentable: merchant, rating: 1)

    assert_in_delta 4.5, merchant.average_rating
  end

  test 'should not average the ratings of flagged comments only' do
    merchant = FactoryBot.create(:merchant)
    FactoryBot.create(:comment, :flagged, commentable: merchant)

    assert_nil merchant.average_rating
  end

  test 'should average the ratings of the preloaded comments' do
    rated = FactoryBot.create(:merchant)
    FactoryBot.create(:comment, commentable: rated, rating: 5)
    FactoryBot.create(:comment, commentable: rated, rating: 4)
    flagged = FactoryBot.create(:comment, :flagged).commentable

    merchants = Merchant.preload(:available_comments).find(rated.id, flagged.id)

    assert_no_queries { assert_equal [4.5, nil], merchants.map(&:average_rating) }
  end

  test 'should list the deleted and the available merchants apart' do
    available = FactoryBot.create_list(:merchant, 2)
    deleted = FactoryBot.create(:merchant, :deleted)

    assert_equal [deleted], Merchant.deleted
    assert_contains_exactly available, Merchant.available
  end

  test 'should be available until deleted' do
    merchant = FactoryBot.create(:merchant)

    assert_predicate merchant, :available?
    assert_not_predicate merchant, :deleted?
  end

  test 'should not be available once deleted' do
    merchant = FactoryBot.create(:merchant, :deleted)

    assert_predicate merchant, :deleted?
    assert_not_predicate merchant, :available?
  end

  test 'should be deleted now by default' do
    freeze_time
    merchant = FactoryBot.create(:merchant)

    merchant.soft_delete!

    assert_equal Time.current, merchant.deleted_at
  end

  test 'should be deleted at the given time' do
    freeze_time
    merchant = FactoryBot.create(:merchant)

    merchant.soft_delete!(at: 2.days.ago)

    assert_equal 2.days.ago, merchant.deleted_at
  end

  test 'should be undeleted' do
    merchant = FactoryBot.create(:merchant, :deleted)

    merchant.undelete!

    assert_nil merchant.deleted_at
  end

  {
    name: ['Foobar DENTIST', 'Foobar dentist', 'Foobar Dentist'],
    full_address: ['1 dentist street, Foobar', '1 DENTIST street, Foobar'],
    description: ['Lorem ipsum dentist dolor sit amet', 'Lorem ipsum DENTIST dolor sit amet'],
    category: %w[dentist DENTIST]
  }.each do |attribute, matching_values|
    test "should search the merchants by #{attribute}, whatever the case" do
      matching = matching_values.map { FactoryBot.create(:merchant, attribute => it) }
      FactoryBot.create(:merchant, attribute => 'Does not match')

      assert_contains_exactly matching, Merchant.by_query('dentist')
    end
  end

  test 'should search the description of the current locale and its English fallback' do
    french = I18n.with_locale(:fr) do
      FactoryBot.create(:merchant, description: 'Boulangerie')
    end
    english = FactoryBot.create(:merchant, description: 'Dentist bakery')

    I18n.with_locale(:fr) do
      assert_contains_exactly [french], Merchant.by_query('boulangerie')
      assert_contains_exactly [english], Merchant.by_query('dentist')
    end
  end

  test 'should give the description of the current locale' do
    merchant = FactoryBot.create(
      :merchant, description_en: 'Fresh bread', description_fr: 'Pain frais'
    )

    I18n.with_locale(:fr) { assert_equal 'Pain frais', merchant.description }
    I18n.with_locale(:en) { assert_equal 'Fresh bread', merchant.description }
  end

  test 'should write the description of the current locale column' do
    merchant = I18n.with_locale(:fr) do
      FactoryBot.create(:merchant, description: 'Pain frais')
    end

    assert_equal 'Pain frais', merchant.reload.description_fr
    assert_nil merchant.description_en
  end

  test 'should read no description from a new merchant' do
    assert_nil Merchant.new.description
  end

  test 'should fall back on the English column' do
    merchant = FactoryBot.create(:merchant, description_en: 'Fresh bread')

    I18n.with_locale(:fr) { assert_equal 'Fresh bread', merchant.description }
  end

  test 'should search the name of the current locale and its English fallback' do
    french = I18n.with_locale(:fr) do
      FactoryBot.create(:merchant, name: 'Boulangerie')
    end
    english = FactoryBot.create(:merchant, name: 'Dentist bakery')

    I18n.with_locale(:fr) do
      assert_contains_exactly [french], Merchant.by_query('boulangerie')
      assert_contains_exactly [english], Merchant.by_query('dentist')
    end
  end

  test 'should give the name of the current locale' do
    merchant = FactoryBot.create(
      :merchant, name_en: 'Fresh bread', name_fr: 'Pain frais'
    )

    I18n.with_locale(:fr) { assert_equal 'Pain frais', merchant.name }
    I18n.with_locale(:en) { assert_equal 'Fresh bread', merchant.name }
  end

  test 'should write the name of the current locale column' do
    merchant = I18n.with_locale(:fr) do
      FactoryBot.create(:merchant, name: 'Pain frais')
    end

    assert_equal 'Pain frais', merchant.reload.name_fr
    assert_nil merchant.name_en
  end

  test 'should read no name from a new merchant' do
    assert_nil Merchant.new.name
  end

  test 'should fall back on the English name column' do
    merchant = FactoryBot.create(:merchant, name_en: 'Fresh bread')

    I18n.with_locale(:fr) { assert_equal 'Fresh bread', merchant.name }
  end

  test 'should search the merchants by exact identifier' do
    merchant = FactoryBot.create(:merchant, identifier: 'dentist')
    FactoryBot.create(:merchant, identifier: 'dent')
    FactoryBot.create(:merchant, identifier: 'hotel')

    assert_equal [merchant], Merchant.by_query('dentist')
  end

  test 'should list the merchants of a category' do
    merchant = FactoryBot.create(:merchant, category: 'handicraft')
    FactoryBot.create(:merchant, category: 'restaurant')

    assert_equal [merchant], Merchant.by_category('handicraft')
  end

  test 'should find the merchants with NULL or blank details' do
    null_opening_hours = FactoryBot.create(:merchant, opening_hours: nil)
    blank_opening_hours = FactoryBot.create(:merchant, opening_hours: '')
    FactoryBot.create(:merchant, :with_opening_hours)

    assert_contains_exactly [null_opening_hours, blank_opening_hours], Merchant.missing_detail('opening_hours')
  end

  test 'should require every contact column to be missing' do
    without_contact = FactoryBot.create(:merchant, phone: nil, email: '')
    FactoryBot.create(:merchant, phone: '+33123456789', email: nil)

    assert_contains_exactly [without_contact], Merchant.missing_detail('contact')
  end

  test 'should list the sorted countries of the available merchants' do
    FactoryBot.create_list(:merchant, 2, country: 'FR')
    FactoryBot.create(:merchant, country: 'CH')
    FactoryBot.create(:merchant, country: nil)
    FactoryBot.create(:merchant, :deleted, country: 'DE')

    assert_equal %w[CH FR], Merchant.available_countries
  end

  test 'should keep the same cache version until the cache expires' do
    with_memory_cache do
      assert_equal Merchant.cache_version, Merchant.cache_version
    end
  end

  test 'should change the cache version when the cache expires' do
    with_memory_cache do
      assert_changes -> { Merchant.cache_version } do
        Merchant.expire_cache!
      end
    end
  end

  test 'should expire the caches built from the merchants' do
    with_memory_cache do
      Merchant.available_countries # Caches an empty list
      FactoryBot.create(:merchant, country: 'FR')

      assert_changes -> { Merchant.available_countries }, from: [], to: %w[FR] do
        Merchant.expire_cache!
      end
    end
  end

  %i[bitcoin monero june].each do |coin|
    test "should list the #{coin} merchants" do
      merchant = FactoryBot.create(:merchant, coin => true)
      (%i[bitcoin monero june] - [coin]).each do |other_coin|
        FactoryBot.create(:merchant, other_coin => true, coin => false)
      end

      assert_equal [merchant], Merchant.public_send(coin)
    end
  end

  test 'should keep the public identifier of a node' do
    merchant = FactoryBot.build_stubbed(
      :merchant, identifier: '123', original_identifier: 'node/123', name: 'My Shop'
    )

    assert_equal '123', merchant.public_identifier
    assert_equal '123-my-shop', merchant.to_param
  end

  test 'should suffix the public identifier of a way' do
    merchant = FactoryBot.build_stubbed(
      :merchant, identifier: '123', original_identifier: 'way/123', name: 'My Shop'
    )

    assert_equal '123~', merchant.public_identifier
    assert_equal '123~-my-shop', merchant.to_param
  end

  test 'should keep the identifier of legacy records without a typed OSM identifier' do
    [nil, '', 'legacy'].each do |original_identifier|
      merchant = FactoryBot.build_stubbed(
        :merchant, identifier: '123', original_identifier: original_identifier
      )

      assert_equal '123', merchant.public_identifier
    end
  end

  test 'should find a way by its public identifier' do
    merchant = create_osm_merchant('way', name: 'My Shop')

    assert_equal merchant, Merchant.find_by_param!('123~-my-shop')
    assert_equal merchant, Merchant.find_by_param!('123~')
  end

  test 'should find a legacy non-node merchant by its numeric identifier with an old slug' do
    merchant = create_osm_merchant('way', name: 'Current Shop')

    assert_equal merchant, Merchant.find_by_param!('123-old-shop')
  end

  test 'should disambiguate legacy identifiers by slug and prefer nodes on conflict' do
    node = create_osm_merchant('node', name: 'Shared')
    way = create_osm_merchant('way', name: 'Way Shop')

    assert_equal way, Merchant.find_by_param!('123-way-shop')
    assert_raises(ActiveRecord::RecordNotFound) { Merchant.find_by_param!('123-unknown') }
    assert_equal node, Merchant.find_by_param!('123')
    assert_equal node, Merchant.find_by_param!('123-shared')
  end

  test 'should search merchants by identifier, including duplicates' do
    merchants = %w[node way].map { create_osm_merchant(it) }

    assert_contains_exactly merchants, Merchant.by_query('123')
  end

  test 'should export only the wallet coins to the directory' do
    merchant = FactoryBot.create(:merchant, coins: %i[bitcoin lightning_contactless])

    directory = merchant.to_directory!

    assert_equal %w[bitcoin], directory.coin_wallets.map(&:coin)
  end

  private

  def create_osm_merchant(type, name: nil)
    FactoryBot.create(
      :merchant, identifier: '123', original_identifier: "#{type}/123", name: name
    )
  end

  # The test environment uses a null store, which caches nothing.
  def with_memory_cache
    original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    yield
  ensure
    Rails.cache = original_cache
  end
end
