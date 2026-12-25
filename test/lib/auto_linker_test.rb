require 'test_helper'

class AutoLinkerTest < ActiveSupport::TestCase
  {
    'a text without URL' => [
      '<span class="json-string">"Bakery"</span>',
      '<span class="json-string">"Bakery"</span>'
    ],
    'a URL in an HTML text' => [
      '<span class="json-string">"https://example.com/a?b=1&amp;c=2"</span>',
      '<span class="json-string">"<a href="https://example.com/a?b=1&amp;c=2">https://example.com/a?b=1&amp;c=2</a>"</span>'
    ],
    'a www URL' => [
      'Visit www.example.com',
      'Visit <a href="http://www.example.com">www.example.com</a>'
    ],
    'URLs followed by a punctuation' => [
      'Visit https://example.com. Or (https://example.org), or https://en.wikipedia.org/wiki/Foo_(bar).',
      'Visit <a href="https://example.com">https://example.com</a>. ' \
      'Or (<a href="https://example.org">https://example.org</a>), ' \
      'or <a href="https://en.wikipedia.org/wiki/Foo_(bar)">https://en.wikipedia.org/wiki/Foo_(bar)</a>.'
    ],
    'URLs separated by a semicolon' => [
      '"https://example.com/;http://example.org;www.example.net"',
      '"<a href="https://example.com/">https://example.com/</a>;' \
      '<a href="http://example.org">http://example.org</a>;' \
      '<a href="http://www.example.net">www.example.net</a>"'
    ],
    'a URL containing a semicolon' => [
      'https://example.com/shop;lang=fr?page=1',
      '<a href="https://example.com/shop;lang=fr?page=1">https://example.com/shop;lang=fr?page=1</a>'
    ],
    'an email address' => [
      'Write to shop@example.com',
      'Write to <a href="mailto:shop@example.com">shop@example.com</a>'
    ],
    'an existing link' => [
      '<a href="https://example.com">https://example.com</a>',
      '<a href="https://example.com">https://example.com</a>'
    ],
    'HTML characters around the URL' => [
      '&lt;b&gt; https://example.com',
      '&lt;b&gt; <a href="https://example.com">https://example.com</a>'
    ],
    'unsafe HTML' => [
      '<script>alert(1)</script><b onclick="alert(1)">https://example.com</b>',
      'alert(1)<b><a href="https://example.com">https://example.com</a></b>'
    ]
  }.each do |description, (text, linked)|
    test "should link #{description}" do
      assert_equal linked, AutoLinker.call(text)
    end
  end

  test 'should return an empty text for a blank text' do
    assert_equal '', AutoLinker.call(nil)
  end

  test 'should only link the URLs on demand' do
    assert_equal 'Write to shop@example.com', AutoLinker.call('Write to shop@example.com', link: :urls)
  end

  test 'should add the given HTML attributes to the links' do
    linked = AutoLinker.call('https://example.com', attributes: { target: :_blank, rel: 'noopener' })

    assert_equal '<a target="_blank" rel="noopener" href="https://example.com">https://example.com</a>', linked
  end

  test 'should return a safe HTML' do
    assert_predicate AutoLinker.call('https://example.com'), :html_safe?
  end
end
