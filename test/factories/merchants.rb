FactoryBot.define do
  factory :merchant do
    identifier { SecureRandom.hex(10) }
    original_identifier { "node/#{identifier}" }
    sequence(:name) { |n| "Merchant ##{n}" }
    slug { name.parameterize }
    category { 'bakery' }

    trait :bitcoin do
      bitcoin { true }
    end

    trait :lightning do
      lightning { true }
    end

    trait :lightning_companion_app do
      lightning { true }
      coins { %w[lightning lightning_companion_app] }
    end

    trait :lightning_contactless do
      contact_less { true }
    end

    trait :monero do
      monero { true }
    end

    trait :june do
      june { true }
    end

    after(:build) do |merchant|
      merchant.coins << :bitcoin if merchant.bitcoin?
      merchant.coins << :lightning if merchant.lightning? && merchant.coins.exclude?('lightning')
      merchant.coins << :lightning_contactless if merchant.contact_less?
      merchant.coins << :monero if merchant.monero?
      merchant.coins << :june if merchant.june?
    end

    with_address

    trait :with_address do
      house_number { '1' }
      street { 'Foo' }
      postcode { 'Bar' }
      city { 'MyCity' }
      country { 'FR' }
      full_address { '1 Foo Bar - MyCity, FR' }
      continent_code { COUNTRY_TO_CONTINENT[country] }
    end

    trait :with_opening_hours do
      opening_hours { 'Mo-Su 09:00-21:00' }
    end

    trait :with_logo do
      logo { Rack::Test::UploadedFile.new(Rails.root.join('test/fixtures/files/1x1.png'), 'image/png') }
    end

    trait :with_banner do
      banner { Rack::Test::UploadedFile.new(Rails.root.join('test/fixtures/files/1x1.png'), 'image/png') }
    end

    trait :with_latlon do
      latitude { 1.1 }
      longitude { 2.2 }
    end

    trait :french_polynesia do
      latitude { 1.11 }
      longitude { 2.22 }
    end

    trait :guadeloupe do
      latitude { 1.12 }
      longitude { 2.23 }
    end

    trait :martinique do
      latitude { 1.13 }
      longitude { 2.24 }
    end

    trait :reunion do
      latitude { 1.14 }
      longitude { 2.25 }
    end

    trait :mayotte do
      latitude { 1.15 }
      longitude { 2.26 }
    end

    trait :bonaire_na do
      latitude { 12.130539 }
      longitude { -68.2843722 }
    end

    trait :greater_london_eu do
      latitude { 51.5047828 }
      longitude { -0.0973671 }
    end

    trait :aruba do
      latitude { 12.5211 }
      longitude { -69.9683 }
    end

    trait :curacao do
      latitude { 12.1696 }
      longitude { -68.99 }
    end

    trait :sint_maarten do
      latitude { 18.0425 }
      longitude { -63.0548 }
    end

    trait :atlantic_ocean do
      latitude { 0.0 }
      longitude { -30.0 }
    end

    trait :with_geometry_polygon do
      geometry do
        {
          type: 'Polygon',
          coordinates: [
            [
              [7.7556551, 48.6221281]
            ]
          ]
        }
      end
    end

    trait :with_geometry_point do
      geometry do
        {
          type: 'Point',
          coordinates: [7.7556551, 48.6221281]
        }
      end
    end

    trait :deleted do
      deleted_at { 1.minute.ago }
    end

    trait :with_all_contacts do
      contact_session { 'foobar' }
      contact_signal { 'foobar' }
      contact_matrix { 'foobar' }
      contact_jabber { 'foobar' }
      contact_telegram { 'foobar' }
      contact_facebook { 'foobar' }
      contact_instagram { 'foobar' }
      contact_twitter { 'foobar' }
      contact_youtube { 'foobar' }
      contact_tiktok { 'foobar' }
      contact_linkedin { 'foobar' }
      contact_tripadvisor { 'foobar' }
      contact_odysee { 'foobar' }
      contact_crowdbunker { 'foobar' }
      contact_francelibretv { 'https://francelibre.tv' }
    end
  end
end
