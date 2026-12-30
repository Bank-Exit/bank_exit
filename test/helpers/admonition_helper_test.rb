require 'test_helper'

class AdmonitionHelperTest < ActionView::TestCase
  {
    'info' => 'info',
    :success => 'circle-check',
    'warning' => 'triangle-alert',
    :error => 'circle-alert',
    'unknown' => 'info'
  }.each do |type, icon|
    test "should give the icon of a #{type.inspect} admonition" do
      assert_equal icon, admonition_icon(type)
    end
  end

  {
    'info' => 'note',
    :success => 'note',
    'warning' => 'alert',
    :error => 'alert'
  }.each do |type, role|
    test "should give the role of a #{type.inspect} admonition" do
      assert_equal role, admonition_role(type)
    end
  end

  {
    'info' => 'info',
    :success => 'success',
    'warning' => 'warning',
    :error => 'error',
    'unknown' => 'info'
  }.each do |type, name|
    test "should give the classes of a #{type.inspect} admonition" do
      assert_equal "admonition admonition-#{name}", admonition_classes(type)
    end
  end

  test 'should render an admonition, the block being its content' do
    html = render_admonition(type: :warning, id: 'note',
                             data: { controller: 'form-errors' }) { 'Content' }

    assert_includes html, 'id="note"'
    assert_includes html, 'admonition admonition-warning'
    assert_includes html, 'role="alert"'
    assert_includes html, 'data-controller="form-errors"'
    assert_includes html, 'Content'
  end
end
