# Geocodes an {Address} or a {DeliveryZone} once it is saved, as Nominatim can
# take several seconds to answer.
class GeocodeJob < ApplicationJob
  queue_as :default

  # One record at a time: Nominatim allows about one request per second, and a
  # directory can have many delivery zones.
  limits_concurrency key: 'nominatim'

  # Over more than an hour.
  retry_on(*SafeGeocoder::ERRORS, wait: :polynomially_longer, attempts: 8)

  # The record was deleted in the meantime.
  discard_on ActiveJob::DeserializationError

  # @param record [Address, DeliveryZone]
  def perform(record)
    record.geocode
    record.save!
  end
end
