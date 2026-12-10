require 'test_helper'

class JSONHighlighterTest < ActiveSupport::TestCase
  # Input => highlighted [type, value] pairs
  {
    'keys and strings' => [
      { 'name' => 'Alice' },
      [['key', '"name"'], ['string', '"Alice"']]
    ],
    'numbers and stringified numbers' => [
      { 'age' => 42, 'height' => '1.75' },
      [['number', '42'], ['number', '"1.75"']]
    ],
    'booleans and stringified booleans' => [
      { 'active' => true, 'subscribed' => 'false' },
      [['boolean', 'true'], ['boolean', '"false"']]
    ],
    'null and stringified null' => [
      { 'value' => nil, 'missing' => 'null' },
      [['null', 'null'], ['null', '"null"']]
    ],
    'dates' => [
      { 'date1' => '2025-11-03', 'date2' => '2025-11-03T12:34' },
      [['date', '"2025-11-03"'], ['date', '"2025-11-03T12:34"']]
    ],
    'the elements of an array' => [
      { 'list' => [1, 'two', true, nil] },
      [['number', '1'], ['string', '"two"'], ['boolean', 'true'], ['null', 'null']]
    ],
    'the keys and values of a nested hash' => [
      { 'user' => { 'name' => 'Bob', 'age' => 30 } },
      [['key', '"name"'], ['string', '"Bob"'], ['key', '"age"'], ['number', '30']]
    ],
    'the content of a JSON string' => [
      '{"foo": "bar", "num": 5}',
      [['key', '"foo"'], ['string', '"bar"'], ['key', '"num"'], ['number', '5']]
    ]
  }.each do |description, (input, highlights)|
    test "should highlight #{description}" do
      html = JSONHighlighter.new(input).colorize

      highlights.each do |type, value|
        assert_includes html, "<span class='json-#{type}'>#{value}</span>"
      end
    end
  end
end
