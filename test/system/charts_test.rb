require 'application_system_test_case'

class ChartsTest < ApplicationSystemTestCase
  test 'should give a single sparkline point a hover area' do
    FactoryBot.create(:merchant)

    visit '/en/stats'

    width = page.evaluate_script(<<~JS)
      (() => {
        const list = document.querySelector(".chart-sparkline ol");
        const point = list.querySelector("li");
        list.replaceChildren(point);
        list.style.setProperty("--size", 1);

        return parseFloat(getComputedStyle(point, "::before").width);
      })()
    JS

    assert_operator width, :>, 0
  end
end
