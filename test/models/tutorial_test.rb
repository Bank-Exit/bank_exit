require 'test_helper'

class TutorialTest < ActiveSupport::TestCase
  test 'should illustrate every tutorial with its own banner and logo' do
    tutorials = Tutorial.all

    tutorials.each do |tutorial|
      assert_predicate tutorial, :illustration?, tutorial.identifier
      assert_equal "tutorials/#{tutorial.identifier}/logo.jpg", tutorial.logo
      assert_equal "tutorials/#{tutorial.identifier}/banner.jpg", tutorial.share_image
    end
  end

  test 'should fall back on the logo of the application without illustration' do
    tutorial = Tutorial.new(identifier: 'without-illustration')

    assert_not_predicate tutorial, :illustration?
    assert_equal 'tutorials/without-illustration/logo.png', tutorial.logo
    assert_equal 'tutorials/without-illustration/logo.png', tutorial.share_image
    assert_not_predicate tutorial, :share_image?
  end
end
