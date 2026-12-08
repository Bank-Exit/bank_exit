require 'openapi_first'

OpenapiFirst::Test.setup do |test|
  test.register Rails.root.join('swagger/v1/swagger.yaml').to_s

  # The report is built in an `at_exit` block, which runs before the Minitest one
  test.report_coverage = false
end

# Contract tests: `assert_api_conform` checks the last request and its response
# against the OpenAPI description, which is written by hand.
module APITestHelper
  extend ActiveSupport::Concern

  included do
    include OpenapiFirst::Test::Methods
  end

  private

  def api_get(path, token: FactoryBot.create(:api_token, :live), **params)
    headers = token ? { 'Authorization' => "Bearer #{token.token}" } : {}

    get path, params: params, headers: headers
  end

  def json
    response.parsed_body
  end

  def assert_api_unauthorized(path)
    api_get path, token: nil

    assert_api_conform status: 401
    assert_equal 'Bearer realm="Bank-Exit", error="invalid_token"', response.headers['WWW-Authenticate']
    assert_api_error status: 401, title: 'Unauthorized',
                     detail: I18n.t('exceptions.authenticable_errors.unauthorized_token')
  end

  def assert_api_forbidden(path)
    token = FactoryBot.create(:api_token, :expired)
    api_get path, token: token

    assert_api_conform status: 403
    assert_equal 'Bearer realm="Bank-Exit", error="disabled_or_expired_token"', response.headers['WWW-Authenticate']
    assert_equal 0, token.reload.requests_count
    assert_api_error status: 403, title: 'Forbidden',
                     detail: I18n.t('exceptions.authenticable_errors.forbidden_token')
  end

  def assert_api_error(**error)
    assert_equal [error.stringify_keys], json['errors']
  end
end
