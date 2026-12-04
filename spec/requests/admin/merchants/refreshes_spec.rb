require 'rails_helper'

RSpec.describe 'Admin::Merchants::Refreshes' do
  describe 'POST /admin/merchants/refresh.turbo_stream' do
    subject(:action) { post '/admin/merchants/refresh', as: :turbo_stream }

    %i[super_admin admin publisher moderator].each do |role|
      context "when role is #{role}" do
        include_context 'with user role', role

        it { expect { action }.to have_enqueued_job(CallableJob).with('FetchMerchants', :manual) }
        it { expect { action }.to change(MerchantSync.pending.manual, :count).by(1) }

        describe '[HTTP status]' do
          before { action }

          it { expect(response).to have_http_status :ok }
          it { expect(flash[:notice]).to eq I18n.t('admin.merchants.refreshes.create.notice') }
        end
      end
    end

    context 'when logged out' do
      include_context 'without login'

      it_behaves_like 'access unauthenticated'

      it { expect { action }.not_to have_enqueued_job(CallableJob) }
    end
  end
end
