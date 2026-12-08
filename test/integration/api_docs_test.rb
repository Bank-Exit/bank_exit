require 'test_helper'

class APIDocsTest < ActionDispatch::IntegrationTest
  test 'should show the documentation' do
    get '/api-docs'

    assert_response :ok
    assert_select '#api-docs[data-openapi-url="/api-docs/v1/swagger.yaml"]'
  end

  test 'should redirect the old Swagger UI URL' do
    get '/api-docs/index.html'

    assert_redirected_to '/api-docs'
  end

  test 'should serve the OpenAPI description' do
    get '/api-docs/v1/swagger.yaml'

    assert_response :ok
    assert_equal 'application/yaml', response.media_type
  end

  # These values are written by hand in the OpenAPI description

  test 'should document the supported parameter values' do
    parameters = openapi_components['parameters'].transform_values { it['schema'] }

    assert_same_values I18n.available_locales, parameters['locale']['enum']
    assert_same_values Setting::MERCHANTS_FILTER_COINS, parameters['coins']['items']['enum']
    assert_equal Pagy::OPTIONS[:limit], parameters['per']['default']
    assert_equal API::BaseController::MAX_PER_PAGE, parameters['per']['maximum']
  end

  test 'should document the supported locations' do
    schemas = openapi_components['schemas']

    assert_same_values I18n.t('continents').keys, schemas['continent_code']['enum']
    assert_same_values ISO3166::Country.all.map(&:alpha2), schemas['country_code']['enum']
    assert_same_values I18n.t('departments').keys, schemas['department_code']['enum']
    assert_same_values I18n.t('regions').keys, schemas['region_code']['enum']
  end

  private

  def openapi_components
    YAML.load_file(APIDocsController::OPENAPI_PATH)['components']
  end

  def assert_same_values(expected, actual)
    assert_equal expected.map(&:to_s).sort, actual.sort
  end
end
