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

    test "should refuse the submissions of #{path} beyond the limit" do
      assert_no_enqueued_emails { post_submission(path, params, count: SpamTrap::RATE_LIMIT + 1) }

      assert_response :too_many_requests
      assert_includes response.body, 'Too Many Requests'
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
