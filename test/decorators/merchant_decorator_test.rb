require 'test_helper'

class MerchantDecoratorTest < ActiveSupport::TestCase
  ADDRESS = { house_number: '12', street: 'Rue Exemple', postcode: '75000', city: 'Paris', country: 'fr' }.freeze

  {
    'Alice' => 'AL',
    'Alice Smith' => 'AS',
    'John Ronald Reuel Tolkien' => 'JT',
    '  Marie Curie  ' => 'MC',
    'Dr. John (Doe)?' => 'DD',
    "Mary-Kate O'Neil!" => 'MO',
    'Q' => 'Q',
    '' => '',
    'Éclair Ça' => 'ÉÇ',
    'École' => 'ÉC',
    'Кафе Москва' => 'КМ',
    '!!!' => '!!'
  }.each do |name, initials|
    test "should give #{initials.inspect} as initials of #{name.inspect}" do
      assert_equal initials, decorate(name: name).initials
    end
  end

  {
    {} => ['12 Rue Exemple', '75000 Paris', '🇫🇷 France'],
    { multiline: false } => ['12 Rue Exemple 75000 Paris', '🇫🇷 France'],
    { show_country: false } => ['12 Rue Exemple', '75000 Paris'],
    { multiline: false, show_country: false } => ['12 Rue Exemple 75000 Paris']
  }.each do |options, lines|
    test "should write the address lines with the options #{options}" do
      assert_equal lines, decorate(**ADDRESS).address_lines(**options)
    end
  end

  test 'should skip the missing parts of the address' do
    merchant = decorate(**ADDRESS, house_number: nil, postcode: nil)

    assert_equal ['Rue Exemple', 'Paris', '🇫🇷 France'], merchant.address_lines
  end

  test 'should write the country alone when the address only has a country' do
    merchant = decorate(house_number: nil, street: nil, postcode: nil, city: nil, country: 'fr')

    assert_equal ['🇫🇷 France'], merchant.address_lines
  end

  {
    {} => '🇫🇷 France',
    { show_label: false } => '🇫🇷',
    { show_flag: false } => 'France'
  }.each do |options, country|
    test "should format the country with the options #{options}" do
      assert_equal country, decorate(**ADDRESS).formatted_country(**options)
    end
  end

  # Open every day from 9:00 to 18:00, in the local time of the country.
  [
    ['2026-12-07 08:30', 'FR'],
    ['2026-12-07 08:30', 'fr'],
    ['2026-12-07 08:30', 'JP'],
    ['2026-12-07 15:00', 'FR'],
    # Daylight saving time
    ['2026-07-06 07:30', 'FR'],
    # Open in all the time zones of the country
    ['2026-12-07 12:00', 'ES']
  ].each do |time, country|
    test "should find the open schedule in #{country.inspect} on #{time} UTC" do
      assert_equal 0, open_schedule_index(time, country)
    end
  end

  [
    ['2026-12-07 08:30', 'GB'],
    ['2026-12-07 15:00', 'RE'],
    ['2026-12-07 15:00', 'JP'],
    # Daylight saving time
    ['2026-12-07 07:30', 'FR'],
    # Open in some of the time zones of the country only
    ['2026-12-07 15:00', 'US'],
    ['2026-12-07 08:30', 'ES'],
    # Unknown countries
    ['2026-12-07 12:00', nil],
    ['2026-12-07 12:00', 'France']
  ].each do |time, country|
    test "should find no open schedule in #{country.inspect} on #{time} UTC" do
      assert_nil open_schedule_index(time, country)
    end
  end

  # Closed on sundays, in the local time of the country.
  [
    ['2026-12-13 12:00', 'FR'],
    # Closed in all the time zones of the country
    ['2026-12-13 12:00', 'ES']
  ].each do |time, country|
    test "should find the closed schedule in #{country.inspect} on #{time} UTC" do
      assert_equal 1, closed_schedule_index(time, country)
    end
  end

  [
    ['2026-12-07 12:00', 'FR'],
    # Sunday in some of the time zones of the country only
    ['2026-12-14 06:00', 'US'],
    # Unknown country
    ['2026-12-13 12:00', nil]
  ].each do |time, country|
    test "should find no closed schedule in #{country.inspect} on #{time} UTC" do
      assert_nil closed_schedule_index(time, country)
    end
  end

  {
    'without survey' => [nil, false, :unknown],
    'surveyed a year ago' => [1.year, false, :soft],
    'surveyed exactly 2 years ago' => [2.years, false, :soft],
    'surveyed 30 months ago' => [30.months, false, :medium],
    'surveyed 5 years ago' => [5.years, true, :hard]
  }.each do |description, (age, outdated, level)|
    test "should tell whether a merchant #{description} might be outdated" do
      merchant = FactoryBot.create(:merchant, last_survey_on: age&.ago&.to_date).decorate

      assert_equal outdated, merchant.might_be_outdated?
    end

    test "should rate the outdated level of a merchant #{description}" do
      merchant = FactoryBot.create(:merchant, last_survey_on: age&.ago&.to_date).decorate

      assert_equal level, merchant.outdated_level
    end
  end

  {
    %w[bitcoin monero] => %w[BTC XMR],
    %w[lightning lightning_contactless] => %w[BTC-LN],
    %w[silver gold] => %w[XAG XAU],
    %w[june foobar] => %w[G1]
  }.each do |coins, tickers|
    test "should list the tickers of #{coins.to_sentence}" do
      assert_equal tickers, decorate(coins: coins).ticker_coins
    end
  end

  test 'should consider a Nostr contact as a social network' do
    merchant = decorate(contact_nostr: 'https://njump.to/npub1foobar')

    assert_predicate merchant, :social_networks?
    assert_includes merchant.all_links, 'https://njump.to/npub1foobar'
  end

  test 'should pin the merchant with its name in the geo URI' do
    merchant = decorate(name: 'Café & Co', latitude: 1.1, longitude: 2.2)

    assert_equal 'geo:1.1,2.2?q=1.1,2.2(Caf%C3%A9%20%26%20Co)', merchant.geo_uri
  end

  test 'should drive from the start to the merchant in Google Maps' do
    merchant = decorate(latitude: 1.1, longitude: 2.2)

    assert_equal 'https://www.google.com/maps/dir/?api=1&destination=1.1%2C2.2&origin=3.3%2C4.4&travelmode=driving',
                 merchant.google_maps_itinerary_url([3.3, 4.4])
  end

  test 'should drive from the start to the merchant in OsmAnd' do
    merchant = decorate(latitude: 1.1, longitude: 2.2)

    assert_equal 'https://osmand.net/map/?finish=1.1%2C2.2&profile=car&start=3.3%2C4.4',
                 merchant.osmand_itinerary_url([3.3, 4.4])
  end

  test 'should drive from the start to the merchant in Mappy' do
    merchant = decorate(latitude: 1.1, longitude: 2.2)

    assert_equal 'https://fr.mappy.com/itineraire#/recherche/3.3,4.4/1.1,2.2', merchant.mappy_itinerary_url([3.3, 4.4])
  end

  private

  def decorate(**)
    FactoryBot.build(:merchant, **).decorate
  end

  def open_schedule_index(utc_time, country)
    travel_to Time.find_zone!('UTC').parse(utc_time)

    decorate(country: country, opening_hours: 'Mo-Su 09:00-18:00').open_schedule_index
  end

  def closed_schedule_index(utc_time, country)
    travel_to Time.find_zone!('UTC').parse(utc_time)

    decorate(country: country, opening_hours: 'Mo-Sa 09:00-18:00; Su off').closed_schedule_index
  end
end
