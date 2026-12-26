FactoryBot.define do
  factory :nostr_event do
    identifier { SecureRandom.uuid }
    published_on { Date.current }

    traits_for_enum :status
  end
end
