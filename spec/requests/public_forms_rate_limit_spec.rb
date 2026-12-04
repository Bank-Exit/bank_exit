require 'rails_helper'

# See `SpamTrap.rate_limit_submissions`.
RSpec.describe 'Rate limit of the public forms' do
  {
    'POST /en/directories' => ['/en/directories', { directory: { category: :food } }],
    'POST /en/merchant_proposals' => ['/en/merchant_proposals', { merchant_proposal: { name: 'Foo' } }]
  }.each do |description, (path, params)|
    describe description do
      subject(:action) { post path, params: params }

      before do
        # The test cache store is a null store, so the count is stubbed.
        allow(Rails.cache).to receive(:increment).and_return(count)
      end

      context 'when the limit is not reached' do
        let(:count) { 5 }

        it { expect(action).not_to eq 429 }
      end

      context 'when the limit is reached' do
        let(:count) { 6 }

        it { expect(action).to eq 429 }
        it { expect { action }.not_to have_enqueued_mail }

        it 'renders the public 429 page' do
          action
          expect(response.body).to include('Too Many Requests')
        end
      end
    end
  end
end
