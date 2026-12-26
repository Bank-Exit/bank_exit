FactoryBot.define do
  factory :setting do
    comments_enabled { true }
    analytics_enabled { true }
    snowflakes_enabled { true }
    nostr_enabled { true }
    nostr_relays { ['wss://example.com'] }
    github_enabled { true }
  end
end
