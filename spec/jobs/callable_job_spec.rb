require 'rails_helper'

RSpec.describe CallableJob do
  let(:service) do
    Class.new(ApplicationService) do
      def self.name = 'DummyCallableService'

      def initialize(positional, keyword:)
        @positional = positional
        @keyword = keyword
      end

      def call
        self.class.result = [@positional, @keyword]
      end

      class << self
        attr_accessor :result
      end
    end
  end

  before { stub_const('DummyCallableService', service) }

  describe '#perform' do
    subject(:perform) { described_class.perform_now('DummyCallableService', 'foo', keyword: 'bar') }

    it 'forwards positional and keyword arguments to the service' do
      perform

      expect(service.result).to eq %w[foo bar]
    end
  end

  describe 'Mixin::Callable.call_later' do
    subject(:call_later) { service.call_later('foo', keyword: 'bar') }

    it 'forwards positional and keyword arguments through the queue' do
      perform_enqueued_jobs { call_later }

      expect(service.result).to eq %w[foo bar]
    end
  end
end
