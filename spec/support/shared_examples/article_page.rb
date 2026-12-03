# Show page of an `Article` subclass, set by the `Articlable` concern.
#
# @param model [Class<Article>]
RSpec.shared_examples 'an article page' do |model|
  subject! { get "/en/#{folder}/#{article.identifier}" }

  let(:folder) { model.name.underscore.pluralize }
  let(:articles) { I18n.with_locale(:en) { model.all } }
  let(:article) { articles.second }

  it { expect(response).to have_http_status :ok }

  it 'sets the article title' do
    # meta-tags truncates long titles
    expect(response.parsed_body.at_css('title').text).to start_with article.title.first(40)
  end

  it 'shares the article link by email' do
    mail_link = response.parsed_body.at_css('a[href^="mailto:"]')

    expect(CGI.unescape(mail_link[:href])).to include "/en/#{folder}/#{article.identifier}"
  end

  it 'links the previous and next articles', :aggregate_failures do
    expect(response.body).to include %(href="/en/#{folder}/#{articles.first.identifier}")
    expect(response.body).to include %(href="/en/#{folder}/#{articles.third.identifier}")
  end
end
