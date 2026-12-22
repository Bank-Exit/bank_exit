require 'test_helper'

class OpeningHoursPresenterTest < ActiveSupport::TestCase
  {
    '"by appointment"' => {
      en: [['By appointment', []]],
      fr: [['Sur rendez-vous', []]]
    },
    'Mo-Fr 07:00-21:30; Sa-Su 09:00-22:00' => {
      en: [['Monday – friday', ['07:00 – 21:30']], ['Saturday – sunday', ['09:00 – 22:00']]],
      fr: [['Lundi – vendredi', ['07:00 – 21:30']], ['Samedi – dimanche', ['09:00 – 22:00']]]
    },
    'Tu 12:00-17:00' => {
      en: [['Tuesday', ['12:00 – 17:00']]],
      fr: [['Mardi', ['12:00 – 17:00']]]
    },
    'Th-Fr 00:00-01:00, 10:30-23:59; Sa 00:00-01:00' => {
      en: [['Thursday – friday', ['00:00 – 01:00', '10:30 – 23:59']], ['Saturday', ['00:00 – 01:00']]],
      fr: [['Jeudi – vendredi', ['00:00 – 01:00', '10:30 – 23:59']], ['Samedi', ['00:00 – 01:00']]]
    },
    'PH,Mo-Fr 10:00-14:00,15:00-19:00; PH off' => {
      en: [['Monday – friday', ['10:00 – 14:00', '15:00 – 19:00']]],
      fr: [['Lundi – vendredi', ['10:00 – 14:00', '15:00 – 19:00']]]
    },
    'Mo,Th 10:00-18:00; Su off' => {
      en: [['Monday, thursday', ['10:00 – 18:00']], ['Sunday', ['Closed']]],
      fr: [['Lundi, jeudi', ['10:00 – 18:00']], ['Dimanche', ['Fermé']]]
    },
    'Tu-Fr 11:00+; Sa 10:00-12:00, 14:00+' => {
      en: [['Tuesday – friday', ['From 11:00']], ['Saturday', ['10:00 – 12:00', 'From 14:00']]],
      fr: [['Mardi – vendredi', ['À partir de 11:00']], ['Samedi', ['10:00 – 12:00', 'À partir de 14:00']]]
    }
  }.each do |opening_hours, schedules|
    schedules.each do |locale, expected_schedule|
      test "should give the #{locale} schedule of #{opening_hours}" do
        assert_equal expected_schedule, schedule(opening_hours, locale: locale)
      end
    end
  end

  ['24/7', 'Mo-Fr', 'Mo-Fr 10:00-12:00+', 'Foo 10:00-12:00'].each do |opening_hours|
    test "should display the unsupported rule #{opening_hours} as is" do
      assert_equal [[opening_hours, []]], schedule(opening_hours)
    end
  end

  test 'should display only the unsupported rule as is' do
    assert_equal [['Monday', ['10:00 – 12:00']], ['Tu 10:00-12:00+', []]],
                 schedule('Mo 10:00-12:00; Tu 10:00-12:00+', locale: :en)
  end

  test 'should translate the days of a rule by appointment' do
    assert_equal [['Lundi – vendredi', ['09:00 – 12:00']], ['Samedi', ['Sur rendez-vous']]],
                 schedule('Mo-Fr 09:00-12:00, Sa "by appointment"', locale: :fr)
  end

  test 'should translate a rule by appointment whatever its case' do
    assert_equal [['Saturday', ['By appointment']]], schedule('Sa "By Appointment"', locale: :en)
  end

  test 'should display an unknown comment as is' do
    assert_equal [['Saturday', ['call before']]], schedule('Sa "call before"', locale: :en)
  end

  private

  def schedule(opening_hours, locale: I18n.locale)
    I18n.with_locale(locale) { OpeningHoursPresenter.new(opening_hours).schedule }
  end
end
