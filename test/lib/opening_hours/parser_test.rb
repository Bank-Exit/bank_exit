require 'test_helper'

module OpeningHours
  class ParserTest < ActiveSupport::TestCase
    test 'should parse the ranges of days and of hours of each rule' do
      rules = Parser.call('Mo-We,Fr 10:00-12:00, 14:00-18:00; Sa 09:00-12:00')

      assert_equal [[%w[Mo We], %w[Fr]], [%w[Sa]]], rules.map(&:days)
      assert_equal [[%w[10:00 12:00], %w[14:00 18:00]], [%w[09:00 12:00]]], rules.map(&:hours)
      assert_equal [true, true], rules.map(&:supported?)
      assert_equal [false, false], rules.map(&:closed?)
    end

    ['Su off', 'Su closed'].each do |opening_hours|
      test "should parse the closed day of #{opening_hours.inspect}" do
        rule = Parser.call(opening_hours).first

        assert_equal [%w[Su]], rule.days
        assert_empty rule.hours
        assert_predicate rule, :closed?
      end
    end

    test 'should ignore the public holidays' do
      assert_equal [[%w[Mo Fr]]], Parser.call('PH,Mo-Fr 10:00-14:00; PH off').map(&:days)
    end

    test 'should ignore a leading public holidays closure' do
      assert_equal [[%w[Mo Fr]]], Parser.call('PH off; Mo-Fr 09:00-18:00').map(&:days)
    end

    test 'should parse the hours without a known end' do
      rules = Parser.call('Tu-Fr 11:00+; Sa 10:00-12:00, 14:00+')

      assert_equal [[%w[Tu Fr]], [%w[Sa]]], rules.map(&:days)
      assert_equal [[%w[11:00]], [%w[10:00 12:00], %w[14:00]]], rules.map(&:hours)
      assert_equal [false, false], rules.map(&:closed?)
    end

    test 'should split an additional rule after hours without a known end' do
      rules = Parser.call('Mo-Fr 10:00+, Sa 14:00-16:00')

      assert_equal [[%w[Mo Fr]], [%w[Sa]]], rules.map(&:days)
      assert_equal [false, true], rules.map(&:additional)
    end

    ['24/7', '"by appointment"', 'Mo-Fr', 'Mo-Fr 10:00-12:00+', 'Foo 10:00-12:00'].each do |opening_hours|
      test "should keep the unsupported #{opening_hours.inspect} as is" do
        rule = Parser.call(opening_hours).first

        assert_equal opening_hours, rule.raw
        assert_not_predicate rule, :supported?
        assert_not_predicate rule, :closed?
      end
    end

    [nil, ''].each do |opening_hours|
      test "should parse no rule from #{opening_hours.inspect}" do
        assert_empty Parser.call(opening_hours)
      end
    end

    test 'should split the additional rules after a comma' do
      rules = Parser.call('Mo-Fr 09:00-12:00, Sa 14:00-16:00; Su off')

      assert_equal [[%w[Mo Fr]], [%w[Sa]], [%w[Su]]], rules.map(&:days)
      assert_equal [[%w[09:00 12:00]], [%w[14:00 16:00]], []], rules.map(&:hours)
      assert_equal [false, true, false], rules.map(&:additional)
    end

    test 'should split an additional rule after a closed one' do
      rules = Parser.call('Su off, Sa 14:00-16:00')

      assert_equal [[%w[Su]], [%w[Sa]]], rules.map(&:days)
    end

    test 'should keep the commas between days and between hours' do
      rules = Parser.call('Mo,Th 10:00-12:00, 14:00-18:00')

      assert_equal [[%w[Mo], %w[Th]]], rules.map(&:days)
      assert_equal [[%w[10:00 12:00], %w[14:00 18:00]]], rules.map(&:hours)
    end

    test 'should parse a comment instead of the hours' do
      rules = Parser.call('Mo-Fr 09:00-12:00, Sa "by appointment"; Su off')

      assert_equal [[%w[Mo Fr]], [%w[Sa]], [%w[Su]]], rules.map(&:days)
      assert_equal [nil, 'by appointment', nil], rules.map(&:comment)
      assert_equal [false, false, true], rules.map(&:closed?)
    end

    test 'should split an additional rule after a comment' do
      rules = Parser.call('Sa "by appointment", Mo-Fr 09:00-12:00')

      assert_equal [[%w[Sa]], [%w[Mo Fr]]], rules.map(&:days)
    end

    test 'should ignore the public holidays after a comma' do
      rules = Parser.call('Mo-Fr 09:00-18:00, PH off')

      assert_equal [[%w[Mo Fr]]], rules.map(&:days)
    end
  end
end
