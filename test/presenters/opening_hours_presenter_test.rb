require 'test_helper'

class OpeningHoursPresenterTest < ActiveSupport::TestCase
  test 'should translate the days of a rule by appointment' do
    schedule = I18n.with_locale(:fr) do
      OpeningHoursPresenter.new('Mo-Fr 09:00-12:00, Sa "by appointment"').schedule
    end

    assert_equal [['Lundi – vendredi', ['09:00 – 12:00']], ['Samedi', ['Sur rendez-vous']]], schedule
  end

  test 'should translate a rule by appointment whatever its case' do
    schedule = I18n.with_locale(:en) { OpeningHoursPresenter.new('Sa "By Appointment"').schedule }

    assert_equal [['Saturday', ['By appointment']]], schedule
  end

  test 'should display an unknown comment as is' do
    schedule = I18n.with_locale(:en) { OpeningHoursPresenter.new('Sa "call before"').schedule }

    assert_equal [['Saturday', ['call before']]], schedule
  end
end
