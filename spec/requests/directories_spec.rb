require 'rails_helper'

RSpec.describe 'Directories' do
  let!(:directories) { create_list :directory, 3 }

  describe 'GET /directories' do
    subject! { get '/directories' }

    it { expect(response).to have_http_status :redirect }
  end

  describe 'GET /directories/new' do
    subject! { get '/directories/new' }

    it { expect(response).to have_http_status :redirect }
  end

  describe 'GET /directories/:id' do
    subject! { get "/directories/#{directory.id}" }

    let(:directory) { directories.first }

    it { expect(response).to have_http_status :redirect }
  end

  describe 'filters tooltip' do
    subject! { get '/en/directories' }

    let(:page) { response.parsed_body }
    let(:button) { page.at_css('.tooltip button[aria-describedby]') }

    it 'focuses a button described by the tooltip content' do
      expect(page.at_css("##{button['aria-describedby']}")['role']).to eq('tooltip')
    end

    it { expect(button['aria-label']).to eq('Details') }
  end

  describe 'contact ways of GET /en/directories/:id' do
    subject(:action) { get "/en/directories/#{directory.id}" }

    let(:directory) { directories.first }
    let(:page) { response.parsed_body }

    before do
      create :contact_way, :nostr, contactable: directory, value: 'https://njump.to/osm'

      # Saved before the scheme validation existed.
      build(:contact_way, :substack, contactable: directory, value: 'javascript:alert(1)')
        .save!(validate: false)

      action
    end

    it { expect(page.at_css('a[href="https://njump.to/osm"]')).to be_present }
    it { expect(page.at_css('a[href^="javascript"]')).to be_nil }
    it { expect(page.text).to include('javascript:alert(1)') }
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/directories" do
      subject! { get "/#{locale}/directories" }

      it { expect(response).to have_http_status :ok }
    end

    describe "GET /#{locale}/directories/new" do
      subject! { get "/#{locale}/directories/new" }

      it { expect(response).to have_http_status :ok }
    end

    describe "GET /#{locale}/directories/:id" do
      subject(:action) { get "/#{locale}/directories/#{directory.id}" }

      let(:directory) { directories.first }

      before do
        create :coin_wallet, :bitcoin, walletable: directory
        create :contact_way, :twitter, contactable: directory
        create :delivery_zone, :department_75, deliverable: directory
        create :weblink, weblinkable: directory

        action
      end

      it { expect(response).to have_http_status :ok }
    end
  end

  describe 'GET /en/directories with a display mode' do
    before do
      directory = directories.first
      create :coin_wallet, :bitcoin, walletable: directory
      create :contact_way, :twitter, contactable: directory
      create :delivery_zone, :department_75, deliverable: directory
    end

    %w[grid table].each do |display|
      context "when display mode is #{display}" do
        before { get '/en/directories', params: { display: display } }

        it { expect(response).to have_http_status :ok }
        it { expect(session[:directories_display]).to eq display }
      end
    end

    context 'when display mode is unknown' do
      before { get '/en/directories', params: { display: 'unknown' } }

      it { expect(response).to have_http_status :ok }
      it { expect(session[:directories_display]).to eq 'grid' }
    end

    context 'when display mode is unknown after a valid one' do
      before do
        get '/en/directories', params: { display: 'table' }
        get '/en/directories', params: { display: 'unknown' }
      end

      it { expect(session[:directories_display]).to eq 'table' }
    end
  end

  describe 'POST /en/directories' do
    subject(:action) { post path, params: params }

    let(:method) { :post }
    let(:path) { '/en/directories' }

    context 'with invalid params' do
      let(:params) do
        { directory: { category: :food } }
      end

      it { expect { action }.not_to(change(Directory, :count)) }
      it { expect { action }.not_to have_enqueued_mail(DirectoryMailer, :send_new_directory) }

      it 'does not create a new Directory', :aggregate_failures do
        action
        expect(response).to have_http_status :unprocessable_content
      end
    end

    context 'when captcha is filled' do
      let(:params) do
        { directory: attributes_for(:directory).merge(nickname: 'iamabot') }
      end

      it { expect { action }.not_to(change(Directory, :count)) }
      it { expect { action }.not_to have_enqueued_mail(DirectoryMailer, :send_new_directory) }

      it 'creates a new Directory', :aggregate_failures do
        action
        expect(response).to redirect_to(directories_path)
        expect(flash[:notice]).to eq(I18n.t('directories.create.notice'))
      end
    end

    context 'when user filled an invalid email' do
      let(:params) do
        { directory: attributes_for(:directory).merge(proposition_from: 'fake') }
      end

      it { expect { action }.not_to(change(Directory, :count)) }
      it { expect { action }.not_to have_enqueued_mail(DirectoryMailer, :send_new_directory) }

      describe '[HTTP Status]' do
        before { action }

        it { expect(response).to have_http_status :unprocessable_content }
        it { expect(flash[:notice]).to be_nil }
      end
    end

    context 'with valid params' do
      let(:params) do
        {
          directory: {
            name_en: 'Nouveau',
            description_en: 'Desc',
            category: :food,
            address_attributes: { label: 'Paris' }
          }
        }
      end

      it { expect { action }.to change(Directory, :count).by(1) }
      it { expect { action }.to have_enqueued_mail(DirectoryMailer, :send_new_directory) }

      it 'creates a new Directory', :aggregate_failures do
        action
        expect(Directory.last.enabled).to be false
        expect(response).to redirect_to(directories_path)
        expect(flash[:notice]).to eq(I18n.t('directories.create.notice'))
      end
    end
  end
end
