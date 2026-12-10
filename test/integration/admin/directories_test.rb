require 'test_helper'

module Admin
  class DirectoriesTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin admin publisher].freeze

    setup do
      @directory = FactoryBot.create(:directory)
    end

    test 'should not create an invalid directory' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { Directory.count }) do
        post '/admin/directories', params: { directory: FactoryBot.attributes_for(:directory, name_en: '') }
      end

      assert_response :unprocessable_content
    end

    test 'should not update a directory with invalid attributes' do
      sign_in_with_role(:super_admin)

      patch "/admin/directories/#{@directory.id}", params: { directory: { name_en: '' } }

      assert_response :unprocessable_content
      assert_predicate @directory.reload.name_en, :present?
    end

    AdminAccessTestHelper::ROLES.each do |role|
      test "should list the directories to a #{role}" do
        sign_in_with_role(role)

        get '/admin/directories'

        assert_response :ok
      end
    end

    test_access_restricted_to AdminAccessTestHelper::ROLES, 'list the directories' do
      get '/admin/directories'
    end

    {
      'grocery' => ['Local grocery'],
      '' => ['Local grocery', 'Italian restaurant']
    }.each do |query, names|
      test "should search the directories with the query #{query.inspect}" do
        FactoryBot.create(:directory, name_en: 'Local grocery')
        FactoryBot.create(:directory, name_en: 'Italian restaurant')
        sign_in_with_role(:super_admin)

        get '/en/admin/directories', params: { query: query }

        text = response.parsed_body.text.squish

        names.each { assert_includes text, it }
        (['Local grocery', 'Italian restaurant'] - names).each { assert_not_includes text, it }
      end
    end

    ALLOWED_ROLES.each do |role|
      test "should display the new directory form to a #{role}" do
        sign_in_with_role(role)

        get '/admin/directories/new'

        assert_response :ok
      end

      test "should let a #{role} create a directory" do
        sign_in_with_role(role)

        assert_difference(-> { Directory.count }, 1) do
          post '/admin/directories', params: { directory: FactoryBot.attributes_for(:directory) }
        end

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.create.notice'), flash[:notice]
      end

      test "should display the form of a directory to a #{role}" do
        sign_in_with_role(role)

        get "/admin/directories/#{@directory.id}/edit"

        assert_response :ok
      end

      test "should let a #{role} update a directory" do
        sign_in_with_role(role)

        patch "/admin/directories/#{@directory.id}", params: { directory: { name_en: 'Name updated' } }

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.update.notice'), flash[:notice]
      end

      test "should let a #{role} delete a directory" do
        sign_in_with_role(role)

        assert_difference(-> { Directory.count }, -1) { delete "/admin/directories/#{@directory.id}" }

        assert_redirected_to admin_directories_path
        assert_equal I18n.t('admin.directories.destroy.notice'), flash[:notice]
      end

      test "should let a #{role} move a directory" do
        FactoryBot.create_list(:directory, 5)
        sign_in_with_role(role)

        update_position

        assert_response :ok
        assert_equal 5, @directory.reload.position
      end
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new directory form' do
      get '/admin/directories/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create a directory' do
      post '/admin/directories', params: { directory: FactoryBot.attributes_for(:directory) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of a directory' do
      get "/admin/directories/#{@directory.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update a directory' do
      patch "/admin/directories/#{@directory.id}", params: { directory: { name_en: 'Name updated' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete a directory' do
      delete "/admin/directories/#{@directory.id}"
    end

    test_access_restricted_to ALLOWED_ROLES, 'move a directory' do
      update_position
    end

    private

    def update_position
      patch "/admin/directories/#{@directory.id}/update_position", params: { directory: { position: 5 } },
                                                                   as: :turbo_stream
    end
  end
end
