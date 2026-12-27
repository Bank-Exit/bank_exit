# Loads the merchant or the directory whose comments are handled, from the
# nested route.
module Commentable
  extend ActiveSupport::Concern

  included do
    before_action :set_commentable
  end

  private

  def set_commentable
    @commentable = find_commentable
  end

  # @raise [ActiveRecord::RecordNotFound]
  def find_commentable
    if params.key?(:merchant_id)
      Merchant.available.find_by_param!(params.expect(:merchant_id))
    else
      Directory.enabled.find(params.expect(:directory_id))
    end
  end
end
