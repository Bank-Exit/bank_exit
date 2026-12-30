require 'application_system_test_case'

module Admin
  class ConfirmationTest < ApplicationSystemTestCase
    # Enqueues the synchronization of the merchants without running it.
    include ActiveJob::TestHelper

    test 'should only run a destructive action once confirmed, even after another confirmation' do
      kept_sync = FactoryBot.create(:merchant_sync, :success)
      destroyed_sync = FactoryBot.create(:merchant_sync, :success)

      log_in_as FactoryBot.create(:user, :super_admin)
      visit_with_stimulus '/en/admin/merchant_syncs'

      # Answered by a Turbo Stream: the page keeps the same dialog.
      dom_click(find_button('Refresh'))
      answer_confirmation 'confirm'

      assert_text 'The merchant list is currently being refreshed'

      ask_to_destroy kept_sync

      # Synthetic key events do not trigger the native dialog cancellation.
      dialog = find('#turbo-confirm[open]')
      page.execute_script('arguments[0].close("cancel")', dialog)

      assert_no_selector '#turbo-confirm[open]'

      ask_to_destroy kept_sync
      answer_confirmation 'cancel'

      ask_to_destroy destroyed_sync
      answer_confirmation 'confirm'

      assert_no_selector "#merchant_sync_#{destroyed_sync.id}"
      assert_equal [kept_sync], MerchantSync.where(id: [kept_sync, destroyed_sync])
    end

    private

    def log_in_as(user)
      visit '/en/session/new'

      fill_in 'session[email_address]', with: user.email_address
      fill_in 'session[password]', with: user.password
      find_field('session[password]').send_keys :enter

      assert_current_path '/en/admin'
    end

    def ask_to_destroy(merchant_sync)
      within "#merchant_sync_#{merchant_sync.id}" do
        dom_click(find('button[popovertarget]'))
        dom_click(find_link('Destroy'))
      end
    end

    def answer_confirmation(value)
      dom_click(find("#turbo-confirm button[value='#{value}']"))

      assert_no_selector '#turbo-confirm[open]'
    end

    # WebDriver's trusted input is dropped by the CI runner on this page.
    def dom_click(element)
      page.execute_script('arguments[0].click()', element)
    end
  end
end
