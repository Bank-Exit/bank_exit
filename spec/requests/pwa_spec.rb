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

        it 'only references existing screenshots' do
          files = manifest['screenshots'].pluck('src')

          expect(files).to all(satisfy { |file| Rails.public_path.join(file.delete_prefix('/')).exist? })
        end

        # `image_path` raises on a missing asset: the icons exist.
        it { expect(manifest['icons'].pluck('src')).to all(match(%r{\A/assets/pwa/icon-(fr|en)-(maskable-)?\d+x\d+-\w+\.png\z})) }

        it 'has a translated screenshot for computers and phones' do
          screenshots = manifest['screenshots'].to_h { |screenshot| screenshot.values_at('form_factor', 'src') }

          expect(screenshots).to eq(
            'wide' => "/pwa/screenshot-wide-#{locale}.jpg",
            'narrow' => "/pwa/screenshot-narrow-#{locale}.jpg"
          )
        end

        it 'has an icon of each size for any shape and for the launcher masks' do
          icons = manifest['icons'].map { |icon| icon.values_at('purpose', 'sizes') }

          expect(icons).to contain_exactly(
            %w[any 192x192], %w[any 512x512], %w[maskable 192x192], %w[maskable 512x512]
          )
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

  describe 'GET /service-worker.js' do
    before { get '/service-worker.js' }

    it { expect(response).to have_http_status :ok }
    it { expect(response.media_type).to eq('text/javascript') }
  end

  describe 'GET /offline' do
    before do
      enable_feature(:analytics)
      allow(ActiveAnalytics).to receive(:record_request)

      get '/offline'
    end

    it { expect(response).to have_http_status :ok }
    it { expect(response.parsed_body.at_css('a.retry')['href']).to eq('') }
    it { expect(ActiveAnalytics).not_to have_received(:record_request) }
  end

  describe 'apple touch icon' do
    { fr: 'fr', en: 'en', de: 'en' }.each do |locale, logo|
      it "uses the #{logo} logo when locale is #{locale}" do
        get "/#{locale}"

        icon = response.parsed_body.at_css('link[rel="apple-touch-icon"]')

        expect(icon['href']).to match(%r{/assets/pwa/apple-touch-icon-#{logo}-\w+\.png\z})
      end
    end
  end
end
