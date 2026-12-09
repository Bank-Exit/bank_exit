require 'test_helper'

class WeblinkTest < ActiveSupport::TestCase
  test 'should require a valid URL' do
    assert_matches validate_presence_of(:url), Weblink.new
    assert_matches allow_values('https://foobar.com', 'http://foobar.com', 'foobar.com', 'foobar.com/index.html')
      .for(:url), Weblink.new
    assert_not_matches allow_values(nil, 'foobar', 'foobar@test.com').for(:url), Weblink.new
  end
end
