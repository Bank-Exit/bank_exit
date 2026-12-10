# Stubs the geocoder lookups with `test/fixtures/files/geocoder_stubs.yaml`.
module GeocoderStubs
  FIXTURE_PATH = Rails.root.join('test/fixtures/files/geocoder_stubs.yaml')

  def self.load!
    Geocoder::Lookup::Test.reset

    YAML.load_file(FIXTURE_PATH, aliases: true).each do |query, results|
      Geocoder::Lookup::Test.add_stub(query_key(query), results)
    end
  end

  # Coordinates are written as JSON arrays.
  def self.query_key(query)
    query.start_with?('[') ? JSON.parse(query) : query.strip
  end
  private_class_method :query_key
end

RSpec.configure do |config|
  config.before(:suite) do
    Geocoder.configure(lookup: :test, ip_lookup: :test)
    GeocoderStubs.load!
  end
end

# Monkey patch to add missing keys
module Geocoder
  module Result
    class Test < Base
      def town
        data['town']
      end

      def street
        data['street']
      end

      def coordinates
        [data['latitude'].to_f, data['longitude'].to_f]
      end
    end
  end
end
