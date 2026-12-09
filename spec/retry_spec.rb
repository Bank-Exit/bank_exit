require 'spec_helper'
require 'retry'

# rubocop:disable-next Lint/SuppressedException
RSpec.describe Retry do
  describe '.on' do
    it 'tries 5 times, waiting 15 s before the first retry by default' do
      allow(described_class).to receive(:new).and_call_original

      described_class.on(StandardError) { nil }

      expect(described_class).to have_received(:new).with([StandardError], times: 5, waiting_time: 15, on_retry: nil)
    end

    context 'when no exception happens' do
      it 'runs' do
        retries = 0
        described_class.on(StandardError, times: 3) do
          retries += 1
        end
        expect(retries).to eq 1
      end
    end

    context 'when a different exception happens' do
      it 'runs' do
        custom_error = Class.new(StandardError)

        retries = 0
        begin
          described_class.on(custom_error, times: 3) do
            retries += 1
            raise "Raising number #{time}"
          end
        rescue StandardError
        end
        expect(retries).to eq 1
      end
    end

    context 'when an exception happens' do
      it 'retries several times' do
        retries = 0
        begin
          described_class.on(StandardError, times: 2, waiting_time: 0.3) do |time|
            retries += 1
            raise "Raising number #{time}"
          end
        rescue StandardError
        end
        expect(retries).to eq 2
      end

      it 'raises the exception' do
        custom_error = Class.new(StandardError)
        custom_error_2 = Class.new(StandardError)
        expect do
          described_class.on(custom_error, custom_error_2, times: 3, waiting_time: 0) do |time|
            raise custom_error_2, "Raising number #{time}"
          end
        end
          .to raise_error 'Raising number 2'
      end
    end
  end

  describe '#run' do
    let(:instance) { described_class.new(StandardError, times: 4, waiting_time: 10) }
    let(:waiting_times) { [] }

    before do
      allow(instance).to receive(:sleep) { waiting_times << it }
      allow(instance).to receive(:rand).and_return(0.5) # No jitter

      begin
        instance.run { raise 'Error' }
      rescue RuntimeError
        # Raised after the last attempt
      end
    end

    it 'doubles the waiting time after each retry' do
      expect(waiting_times).to match [
        be_within(0.01).of(10),
        be_within(0.01).of(20),
        be_within(0.01).of(40)
      ]
    end
  end
end
