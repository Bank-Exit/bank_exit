require 'test_helper'

class JSONDiffTest < ActiveSupport::TestCase
  test 'should keep the equal values unchanged' do
    diff = JSONDiff.new({ 'name' => 'Shop' }, { 'name' => 'Shop' })

    assert_equal %i[unchanged], diff.lines.map(&:status).uniq
  end

  test 'should replace a changed value only' do
    diff = JSONDiff.new(
      { 'name' => 'Shop', 'website' => 'old.example' },
      { 'name' => 'Shop', 'website' => 'new.example' }
    )

    assert_equal %i[unchanged unchanged removed added unchanged], diff.lines.map(&:status)
    assert_includes removed_html(diff), 'old.example'
    assert_includes added_html(diff), 'new.example'
  end

  test 'should add the new keys and remove the missing ones' do
    diff = JSONDiff.new({ 'name' => 'Shop', 'phone' => '0123' }, { 'name' => 'Shop', 'email' => 'foobar@example.com' })

    assert_includes removed_html(diff), 'phone'
    assert_includes added_html(diff), 'email'
    assert_not_includes added_html(diff), 'name'
  end

  test 'should compare nested hashes key by key' do
    diff = JSONDiff.new(
      { 'properties' => { 'name' => 'Shop', 'opening_hours' => 'Mo-Fr' } },
      { 'properties' => { 'name' => 'Shop', 'opening_hours' => 'Mo-Sa' } }
    )

    assert_equal(1, diff.lines.count { it.status == :removed })
    assert_equal(1, diff.lines.count { it.status == :added })
  end

  test 'should compare arrays of the same size index by index' do
    diff = JSONDiff.new({ 'coordinates' => [1.5, 43.6] }, { 'coordinates' => [1.5, 43.7] })

    assert_includes removed_html(diff), '43.6'
    assert_includes added_html(diff), '43.7'
    assert_not_includes added_html(diff), '1.5'
  end

  test 'should replace arrays of different sizes' do
    diff = JSONDiff.new({ 'list' => [1] }, { 'list' => [1, 2] })

    assert_includes removed_html(diff), '1'
    assert_includes added_html(diff), '2'
  end

  test 'should put the commas of each side' do
    diff = JSONDiff.new({ 'a' => 1 }, { 'a' => 1, 'b' => 2 })

    assert_includes diff.lines.find { it.html.include?('"a"') }.html, JSONHighlighter::COMMA
    assert_not_includes added_html(diff), JSONHighlighter::COMMA
  end

  test 'should escape the keys and values' do
    diff = JSONDiff.new({ '<b>' => '<i>' }, { '<b>' => '<u>' })

    assert_not_includes diff.to_html, '<i>'
    assert_includes diff.to_html, '&lt;u&gt;'
  end

  test 'should render the lines with the diff markup' do
    html = JSONDiff.new({ 'a' => 1 }, { 'a' => 2 }).to_html

    assert_includes html, '<li class="del"><del><span class="symbol">-</span>'
    assert_includes html, '<li class="ins"><ins><span class="symbol">+</span>'
    assert_includes html, '<li class="unchanged"><span><span class="symbol"> </span>{'
  end

  private

  def removed_html(diff)
    diff.lines.select { it.status == :removed }.map(&:html).join
  end

  def added_html(diff)
    diff.lines.select { it.status == :added }.map(&:html).join
  end
end
