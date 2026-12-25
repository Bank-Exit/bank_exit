require 'test_helper'

module Merchants
  class CheckAndReportRemovedOnOSMTest < ActiveSupport::TestCase
    FOOTER = <<~MARKDOWN.chomp.freeze
      ---

      *Note: this issue has been automatically updated from bank-exit website using the Github API.*
    MARKDOWN

    setup do
      freeze_time
      @merchant = FactoryBot.create(:merchant, monero: true, name: 'Monero merchant', identifier: '111111',
                                               country: 'FR')
    end

    test 'should report that no merchant is disabled when all of them are on OpenStreetMap' do
      issue = stub_github_issue("There are no Monero/June merchants disabled for now 🎉\n\n#{FOOTER}\n")

      CheckAndReportRemovedOnOSM.call(['node/111111', 'node/3456789'])

      assert_requested issue
      assert_predicate @merchant.reload, :available?
    end

    test 'should report and disable the Monero and June merchants removed from OpenStreetMap' do
      FactoryBot.create(:merchant, june: true, name: 'June merchant', identifier: '222222', country: 'FR')
      FactoryBot.create(:merchant, bitcoin: true, name: 'Bitcoin merchant', identifier: '333333', country: 'FR')
      issue = stub_github_issue(<<~MARKDOWN)
        **2** Monero and/or June merchants seems to have been removed on OpenStreetMap but are still present in Bank-Exit.org website.
        Please check the relevance of the information below:

        - [ ] **Monero merchant** [#111111] 🇫🇷 France
          - Date: #{I18n.l(Time.current)}
          - Coins: Monero
          - [On Bank-Exit](http://example.test/en/merchants/111111-monero-merchant?debug=true)
          - [On OpenStreetMap](https://www.openstreetmap.org/node/111111)

        - [ ] **June merchant** [#222222] 🇫🇷 France
          - Date: #{I18n.l(Time.current)}
          - Coins: June
          - [On Bank-Exit](http://example.test/en/merchants/222222-june-merchant?debug=true)
          - [On OpenStreetMap](https://www.openstreetmap.org/node/222222)


        #{FOOTER}
      MARKDOWN

      CheckAndReportRemovedOnOSM.call(%w[node/123 node/456 node/789])

      assert_requested issue
      assert_not_predicate @merchant.reload, :available?
    end

    test 'should not disable a large part of the merchants at once' do
      stub_const(CheckAndReportRemovedOnOSM, :ACCEPTED_REMOVALS, 0) do
        assert_raises(CheckAndReportRemovedOnOSM::TooManyRemovals) { CheckAndReportRemovedOnOSM.call(['node/123']) }
      end

      assert_predicate @merchant.reload, :available?
      assert_not_requested :patch, /api.github.com/
    end

    test 'should raise the error of the Github API' do
      stub_request(:patch, /api.github.com/).to_return_json(status: 422, body: { message: 'Validation Failed' })

      error = assert_raises(GithubAPI::Error) { CheckAndReportRemovedOnOSM.call(['node/111111']) }

      assert_equal 'Github API error: Validation Failed', error.message
    end

    private

    def stub_github_issue(body)
      stub_request(:patch, /api.github.com/).with(body: { body: body }.to_json).to_return_json(status: 200)
    end
  end
end
