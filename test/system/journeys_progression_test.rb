require 'application_system_test_case'

class JourneysProgressionTest < ApplicationSystemTestCase
  test 'should display the journeys as a visual progression' do
    visit '/fr/journey'

    assert_text 'Je suis un particulier'
    assert_text 'Je suis un professionnel'
    assert_text 'Je suis une association ou un créateur'
    assert_selector 'article li.step', count: 28
    assert_selector "a[href*='/fr/projects/map#trouver-un-commerce']"
  end
end
