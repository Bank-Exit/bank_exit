require 'test_helper'

module Admin
  class EcosystemItemsTest < ActionDispatch::IntegrationTest
    ALLOWED_ROLES = %i[super_admin admin].freeze

    setup do
      @ecosystem_item = FactoryBot.create(:ecosystem_item)
    end

    test 'should not create an invalid ecosystem item' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { EcosystemItem.count }) do
        post '/admin/ecosystem_items',
             params: { ecosystem_item: FactoryBot.attributes_for(:ecosystem_item, name_en: '') }
      end

      assert_response :unprocessable_content
    end

    test 'should not create an ecosystem item with an unsafe URL' do
      sign_in_with_role(:super_admin)

      assert_no_difference(-> { EcosystemItem.count }) do
        post '/admin/ecosystem_items',
             params: { ecosystem_item: FactoryBot.attributes_for(:ecosystem_item, url: 'javascript:alert(1)') }
      end

      assert_response :unprocessable_content
    end

    test 'should list and edit the details of a disabled ecosystem item' do
      @ecosystem_item.update!(enabled: false, url: 'https://example.com',
                              picture: Rack::Test::UploadedFile.new(file_fixture('1x1.png'), 'image/png'))
      sign_in_with_role(:super_admin)

      get '/en/admin/ecosystem_items'

      assert_select 'a[href="https://example.com"]'
      assert_select '.status-error'
      assert_select 'tbody img[alt="Picture"]'

      get "/en/admin/ecosystem_items/#{@ecosystem_item.id}/edit"

      assert_select 'img[alt="Picture"]'
    end

    ALLOWED_ROLES.each do |role|
      test "should list the ecosystem items to a #{role}" do
        FactoryBot.create_list(:ecosystem_item, 2)
        sign_in_with_role(role)

        get '/admin/ecosystem_items'

        assert_response :ok
      end

      test "should display the new ecosystem item form to a #{role}" do
        sign_in_with_role(role)

        get '/admin/ecosystem_items/new'

        assert_response :ok
      end

      test "should let a #{role} create an ecosystem item" do
        sign_in_with_role(role)

        assert_difference(-> { EcosystemItem.count }, 1) do
          post '/admin/ecosystem_items', params: { ecosystem_item: FactoryBot.attributes_for(:ecosystem_item) }
        end

        assert_redirected_to admin_ecosystem_items_path
        assert_equal I18n.t('admin.ecosystem_items.create.notice'), flash[:notice]
      end

      test "should display the form of an ecosystem item to a #{role}" do
        sign_in_with_role(role)

        get "/admin/ecosystem_items/#{@ecosystem_item.id}/edit"

        assert_response :ok
      end

      test "should let a #{role} update an ecosystem item" do
        sign_in_with_role(role)

        patch "/admin/ecosystem_items/#{@ecosystem_item.id}", params: { ecosystem_item: { name_en: 'Name updated' } }

        assert_redirected_to admin_ecosystem_items_path
        assert_equal I18n.t('admin.ecosystem_items.update.notice'), flash[:notice]
      end

      test "should let a #{role} delete an ecosystem item" do
        sign_in_with_role(role)

        assert_difference(-> { EcosystemItem.count }, -1) { delete "/admin/ecosystem_items/#{@ecosystem_item.id}" }

        assert_redirected_to admin_ecosystem_items_path
        assert_equal I18n.t('admin.ecosystem_items.destroy.notice'), flash[:notice]
      end
    end

    test_access_restricted_to ALLOWED_ROLES, 'list the ecosystem items' do
      get '/admin/ecosystem_items'
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the new ecosystem item form' do
      get '/admin/ecosystem_items/new'
    end

    test_access_restricted_to ALLOWED_ROLES, 'create an ecosystem item' do
      post '/admin/ecosystem_items', params: { ecosystem_item: FactoryBot.attributes_for(:ecosystem_item) }
    end

    test_access_restricted_to ALLOWED_ROLES, 'display the form of an ecosystem item' do
      get "/admin/ecosystem_items/#{@ecosystem_item.id}/edit"
    end

    test_access_restricted_to ALLOWED_ROLES, 'update an ecosystem item' do
      patch "/admin/ecosystem_items/#{@ecosystem_item.id}", params: { ecosystem_item: { name_en: 'Name updated' } }
    end

    test_access_restricted_to ALLOWED_ROLES, 'delete an ecosystem item' do
      delete "/admin/ecosystem_items/#{@ecosystem_item.id}"
    end
  end
end
