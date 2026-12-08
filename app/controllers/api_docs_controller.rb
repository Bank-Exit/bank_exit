class APIDocsController < ApplicationController
  OPENAPI_PATH = Rails.root.join('swagger/v1/swagger.yaml').freeze

  allow_unauthenticated_access

  layout false

  # @route GET /api-docs (api_docs)
  def show; end

  # @route GET /api-docs/v1/swagger.yaml (openapi_v1)
  def openapi
    send_file OPENAPI_PATH, type: 'application/yaml', disposition: :inline
  end
end
