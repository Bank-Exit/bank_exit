require 'application_system_test_case'

class InvokerCommandsTest < ApplicationSystemTestCase
  setup do
    # Chrome keeps its native activation after the IDL attributes are deleted.
    # Prevent that default action without stopping propagation, so that only
    # the fallback can open the modal.
    @script = browser.execute_cdp(
      'Page.addScriptToEvaluateOnNewDocument',
      source: <<~JS
        delete HTMLButtonElement.prototype.command;
        delete HTMLButtonElement.prototype.commandForElement;
        document.addEventListener("click", (event) => event.preventDefault(), true);
      JS
    )
  end

  teardown do
    browser.execute_cdp(
      'Page.removeScriptToEvaluateOnNewDocument',
      identifier: @script.fetch('identifier')
    )
  end

  test 'should open a modal when Invoker Commands is not supported' do
    visit_with_stimulus '/en'

    assert_nil evaluate_script('HTMLButtonElement.prototype.command')
    assert_nil evaluate_script('HTMLButtonElement.prototype.commandForElement')

    find('button[commandfor="modal_about"]').click

    assert_selector '#modal_about[open]'
  end

  private

  def browser
    page.driver.browser
  end
end
