require 'rails_helper'

RSpec.describe FetchMerchants do
  subject(:call) { described_class.call(skip_countries: skip_countries) }

  let(:merchant_sync) { MerchantSync.last }
  let(:skip_countries) { false }

  before do
    disable_feature :nostr

    allow(Merchants::CheckAndReportRemovedOnOSM).to receive(:call)
    allow(Merchants::AssignCountry).to receive(:call).and_return({})
    allow(Merchants::CheckAndReactivate).to receive(:call)

    stub_overpass_request_success
  end

  describe '[Overpass API]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.overpass_api.first }

    # Retry without waiting.
    before do
      allow(Retry).to receive(:on).and_wrap_original do |original, *errors, **options, &block|
        original.call(*errors, **options, waiting_time: 0, &block)
      end
    end

    context 'when Overpass is at capacity then answers' do
      before do
        stub_request(:get, /overpass-api.de/)
          .to_return(status: 502).then
          .to_return_json(body: File.read('spec/fixtures/files/overpass_api_response.json'))
        call
      end

      it { expect(merchant_sync_step.status).to eq 'success' }
      it { expect(Merchant.count).to eq 3 }
    end

    context 'when error' do
      before { stub_overpass_request_failure }

      it { expect { call }.not_to(change(Merchant, :count)) }
      it { expect { call }.to have_broadcasted_to(:flashes) }

      describe 'flash messages' do
        before do
          allow(Merchant).to receive(:broadcast_flash)
          call
        end

        it { expect(Merchant).to have_received(:broadcast_flash).with(:alert, any_args) }
        it { expect(Merchant).not_to have_received(:broadcast_flash).with(:notice, any_args) }
      end

      describe 'status' do
        before { call }

        it { expect(merchant_sync.status).to eq 'error' }
        it { expect(merchant_sync_step.status).to eq 'error' }
      end
    end

    context 'when timeout errors are retried' do
      before do
        stub_request(:get, /overpass-api.de/)
          .to_raise(Net::ReadTimeout).then
          .to_return_json(body: File.read('spec/fixtures/files/overpass_api_response.json'))
        call
      end

      it { expect(merchant_sync_step.status).to eq 'success' }
      it { expect(Merchant.count).to eq 3 }
    end

    context 'when success' do
      it { expect { call }.to change(Merchant, :count).by(3) }

      describe 'flash messages' do
        before do
          allow(Merchant).to receive(:broadcast_flash)
          call
        end

        it { expect(Merchant).to have_received(:broadcast_flash).with(:notice, any_args).at_least(:once) }
      end

      describe 'status' do
        before { call }

        it { expect(merchant_sync.status).to eq 'success' }
        it { expect(merchant_sync_step.status).to eq 'success' }
      end
    end
  end

  describe '[JSONToGeoJSON]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.convert_to_geojson.first }

    context 'when success' do
      before do
        allow(JSONToGeoJSON).to receive(:call) { { features: [] }.as_json }
        call
      end

      it { expect(JSONToGeoJSON).to have_received(:call).once }

      it { expect(merchant_sync.status).to eq 'success' }
      it { expect(merchant_sync_step.status).to eq 'success' }
    end

    context 'when error' do
      before do
        allow(JSONToGeoJSON).to receive(:call).and_raise(StandardError)
        call
      end

      it { expect(merchant_sync.status).to eq 'error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[Upsert data]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.save_data.first }

    context 'when success' do
      before do
        call
      end

      it { expect(merchant_sync.status).to eq 'success' }
      it { expect(merchant_sync_step.status).to eq 'success' }
    end

    context 'when error' do
      before do
        allow(Merchant).to receive(:upsert_all).and_raise(StandardError)
        call
      end

      it { expect(merchant_sync.status).to eq 'error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[JSON storage attachment]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.attach_json.first }

    context 'when success' do
      before do
        call
      end

      it { expect(merchant_sync.raw_json).to be_attached }
      it { expect(merchant_sync.status).to eq 'success' }
      it { expect(merchant_sync_step.status).to eq 'success' }
    end

    context 'when error' do
      # The service creates its own `MerchantSync` instance: stub the
      # attachment of this very instance.
      before do
        allow(MerchantSync).to receive(:find_or_create_by!).and_wrap_original do |original, *args, **kwargs, &block|
          original.call(*args, **kwargs, &block).tap do |sync|
            allow(sync.raw_json).to receive(:attach).and_raise(StandardError)
          end
        end
        call
      end

      it { expect(merchant_sync.raw_json).not_to be_attached }
      it { expect(merchant_sync.status).to eq 'error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[CheckAndReportRemovedOnOSM]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.notify_github.first }

    context 'when success' do
      before do
        call
      end

      it { expect(Merchants::CheckAndReportRemovedOnOSM).to have_received(:call).with(['node/296731584', 'node/445766280', 'way/125059083']).once }

      it { expect(merchant_sync.status).to eq 'success' }
      it { expect(merchant_sync_step.status).to eq 'success' }
    end

    context 'when error' do
      before do
        allow(Merchants::CheckAndReportRemovedOnOSM).to receive(:call).and_raise(StandardError)
        call
      end

      it { expect(merchant_sync.status).to eq 'success_with_error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[CheckAndReactivate]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.reactivate_disabled.first }

    context 'when success' do
      before do
        call
      end

      it { expect(Merchants::CheckAndReactivate).to have_received(:call).once }

      it { expect(merchant_sync.status).to eq 'success' }
      it { expect(merchant_sync_step.status).to eq 'success' }
    end

    context 'when error' do
      before do
        allow(Merchants::CheckAndReactivate).to receive(:call).and_raise(StandardError)
        call
      end

      it { expect(merchant_sync.status).to eq 'success_with_error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[AssignCountry]' do
    context 'when :skip_countries is true' do
      let(:skip_countries) { true }

      before { call }

      it { expect(Merchants::AssignCountry).not_to have_received(:call) }
    end

    context 'when :skip_countries is false' do
      let(:skip_countries) { false }
      let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.assign_country.first }

      context 'when success' do
        before do
          call
        end

        it { expect(Merchants::AssignCountry).to have_received(:call).once }

        it { expect(merchant_sync.status).to eq 'success' }
        it { expect(merchant_sync_step.status).to eq 'success' }
      end

      context 'when error' do
        before do
          allow(Merchants::AssignCountry).to receive(:call).and_raise(StandardError)
          call
        end

        it { expect(merchant_sync.status).to eq 'success_with_error' }
        it { expect(merchant_sync_step.status).to eq 'error' }
      end
    end
  end

  describe '[NostrPublisher]' do
    let(:merchant_sync_step) { merchant_sync.merchant_sync_steps.publish_to_nostr.first }

    before do
      allow(NostrPublisher).to receive(:call)
    end

    context 'when :nostr feature is enabled' do
      before do
        enable_feature :nostr
      end

      context 'when new merchants have been referenced' do
        before do
          call
        end

        it { expect(NostrPublisher).to have_received(:call).with(instance_of(MerchantSync), identifier: instance_of(String)).once }

        it { expect(merchant_sync.status).to eq 'success' }
        it { expect(merchant_sync_step.status).to eq 'success' }
      end

      context 'when no new merchants have been referenced' do
        before do
          stub_overpass_request_success(empty_response: true)
          call
        end

        it { expect(NostrPublisher).not_to have_received(:call) }
      end
    end

    context 'when :nostr feature is disabled' do
      before do
        disable_feature :nostr
        call
      end

      it { expect(NostrPublisher).not_to have_received(:call) }
    end

    context 'when :nostr feature raise an error' do
      before do
        enable_feature :nostr
        allow(NostrPublisher).to receive(:call).and_raise(NostrErrors::MissingPrivateKey)

        call
      end

      it { expect(merchant_sync.status).to eq 'success_with_error' }
      it { expect(merchant_sync_step.status).to eq 'error' }
    end
  end

  describe '[cache]' do
    before { allow(Merchant).to receive(:expire_cache!) }

    context 'when the sync succeeds' do
      before { call }

      it { expect(Merchant).to have_received(:expire_cache!).once }
    end

    context 'when the sync fails' do
      before do
        stub_overpass_request_failure
        call
      end

      it { expect(Merchant).to have_received(:expire_cache!).once }
    end
  end
end
