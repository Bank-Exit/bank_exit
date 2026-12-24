require 'test_helper'

# See `SpamTrap.rate_limit_submissions`.
class PublicFormsRateLimitTest < ActionDispatch::IntegrationTest
  {
    '/en/directory' => { directory: { category: :food } },
    '/en/merchant_proposals' => { merchant_proposal: { name: 'Foo' } }
  }.each do |path, params|
    test "should accept the submissions of #{path} until the limit" do
      post_submission(path, params, count: SpamTrap::RATE_LIMIT)

      assert_not_equal 429, response.status
    end

    test "should refuse the submissions of #{path} beyond the limit and show the form again" do
      assert_no_enqueued_emails { post_submission(path, params, count: SpamTrap::RATE_LIMIT + 1) }

      assert_response :too_many_requests
      assert_select 'main [role="alert"]', text: /#{I18n.t('proposals.rate_limited', minutes: SpamTrap::SUBMISSIONS_PERIOD.in_minutes.to_i)}/
      assert_select 'main form [selected][value="food"], main form [value="Foo"]', count: 1
    end
  end

  test 'should not count the viewed pages as submissions' do
    counts = Hash.new(0)

    stub_method(Rails.cache, :increment, ->(_original, key, *) { counts[key] += 1 }) do
      SpamTrap::RATE_LIMIT.next.times { get '/en/merchant_proposals/new' }
      post '/en/merchant_proposals', params: { merchant_proposal: { name: 'Foo' } }
    end

    assert_response :unprocessable_content
  end

  private

  # The test cache store is a null store, so the count is stubbed.
  def post_submission(path, params, count:)
    stub_method(Rails.cache, :increment, ->(*) { count }) { post path, params: params }
  end
end
