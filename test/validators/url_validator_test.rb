require 'test_helper'

class UrlValidatorTest < ActiveSupport::TestCase
  # A model with a validated URL.
  class Website
    include ActiveModel::Model

    attr_accessor :url

    validates :url, url: true
  end

  test 'should accept an URL with or without scheme, or no URL' do
    assert_matches allow_values('http://example.com', 'https://example.com', 'example.com', '').for(:url),
                   Website.new
  end

  test 'should reject an invalid URL' do
    invalid_urls = allow_values('test@example.com', 'http://', 'http://localhost', 'just some text')

    assert_not_matches invalid_urls.for(:url).with_message(:invalid_url), Website.new
  end
end
