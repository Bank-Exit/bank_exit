require 'test_helper'

module Admin
  # Back-office lists without any record.
  class EmptyListsTest < ActionDispatch::IntegrationTest
    %w[announcements api_tokens comments directories ecosystem_items merchant_syncs merchants].each do |list|
      test "should tell that there are no #{list} to list" do
        sign_in_with_role(:super_admin)

        get polymorphic_path([:admin, list.to_sym], locale: :en)

        assert_select 'tbody td[colspan="100%"]', text: I18n.t("admin.#{list}.#{list}.empty_results")
      end
    end
  end
end
