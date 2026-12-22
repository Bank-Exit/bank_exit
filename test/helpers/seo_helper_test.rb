require 'test_helper'

class SEOHelperTest < ActionView::TestCase
  include ApplicationHelper

  {
    Blog => %i[blogs_url blog_url],
    Project => %i[projects_url project_url],
    Tutorial => %i[tutorials_url tutorial_url]
  }.each do |model, (index_url, article_url)|
    test "should describe the breadcrumb of a #{model.name.downcase}" do
      article = model.all(decorate: true).first
      index_name = I18n.t("application.header.#{model.name.downcase.pluralize}")

      json = schema_dot_org_breadcrumb_article(article)

      assert_equal 'https://schema.org', json[:@context]
      assert_equal 'BreadcrumbList', json[:@type]
      assert_equal [
        { '@type': 'ListItem', position: 1, item: { name: I18n.t('application.header.home'), url: root_url } },
        { '@type': 'ListItem', position: 2, item: { name: index_name, url: public_send(index_url) } },
        { '@type': 'ListItem', position: 3, item: { name: article.title, url: public_send(article_url, article) } }
      ], json[:itemListElement]
    end
  end

  {
    Blog => ['BlogPosting', :blog_url],
    Project => ['TechArticle', :project_url],
    Tutorial => ['TechArticle', :tutorial_url]
  }.each do |model, (type, article_url)|
    test "should describe a #{model.name.downcase} with the properties of an article" do
      article = model.all(decorate: true).first

      json = public_send("schema_dot_org_#{model.name.downcase}", article)

      assert_equal type, json[:@type]
      assert_equal article.title, json[:headline]
      assert_equal public_send(article_url, article), json[:url]
      assert_equal image_url(article.share_image), json[:image]
    end
  end

  test 'should describe an article without image with the one of the site' do
    blog = Blog.all(decorate: true).first

    json = stub_method(blog, :share_image?, proc { false }) { schema_dot_org_blog(blog) }

    assert_equal default_image_url, json[:image]
  end

  test 'should give the collective as author of an article without author' do
    blog = Blog.all(decorate: true).find { it.author.blank? }

    author = schema_dot_org_blog(blog)[:author]

    assert_equal({ '@type': 'Organization', name: SEOHelper::ORGANIZATION_NAME, url: root_url }, author)
  end

  test 'should give the author of an article as a person' do
    tutorial = Tutorial.all(decorate: true).find { it.author.present? }

    author = schema_dot_org_tutorial(tutorial)[:author]

    assert_equal({ '@type': 'Person', name: tutorial.author }, author)
  end

  test 'should date an article only when it has a date' do
    blog = Blog.all(decorate: true).first
    project = Project.all(decorate: true).first

    assert_equal blog.created_at, schema_dot_org_blog(blog)[:datePublished]
    assert_not schema_dot_org_project(project).key?(:datePublished)
  end

  test 'should describe the payment of a directory as the one of a merchant' do
    directory = FactoryBot.create(:directory)
    FactoryBot.create(:coin_wallet, :bitcoin, walletable: directory)
    FactoryBot.create(:coin_wallet, :monero, walletable: directory)
    FactoryBot.create(:coin_wallet, :june, walletable: directory, enabled: false)

    json = schema_dot_org_directory(directory)

    assert_equal 'Cryptocurrency', json[:paymentAccepted]
    assert_equal 'BTC, XMR', json[:currenciesAccepted]
    assert_not json.key?(:acceptedPaymentMethod)
  end

  test 'should give the contacts of a directory their own properties' do
    directory = FactoryBot.create(:directory)
    FactoryBot.create(:contact_way, :email, value: 'foo@example.test', contactable: directory)
    FactoryBot.create(:contact_way, :phone, value: '+33123456789', contactable: directory)
    FactoryBot.create(:contact_way, :website, value: 'https://foo.example.test', contactable: directory)
    twitter = FactoryBot.create(:contact_way, :twitter, value: 'foo', contactable: directory)

    json = schema_dot_org_directory(directory)

    assert_equal(
      { email: 'foo@example.test', telephone: '+33123456789', url: 'https://foo.example.test',
        sameAs: [twitter.value] },
      json.slice(:email, :telephone, :url, :sameAs)
    )
  end

  test 'should describe a directory with its description, address and logo' do
    directory = FactoryBot.create(:directory, :with_logo)
    # Not saved: the geocoding would replace the address.
    directory.build_address(house_number: '12', street: 'Rue Exemple', postcode: '75000', city: 'Paris',
                            country_code: 'fr')

    json = schema_dot_org_directory(directory)

    assert_equal directory.description, json[:description]
    assert_equal({ '@type': 'PostalAddress', streetAddress: '12 Rue Exemple', postalCode: '75000',
                   addressLocality: 'Paris', addressCountry: 'fr' }, json[:address])
    assert_predicate json[:logo], :present?
  end

  test 'should give the street of a merchant without house number' do
    merchant = FactoryBot.build(:merchant, house_number: nil, street: 'Rue Exemple')

    assert_equal 'Rue Exemple', schema_dot_org_merchant_address(merchant)[:streetAddress]
  end

  test 'should rate a merchant from its comments which are not flagged, on the form scale' do
    merchant = merchant_with_comments(ratings: [4, 2], flagged_rating: 1)

    assert_equal({ '@type': 'AggregateRating', ratingValue: 3.0, bestRating: 5, worstRating: 1, reviewCount: 2 },
                 schema_dot_org_merchant(merchant)[:aggregateRating])
  end

  test 'should list the reviews of a merchant without its flagged comments' do
    merchant = merchant_with_comments(ratings: [4], flagged_rating: 1)

    reviews = schema_dot_org_merchant(merchant)[:review]

    assert_equal [{ '@type': 'Rating', ratingValue: 4, bestRating: 5, worstRating: 1 }], reviews.pluck(:reviewRating)
  end

  test 'should name the anonymous author of a review as unknown' do
    merchant = merchant_with_comments(ratings: [4])

    review = schema_dot_org_merchant(merchant)[:review].sole

    assert_equal I18n.t('unknown'), review.dig(:author, :name)
  end

  test 'should not rate a merchant with flagged comments only' do
    merchant = merchant_with_comments(ratings: [], flagged_rating: 1)

    json = schema_dot_org_merchant(merchant)

    assert_nil json[:aggregateRating]
    assert_nil json[:review]
  end

  test 'should describe the video of a blog' do
    blog = Blog.all(decorate: true).find(&:video?)

    assert_equal({ '@type': 'VideoObject', name: blog.video_title, embedUrl: blog.video_url },
                 schema_dot_org_blog(blog)[:video])
  end

  test 'should give the language of a translated article' do
    I18n.with_locale(:fr) do
      tutorial = Tutorial.find_all(%w[accounting], decorate: true).sole

      assert_equal :fr, schema_dot_org_tutorial(tutorial)[:inLanguage]
    end
  end

  test 'should give the default language to an article not translated in the current locale' do
    I18n.with_locale(:de) do
      tutorial = Tutorial.find_all(%w[accounting], decorate: true).sole

      assert_equal I18n.default_locale, schema_dot_org_tutorial(tutorial)[:inLanguage]
    end
  end

  test 'should give the collective as publisher of an article' do
    blog = Blog.all(decorate: true).first

    publisher = schema_dot_org_blog(blog)[:publisher]

    assert_equal({ '@type': 'Organization', name: SEOHelper::ORGANIZATION_NAME, url: root_url,
                   logo: { '@type': 'ImageObject', url: asset_url(logo_by_locale) } }, publisher)
  end

  test 'should leave the source code of the Mermaid diagrams out of the body of an article' do
    blog = Blog.find_all(%w[nostr-protocol], decorate: true).sole

    body = schema_dot_org_blog(blog)[:articleBody]

    assert_match 'Nostr', body
    assert_no_match 'flowchart', body
  end

  test 'should describe each term of the glossary with its anchor and full titles' do
    glossaries = Glossary.load_from_yaml_file
    monero = glossaries.find { it.acronym == 'XMR' }

    json = schema_dot_org_glossary(glossaries)

    assert_equal 'DefinedTermSet', json[:@type]
    assert_equal glossaries.size, json[:hasDefinedTerm].size
    assert_equal(
      { '@type': 'DefinedTerm', name: 'XMR', description: monero.description.join(' '),
        url: glossaries_url(anchor: 'XMR'), alternateName: ['Monero'] },
      json[:hasDefinedTerm].find { it[:name] == 'XMR' }
    )
  end

  test 'should give no alternate name to a glossary term without full title' do
    json = schema_dot_org_glossary(Glossary.load_from_yaml_file)

    node = json[:hasDefinedTerm].find { it[:name] == 'Node' }

    assert_not node.key?(:alternateName)
  end

  private

  # Set by `ApplicationController` in the views. Forced to true for
  # the test.
  def comments_enabled?
    true
  end

  # @param ratings [Array<Integer>] ratings of the available comments
  # @param flagged_rating [Integer, nil] rating of a flagged comment
  # @return [MerchantDecorator]
  def merchant_with_comments(ratings:, flagged_rating: nil)
    merchant = FactoryBot.create(:merchant)
    ratings.each { FactoryBot.create(:comment, commentable: merchant, rating: it) }
    FactoryBot.create(:comment, :flagged, commentable: merchant, rating: flagged_rating) if flagged_rating

    merchant.decorate
  end
end
