require 'rails_helper'

RSpec.describe 'PWA' do
  describe 'GET /:locale/manifest.json' do
    I18n.available_locales.each do |locale|
      context "when locale is #{locale}" do
        subject(:manifest) { response.parsed_body }

        before { get "/#{locale}/manifest.json" }

        it { expect(response).to have_http_status :ok }
        it { expect(manifest['start_url']).to eq("/#{locale}/?source=pwa") }
        it { expect(manifest['description']).to eq(I18n.t('seo.default.description', locale: locale)) }

        it 'only references existing files' do
          files = (manifest['icons'] + manifest['screenshots']).pluck('src')

          expect(files).to all(satisfy { |file| Rails.public_path.join(file.delete_prefix('/')).exist? })
        end

        it 'has no maskable icon, which would shrink the splash screen logo' do
          expect(manifest['icons'].pluck('purpose')).to all(eq('any'))
        end
      end
    end
  end

  describe 'GET /manifest.json' do
    it 'falls back to the default locale' do
      get '/manifest.json'

      expect(response.parsed_body['start_url']).to eq('/en/?source=pwa')
    end

    it 'ignores an unknown locale' do
      get '/manifest.json', params: { locale: '/example.com' }

      expect(response.parsed_body['start_url']).to eq('/en/?source=pwa')
    end
  end

  describe 'apple touch icon' do
    { fr: 'fr', en: 'en', de: 'en' }.each do |locale, logo|
      it "uses the #{logo} logo when locale is #{locale}" do
        get "/#{locale}"

        icon = response.parsed_body.at_css('link[rel="apple-touch-icon"]')

        expect(icon['href']).to end_with("/pwa/apple-touch-icon-#{logo}.png")
      end
    end
  end
end
