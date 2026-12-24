require 'test_helper'

module Admin
  class PageHeadersTest < ActionDispatch::IntegrationTest
    setup do
      sign_in_with_role(:super_admin)
    end

    { merchants: 2, directories: 2, ecosystem_items: 2, users: 0 }.each do |list, images|
      test "should show a banner with #{images} images above the #{list}" do
        get polymorphic_path([:admin, list])

        assert_select 'main > header.bg-glow h1', count: 1
        # The light and the dark versions of the illustration.
        assert_select 'main > header img', count: images
      end
    end

    test 'should not show the banner above a form' do
      get new_admin_directory_path

      assert_select 'main > header h1', count: 1
      assert_select '.bg-glow', count: 0
    end
  end
end
