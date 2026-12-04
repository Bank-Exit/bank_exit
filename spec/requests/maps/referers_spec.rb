require 'rails_helper'

RSpec.describe 'Maps::Referers' do
  describe 'PATCH /maps/referer' do
    subject! { patch '/maps/referer' }

    it { expect(response).to have_http_status :ok }
  end

  describe 'map_referer_url of PATCH /maps/referer' do
    before { patch '/maps/referer', params: { map_referer_url: url } }

    context 'with an URL of the website' do
      let(:url) { 'http://www.example.com/en/maps/12/48.85/2.35?coin=monero' }

      it { expect(session[:map_referer_url]).to eq url }
    end

    {
      'a javascript URL' => 'javascript:alert(1)',
      'an external URL' => 'https://evil.test/en/maps',
      'a protocol-relative URL' => '//evil.test/en/maps',
      'an invalid URL' => 'http://exa mple.com'
    }.each do |description, value|
      context "with #{description}" do
        let(:url) { value }

        it { expect(response).to have_http_status :ok }
        it { expect(session[:map_referer_url]).to be_nil }
      end
    end
  end
end
