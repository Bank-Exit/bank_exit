require 'test_helper'

class TutorialTest < ActiveSupport::TestCase
  test 'should illustrate every tutorial with its own banner and logo' do
    tutorials = Tutorial.all

    tutorials.each do |tutorial|
      assert_predicate tutorial, :banner?, tutorial.identifier
      assert_equal "tutorials/#{tutorial.identifier}/logo.jpg", tutorial.logo
      assert_equal "tutorials/#{tutorial.identifier}/banner.jpg", tutorial.share_image
    end
  end

  test 'should fall back on the logo of the application without banner' do
    tutorial = Tutorial.new(identifier: 'without-banner')

    assert_not_predicate tutorial, :banner?
    assert_equal 'tutorials/without-banner/logo.png', tutorial.logo
    assert_equal 'tutorials/without-banner/logo.png', tutorial.share_image
    assert_not_predicate tutorial, :share_image?
  end
end
