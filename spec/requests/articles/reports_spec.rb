require 'rails_helper'

RSpec.describe 'Articles::Reports' do
  reportables = {
    tutorials: 'session-messaging',
    blogs: 'nostr-protocol',
    projects: 'map'
  }.freeze

  reportables.each do |resource, identifier|
    TEST_LOCALES.each do |locale|
      describe "GET /#{locale}/#{resource}/:id/report/new" do
        subject(:request) do
          get "/#{locale}/#{resource}/#{reportable_id}/report/new",
              as: :turbo_stream
        end

        context 'when the reportable exists' do
          let(:reportable_id) { identifier }

          before { request }

          it { expect(response).to have_http_status(:ok) }

          it 'posts the form to the report path' do
            expect(response.body).to include(%(action="/#{locale}/#{resource}/#{identifier}/report"))
          end
        end

        context 'when the reportable does not exist' do
          let(:reportable_id) { 'fakeID' }

          before { request }

          it { expect(response).to have_http_status(:not_found) }
        end
      end
    end

    describe "GET /en/#{resource}/:id/report/new as HTML" do
      before { get "/en/#{resource}/#{identifier}/report/new" }

      it { expect(response).to redirect_to("/en/#{resource}/#{identifier}") }
    end

    describe "POST /en/#{resource}/:id/report" do
      subject(:request) do
        post "/en/#{resource}/#{identifier}/report",
             params: params,
             as: :turbo_stream
      end

      before do
        stub_request(:post, /api.github.com/)
        request
      end

      context 'when params are valid' do
        let(:params) do
          { article_report: { title: 'Foo Bar Baz', description: 'Foobar' } }
        end

        it { expect(response).to have_http_status(:ok) }
        it { expect(flash[:notice]).to eq(I18n.t('articles.reports.create.notice')) }
      end

      context 'when title is empty' do
        let(:params) do
          { article_report: { title: '', description: 'Foobar' } }
        end

        it { expect(response).to have_http_status(:unprocessable_content) }
      end

      context 'when description is empty' do
        let(:params) do
          { article_report: { title: 'Foo Bar', description: '' } }
        end

        it { expect(response).to have_http_status(:unprocessable_content) }
      end

      context 'when a bot makes the request' do
        let(:params) do
          { article_report: { title: 'Foo Bar', description: 'Foobar', nickname: 'bot' } }
        end

        it { expect(response).to have_http_status(:ok) }
        it { expect(flash[:notice]).to eq(I18n.t('articles.reports.create.notice')) }
        it { expect(a_request(:post, /api.github.com/)).not_to have_been_made }
      end
    end
  end

  describe 'Github integration' do
    {
      tutorials: ['session-messaging', 'Private Session messaging', 'tutorial'],
      blogs: ['nostr-protocol', 'Discover Nostr: A new protocol for sharing information on the Internet', 'blog'],
      projects: %w[map Map project]
    }.each do |resource, (identifier, title, type)|
      describe "POST /en/#{resource}/:id/report" do
        subject(:request) do
          post "/en/#{resource}/#{identifier}/report",
               params: {
                 article_report: { title: 'Foo Bar Baz', description: 'Foobar' }
               },
               as: :turbo_stream
        end

        context 'when Github API responds successfully' do
          before do
            stub_request(:post, /api.github.com/)
              .with(
                body: {
                  title: 'Foo Bar Baz',
                  body: <<~BODY,
                    An anomaly has been identified on the **#{title}** #{type}. Please take a look and fix content accordingly:

                    > Foobar

                    ---

                    - #{type.capitalize}: http://example.test/en/#{resource}/#{identifier}

                    *Note: this issue has been automatically opened from bank-exit website using the Github API.*
                  BODY
                  labels: [type, 'anomaly', 'english']
                }.to_json
              )

            request
          end

          it { expect(response).to have_http_status(:ok) }
        end

        context 'when the report is sent from another locale' do
          subject(:request) do
            post "/fr/#{resource}/#{identifier}/report",
                 params: {
                   article_report: { title: 'Foo Bar Baz', description: 'Foobar' }
                 },
                 as: :turbo_stream
          end

          before do
            stub_request(:post, /api.github.com/)
            request
          end

          it 'links to the English article' do
            expect(
              a_request(:post, /api.github.com/).with do |req|
                body = JSON.parse(req.body)
                body['body'].include?("http://example.test/en/#{resource}/#{identifier}\n") &&
                  body['labels'].include?('french')
              end
            ).to have_been_made
          end
        end

        context 'when Github API returns an error' do
          before do
            stub_request(:post, /api.github.com/)
              .to_return_json(body: { message: 'Foobar error' }, status: 422)

            request
          end

          it { expect(response).to have_http_status(:unprocessable_content) }
          it { expect(flash[:alert]).to eq('Github API error: Foobar error') }
        end
      end
    end
  end
end
