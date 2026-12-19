require 'test_helper'

class TypographyTest < ActiveSupport::TestCase
  test 'should bind the colon and the quotation marks to their words with a no-break space' do
    assert_equal "Titre\u00A0: «\u00A0Cash\u00A0»", Typography.bind_punctuation('Titre : « Cash »')
  end

  test 'should bind the semicolon, the exclamation and the question marks with a narrow no-break space' do
    assert_equal "Oui\u202F; non\u202F! Pourquoi\u202F?", Typography.bind_punctuation('Oui ; non ! Pourquoi ?')
  end

  test 'should bind the thousands of a number and its unit' do
    assert_equal "5\u202F136\u00A0€ par seconde, 3\u00A0%", Typography.bind_punctuation('5 136 € par seconde, 3 %')
  end

  test 'should keep the space between two numbers that are not thousands' do
    assert_equal 'Entre 2024 et 2025 12 fois', Typography.bind_punctuation('Entre 2024 et 2025 12 fois')
  end

  test 'should keep a text without space before its punctuation' do
    assert_equal 'Note: why? Yes!', Typography.bind_punctuation('Note: why? Yes!')
  end

  test 'should keep a nil text' do
    assert_nil Typography.bind_punctuation(nil)
  end
end
