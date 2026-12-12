require 'test_helper'

class BlogTest < ActiveSupport::TestCase
  test 'should illustrate every post with its own banner and logo' do
    blogs = Blog.all

    blogs.each do |blog|
      assert_predicate blog, :illustration?, blog.identifier
      assert_equal "blogs/#{blog.identifier}/logo.jpg", blog.logo
      assert_equal "blogs/#{blog.identifier}/banner.jpg", blog.share_image
    end
  end
end
