require 'application_system_test_case'

class DirectoriesAroundMeTest < ApplicationSystemTestCase
  setup do
    paris_directory = FactoryBot.create(:directory, name_en: 'Paris shop')
    FactoryBot.create(:delivery_zone, :department_75, deliverable: paris_directory)

    tokyo_directory = FactoryBot.create(:directory, name_en: 'Tokyo shop')
    FactoryBot.create(:delivery_zone, :country_japan, deliverable: tokyo_directory)
  end

  teardown do
    browser.execute_cdp('Emulation.clearGeolocationOverride')
    browser.execute_cdp('Browser.resetPermissions')
  end

  test 'should filter the directories around the visitor without their position in the URL' do
    allow_geolocation('granted')
    browser.execute_cdp('Emulation.setGeolocationOverride', latitude: 48.85678, longitude: 2.35217, accuracy: 10)

    visit_directories
    around_me_checkbox.click

    assert_no_text 'Tokyo shop'
    assert_text 'Paris shop'
    assert_includes current_url, 'around_me=1'
    assert_no_match(/48\.8|2\.35/, current_url)
  end

  test 'should show an error and every directory when the position is refused' do
    allow_geolocation('denied')

    visit_directories
    around_me_checkbox.click

    assert_text 'Your location could not be found.'
    assert_text 'Tokyo shop'
    assert_not around_me_checkbox.checked?
    assert_not_includes current_url, 'around_me'
  end

  private

  def allow_geolocation(setting)
    browser.execute_cdp('Browser.setPermission', permission: { name: 'geolocation' }, setting: setting)
  end

  # On desktop, the CSS shows the filters in a closed `<details>`, whose
  # content is always hidden for Selenium.
  def visit_directories
    visit_with_stimulus '/en/directory'
    execute_script('document.querySelector("aside details").open = true')
  end

  def around_me_checkbox
    find('[data-directories-target="aroundMe"]')
  end

  def browser
    page.driver.browser
  end
end
