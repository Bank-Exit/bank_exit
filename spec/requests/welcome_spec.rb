require 'rails_helper'

RSpec.describe 'Welcome' do
  before do
    create_list :merchant, 3
    create_list :directory, 3
  end

  describe 'GET /' do
    subject! { get '/' }

    it { expect(response).to have_http_status :redirect }
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}" do
      subject! { get "/#{locale}" }

      it { expect(response).to have_http_status :ok }
    end
  end

  describe 'Christmas time forced from the URL' do
    subject! { get "/#{TEST_LOCALES.first}", params: params }

    before do
      travel_to Date.new(2026, 5, 1)
      disable_feature(:snowflakes)
    end

    context 'when `christmas=true` is given' do
      let(:params) { { christmas: 'true' } }

      it { expect(response.body).to include('snow-stack') }
    end

    context 'when `christmas` is not true' do
      let(:params) { { christmas: 'false' } }

      it { expect(response.body).not_to include('snow-stack') }
    end
  end

  describe 'skip link' do
    subject! { get '/en' }

    let(:page) { response.parsed_body }

    it 'links to the main content' do
      expect(page.at_css('a[href="#main"]').text.strip).to eq('Skip to content')
    end

    it { expect(page.at_css('main#main')).to be_present }
    it { expect(page.at_css('nav[aria-label="Main navigation"] #main_menu')).to be_present }
  end

  describe 'translated accessible names' do
    subject! { get '/fr' }

    let(:page) { response.parsed_body }

    it { expect(page.at_css('button[commandfor="search_modal"]')['aria-label']).to eq('Rechercher') }
    it { expect(page.at_css('button[popovertarget="main_menu"]')['aria-label']).to eq('Menu') }
    it { expect(page.at_css('[role="radiogroup"]')['aria-label']).to eq('Thème') }
    it { expect(page.at_css('button[popovertarget="popover-language"]')['aria-label']).to eq('Langue : Français') }
    it { expect(page.at_css('#popover-language')['class']).not_to include('dropdown-top') }
  end

  describe 'header images' do
    subject! { get '/en' }

    let(:menu) { response.parsed_body.at_css('#main_menu') }

    it 'hides the coin logos next to their name' do
      expect(menu.at_css('a[href*="coins"] img')['alt']).to eq('')
    end

    it 'names the map preview link' do
      expect(menu.at_css('img[src*="projects/map/cover"]')['alt']).to eq('Access the map')
    end
  end

  describe 'authenticated floating menu' do
    include_context 'with user role', :super_admin

    # Not a `subject!`, which would run before the sign in of the shared context.
    before { get '/en' }

    let(:fab) { response.parsed_body.at_css('.fab') }

    it { expect(fab.at_css('a[href="/en/admin"]')['aria-label']).to eq(I18n.t('application.nav.admin_area', locale: :en)) }
    it { expect(fab.at_css('a[data-turbo-method="delete"]')['aria-label']).to eq('Logout') }
  end

  describe 'modals' do
    subject! { get '/en' }

    let(:page) { response.parsed_body }

    it 'names the modal after its title' do
      expect(page.at_css('#modal_help_title').text.strip).to eq('Help')
    end

    it { expect(page.at_css('dialog#modal_help')['aria-labelledby']).to eq('modal_help_title') }
    it { expect(page.at_css('dialog#turbo-confirm')['aria-labelledby']).to be_nil }
  end

  describe 'theme switcher' do
    subject! { get '/en' }

    let(:auto_theme_radio) { response.parsed_body.at_css('input[name="theme"][value="auto"]') }

    it 'names the auto theme radio after the system theme' do
      expect(auto_theme_radio['aria-label']).to eq('Switch to system theme')
    end
  end
end
