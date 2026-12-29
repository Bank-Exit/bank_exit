require 'test_helper'

class JourneysTest < ActionDispatch::IntegrationTest
  test 'should link the French steps to the sections of the articles' do
    get '/fr/journey'

    assert_response :ok

    [
      '/fr/tutorials/cakewallet-monero',
      section_href('/fr/projects/map', 'trouver-un-commerce'),
      section_href('/fr/projects/map', 'vous-êtes-commerçant'),
      section_href('/fr/projects/grocery', 'passer-une-commande'),
      section_href('/fr/projects/grocery', 'ouvrir-sa-boutique'),
      section_href('/fr/projects/cryptobox', 'autocollant-ou-bannière-de-don'),
      section_href('/fr/tutorials/crash-course', 'créer-vos-portefeuilles'),
      '/fr/merchant_proposals/new'
    ].each do |href|
      assert_select "a[href*='#{href}']"
    end
  end

  test 'should link the French steps to the directory and the flyer' do
    get '/fr/journey'

    assert_response :ok

    assert_select "a[href='/fr/directory']"
    assert_select "a[href='/fr/projects/flyer']"
  end

  test 'should illustrate the coins of the merged payment path' do
    get '/fr/journey'

    assert_response :ok

    assert_select "a[href*='/fr/tutorials/monero-nokyc'] .badge-monero"
    assert_select "a[href*='/fr/tutorials/bitcoin-nokyc'] .badge-bitcoin"
  end

  test 'should link the English steps to the sections of the English templates' do
    get '/en/journey'

    assert_response :ok

    [
      section_href('/en/projects/map', 'finding-a-business'),
      section_href('/en/projects/map', 'if-you-run-a-business'),
      section_href('/en/projects/grocery', 'placing-an-order'),
      section_href('/en/projects/cryptobox', 'sticker-or-donation-banner'),
      section_href('/en/tutorials/crash-course', 'create-your-wallets')
    ].each do |href|
      assert_select "a[href*='#{href}']"
    end
  end

  private

  # The href of a link targeting the section of an article: Rails percent-
  # encodes the anchor of the URL.
  def section_href(path, anchor)
    "#{path}##{ERB::Util.url_encode(anchor)}"
  end
end
