require 'test_helper'

class OpeningHoursParserTest < ActiveSupport::TestCase
  test 'should split the additional rules after a comma' do
    rules = OpeningHoursParser.call('Mo-Fr 09:00-12:00, Sa 14:00-16:00; Su off')

    assert_equal [[%w[Mo Fr]], [%w[Sa]], [%w[Su]]], rules.map(&:days)
    assert_equal [[%w[09:00 12:00]], [%w[14:00 16:00]], []], rules.map(&:hours)
    assert_equal [false, true, false], rules.map(&:additional)
  end

  test 'should split an additional rule after a closed one' do
    rules = OpeningHoursParser.call('Su off, Sa 14:00-16:00')

    assert_equal [[%w[Su]], [%w[Sa]]], rules.map(&:days)
  end

  test 'should keep the commas between days and between hours' do
    rules = OpeningHoursParser.call('Mo,Th 10:00-12:00, 14:00-18:00')

    assert_equal [[%w[Mo], %w[Th]]], rules.map(&:days)
    assert_equal [[%w[10:00 12:00], %w[14:00 18:00]]], rules.map(&:hours)
  end

  test 'should parse a comment instead of the hours' do
    rules = OpeningHoursParser.call('Mo-Fr 09:00-12:00, Sa "by appointment"; Su off')

    assert_equal [[%w[Mo Fr]], [%w[Sa]], [%w[Su]]], rules.map(&:days)
    assert_equal [nil, 'by appointment', nil], rules.map(&:comment)
    assert_equal [false, false, true], rules.map(&:closed?)
  end

  test 'should split an additional rule after a comment' do
    rules = OpeningHoursParser.call('Sa "by appointment", Mo-Fr 09:00-12:00')

    assert_equal [[%w[Sa]], [%w[Mo Fr]]], rules.map(&:days)
  end

  test 'should ignore the public holidays after a comma' do
    rules = OpeningHoursParser.call('Mo-Fr 09:00-18:00, PH off')

    assert_equal [[%w[Mo Fr]]], rules.map(&:days)
  end
end
