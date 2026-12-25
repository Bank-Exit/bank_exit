require 'test_helper'

class MerchantProposalsTest < ActionDispatch::IntegrationTest
  MINIMAL_PROPOSAL = {
    name: 'Foobar', street: 'Foobar', postcode: 'Foobar', city: 'Foobar', country: 'Foobar', coins: ['bitcoin']
  }.freeze

  test 'should redirect the proposals without locale to the English ones' do
    get '/merchant_proposals'

    assert_redirected_to merchant_proposals_en_path
  end

  test 'should redirect the proposal form without locale to the English one' do
    get '/merchant_proposals/new'

    assert_redirected_to new_merchant_proposal_en_path
  end

  test 'should redirect the proposals to the proposal form' do
    get '/en/merchant_proposals'

    assert_redirected_to new_merchant_proposal_en_path
  end

  test 'should propose the merchant on GitHub and by email' do
    stub_request(:post, /api.github.com/).with(body: github_issue.to_json)

    assert_enqueued_mail(MerchantMailer, :send_new_merchant) { post_proposal(valid_proposal) }

    assert_redirected_to maps_path
    assert_equal I18n.t('merchant_proposals.create.notice'), flash[:notice]
  end

  test 'should propose the merchant by email when GitHub fails' do
    stub_request(:post, /api.github.com/).to_return_json(body: { message: 'Foobar error' }, status: 422)

    assert_enqueued_mail(MerchantMailer, :send_new_merchant) { post_proposal(valid_proposal) }

    assert_redirected_to maps_path
    assert_equal I18n.t('merchant_proposals.create.notice'), flash[:notice]
    assert_nil flash[:alert]
  end

  test 'should propose the merchant by email when GitHub does not answer' do
    stub_request(:post, /api.github.com/).to_timeout

    assert_enqueued_mail(MerchantMailer, :send_new_merchant) { post_proposal(valid_proposal) }

    assert_redirected_to maps_path
    assert_nil flash[:alert]
  end

  {
    'invalid' => { name: 'Foobar' },
    'of the other category without its name' => { **MINIMAL_PROPOSAL, category: 'other' },
    'with an invalid email' => { **MINIMAL_PROPOSAL, category: 'dentist', proposition_from: 'foobar' }
  }.each do |description, proposal|
    test "should not propose a merchant #{description}" do
      assert_no_enqueued_mail(MerchantMailer, :send_new_merchant) { post_proposal(proposal) }

      assert_response :unprocessable_content
      assert_nil flash[:alert]
      assert_nil flash[:notice]
    end
  end

  test 'should keep the choices of a rejected proposal' do
    post_proposal(coins: ['june'], ask_kyc: 'false', contact_signal: 'kept-contact')

    assert_response :unprocessable_content
    assert_select 'input[value="june"][checked]'
    assert_select 'input[value="monero"][checked]', count: 0
    assert_select 'select[name="merchant_proposal[ask_kyc]"] option[selected][value="false"]'
    assert_select 'details[open] input[value="kept-contact"]'
  end

  test 'should keep the contacts selected without value of a rejected proposal' do
    post_proposal(name: 'Foobar', contact_signal: '')

    assert_select 'details[open] button[value="signal"][aria-pressed="true"]'
    assert_select 'button[value="facebook"][aria-pressed="false"]'
    assert_select 'details.border-error [data-role="signal"] input.input-error:not([disabled])', count: 1
    assert_select '[data-role="facebook"] input[disabled]:not(.input-error)', count: 1
  end

  test 'should keep the title and show the missing coins of a rejected proposal' do
    post_proposal(name: 'Foobar')

    assert_select 'title', text: /#{I18n.t('merchant_proposals.new.title')}/
    assert_select 'fieldset .with-error', count: 1
  end

  test 'should let the identity verification unspecified by default' do
    get '/en/merchant_proposals/new'

    assert_select 'select[name="merchant_proposal[ask_kyc]"]' do
      assert_select 'option:first-child[value=""]', text: I18n.t('proposals.kyc.unknown')
      assert_select 'option[selected]', count: 0
    end
  end

  test 'should pretend to propose the merchant when the captcha is filled' do
    assert_no_enqueued_mail(MerchantMailer, :send_new_merchant) do
      post_proposal({ **MINIMAL_PROPOSAL, category: 'dentist', nickname: 'bot' })
    end

    assert_redirected_to maps_path
    assert_equal I18n.t('merchant_proposals.create.notice'), flash[:notice]
  end

  private

  def post_proposal(proposal)
    post '/en/merchant_proposals', params: { merchant_proposal: proposal }
  end

  def valid_proposal
    {
      name: 'Foobar',
      street: '1 Foobar street',
      postcode: '1234',
      city: 'Paris',
      country: 'FR',
      category: 'toys',
      description: "Foo.\nBar.\nBaz.",
      coins: %w[bitcoin monero],
      contact_odysee: 'https://www.odysee.com/foobar'
    }
  end

  def github_issue
    {
      title: 'Proposal for a new merchant: `Foobar`',
      body: <<~MARKDOWN,
        A new proposition for a merchant has been submitted. Please take a look and add it to OpenStreetMap if relevant:

        ```
        name=Foobar
        category=Toy
        description=Foo. Bar. Baz.
        addr:street=1 Foobar street
        addr:postcode=1234
        addr:city=Paris
        addr:country=FR
        payment:onchain=yes
        currency:XBT=yes
        currency:XMR=yes
        contact:odysee=https://www.odysee.com/foobar
        source=<insert Github issue URL here>
        ```

        > [!NOTE]
        > - Country: `🇫🇷 France`
        > - Latitude: `--`
        > - Longitude: `--`

        > [!WARNING]
        > Merchants added to OpenStreetMap must comply with OSM mapping rules and best practices:
        >
        > - https://wiki.openstreetmap.org/wiki/Key:shop
        > - https://wiki.openstreetmap.org/wiki/Good_practice
        > - https://gitea.btcmap.org/teambtcmap/btcmap-general/wiki/Tagging-Merchants
        >
        > Online-only businesses must **not** be added to OSM. A merchant must have a real, verifiable physical location.
        >
        > If the business operates exclusively online and does not have a verifiable physical location, it should instead be proposed for inclusion in the Bank-Exit directory.
        >
        > The submitted category should also be reviewed and refined, as overly generic categories reduce data quality and usability.

        ---

        *Note: this issue has been automatically opened from bank-exit website using the Github API.*
      MARKDOWN
      labels: %w[merchant proposal english]
    }
  end
end
