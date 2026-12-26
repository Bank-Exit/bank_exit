require 'test_helper'

# The first page of a run also loads the JavaScript modules.
Capybara.default_max_wait_time = 5

# TODO: Remove with the first release of Capybara after 3.40.0, already fixed on
# its main branch: https://github.com/teamcapybara/capybara/issues/2865
#
# After each test, Capybara clears the cookies and the local storage of the `*`
# origin, which Chrome rejects since its version 158: every test would fail with
# "* is not a valid URL". The origin of the test server is cleared instead.
#
# Preferred to an unreleased version of Capybara, to an old version of Chrome,
# to install on each computer and on the CI, and to another driver (Cuprite).
module ChromeStorageReset
  private

  def execute_cdp(command, params = {})
    params = params.merge(origin: Capybara.current_session.server.base_url) if params[:origin] == '*'

    super
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageReset)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include WebMockTestHelper

  # Elements whose Stimulus controllers are not all connected.
  PENDING_CONTROLLERS_SCRIPT = <<~JS.freeze
    [...document.querySelectorAll("[data-controller]")]
      .flatMap((element) =>
        element.dataset.controller
          .split(/\\s+/)
          .filter(Boolean)
          .filter((name) =>
            !window.Stimulus?.getControllerForElementAndIdentifier(element, name)
          )
      )
  JS

  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1000] do |options|
    # The maps are tested without their tiles.
    options.add_argument('--host-resolver-rules=MAP tile.openstreetmap.org ~NOTFOUND')
  end

  setup :stub_github_tags

  private

  # The controllers are lazy loaded: a key pressed before they are connected
  # would be lost.
  def visit_with_stimulus(path)
    visit path

    page.document.synchronize do
      pending = page.evaluate_script(PENDING_CONTROLLERS_SCRIPT).uniq
      next if pending.empty?

      raise Capybara::ExpectationNotMet, "Stimulus controllers not connected: #{pending.join(', ')}"
    end
  end

  # @example
  #   press 't'
  #   press %i[control right]
  def press(keys)
    find('body').send_keys(keys)
  end
end
