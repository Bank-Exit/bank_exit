require 'test_helper'

class QuestionsTest < ActionDispatch::IntegrationTest
  test 'should display the results of a combination not handled yet' do
    get_results service: 'foobar'

    assert_response :ok
  end

  test 'should redirect to the home page without questions params' do
    get '/en/questions/results'

    assert_redirected_to root_en_path
  end

  {
    'accounting' => 'accounting',
    'messaging' => 'session-messaging',
    'social_network' => 'nostr-social-network',
    'buy_no_kyc' => 'bitcoin-nokyc',
    'buy_btc' => 'bitcoin-nokyc',
    'buy_xmr' => 'monero-nokyc',
    'kitty' => 'funding-monero',
    'debank' => 'crash-course',
    'node' => 'monero-node-easymonerod',
    'anonymous' => 'cakewallet-monero'
  }.each do |service, tutorial|
    test "should redirect the #{service} service to the #{tutorial} tutorial" do
      get_results service: service

      assert_redirected_to tutorial_en_path(tutorial)
    end
  end

  test 'should redirect to the home page when the level is missing' do
    get '/en/questions/results', params: { questions: { profile: 'company', service: 'debank' } }

    assert_redirected_to root_en_path
  end

  beginner_services = %w[debank privacy anonymous inflation messaging social_network help accounting]
  {
    fake: [],
    zero_knowledge: beginner_services,
    beginner: beginner_services,
    intermediate: %w[buy_btc buy_xmr convert spend kitty accounting],
    expert: %w[buy_no_kyc node tor_ipfs],
    nil => []
  }.each do |level, expected_services|
    test "should fetch the services of the #{level.inspect} level" do
      post '/en/questions/fetch_services', params: { questions: { profile: 'company', level: level }.compact },
                                           as: :turbo_stream

      values = css_select('select[name="questions[service]"] option').pluck('value').compact_blank

      assert_response :ok
      assert_equal expected_services, values
      assert_select 'select[name="questions[service]"][disabled]', count: expected_services.empty? ? 1 : 0
    end
  end

  test 'should fetch the levels of a profile' do
    post '/en/questions/fetch_levels', params: { questions: { profile: :company } }, as: :turbo_stream

    values = css_select('select[name="questions[level]"] option').pluck('value').compact_blank

    assert_response :ok
    assert_equal %w[zero_knowledge beginner intermediate expert], values
  end

  %w[fetch_levels fetch_services].each do |action|
    test "should redirect the HTML #{action} to the home page" do
      post "/en/questions/#{action}", params: { questions: { profile: :company, level: :beginner } }

      assert_redirected_to root_en_path
    end
  end

  private

  def get_results(service:)
    get '/en/questions/results',
        params: { questions: { profile: 'company', level: 'intermediate', service: service } }
  end
end
