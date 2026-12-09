require 'test_helper'

class MarkdownIndentationTest < ActiveSupport::TestCase
  test 'should unindent the HTML lines' do
    markdown = "Text\n    <div>\n      <p>Hi</p>\n    </div>\n"

    assert_equal "Text\n<div>\n<p>Hi</p>\n</div>\n", Markdown::Indentation.normalize(markdown)
  end

  test 'should keep the indentation of the other lines' do
    markdown = "- item\n  - nested\n\n    code\n"

    assert_equal markdown, Markdown::Indentation.normalize(markdown)
  end

  test 'should keep the HTML lines of a fenced code block' do
    markdown = "```html\n<div>\n  <p>Hi</p>\n</div>\n```\n  <p>After</p>\n"

    assert_equal "```html\n<div>\n  <p>Hi</p>\n</div>\n```\n<p>After</p>\n", Markdown::Indentation.normalize(markdown)
  end

  test 'should not close a fence with another marker' do
    markdown = "````\n```\n  <p>Inside</p>\n````\n  <p>After</p>\n"

    assert_equal "````\n```\n  <p>Inside</p>\n````\n<p>After</p>\n", Markdown::Indentation.normalize(markdown)
  end

  test 'should accept a nil document' do
    assert_equal '', Markdown::Indentation.normalize(nil)
  end
end
