FactoryBot.define do
  factory :setting do
    comments_enabled { true }
    analytics_enabled { true }
    snowflakes_enabled { true }
    nostr_enabled { true }
    github_enabled { true }
  end
end
