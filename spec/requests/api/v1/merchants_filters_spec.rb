require 'rails_helper'

RSpec.describe 'API::V1::Merchants filters' do
  include_context 'with authenticated token'

  let(:headers) { { 'Authorization' => self.Authorization } }
  let(:returned_ids) { response.parsed_body['data'].pluck('id') }

  let!(:bakery) { create :merchant }
  let!(:atm) { create :merchant, category: 'atm' }

  describe 'GET /en/api/v1/merchants' do
    before { get '/en/api/v1/merchants', params: params, headers: headers }

    context 'without with_atms' do
      let(:params) { {} }

      it { expect(returned_ids).to contain_exactly(bakery.identifier) }
    end

    context 'when with_atms is "false"' do
      let(:params) { { with_atms: 'false' } }

      it { expect(returned_ids).to contain_exactly(bakery.identifier) }
    end

    context 'when with_atms is "true"' do
      let(:params) { { with_atms: 'true' } }

      it { expect(returned_ids).to contain_exactly(bakery.identifier, atm.identifier) }
    end
  end

  describe 'GET /en/api/v1/merchants with the token in the URL' do
    before { get '/en/api/v1/merchants', params: { token: api_token.token } }

    it { expect(response).to have_http_status :unauthorized }
  end
end
