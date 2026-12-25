FactoryBot.define do
  factory :address do
    latitude  { 48.8566 } # Paris latitude
    longitude { 2.3522 } # Paris longitude
    sequence(:label) { 'Paris' }

    association :addressable, factory: :directory

    # Located at once, without running the enqueued job.
    after(:create) { GeocodeJob.perform_now(it) }
  end
end
