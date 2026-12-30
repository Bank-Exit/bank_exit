require 'test_helper'

class MarkdownRendererTest < ActiveSupport::TestCase
  TABLE = "| A |\n| - |\n| 1 |\n".freeze

  test 'should wrap a view in a prose block' do
    html = render_html("# Title\n")

    assert_equal 'prose max-w-none', html.element_children.sole['class']
    assert_equal 'Title', html.at_css('div > h1').text.squish
  end

  test 'should post-process a view' do
    assert render_html(TABLE).at_css('.prose > .overflow-x-auto > table')
  end

  test 'should put the table of contents beside the prose block' do
    html = render_html("Intro\n\n{{toc}}\n\n## One\n")

    assert html.at_css('.toc-layout[data-controller="table-of-contents"] > ' \
                       'aside.toc-sidebar[data-table-of-contents-target="sidebar"] > nav.table-of-contents')
    assert html.at_css('.toc-layout > .prose > h2')
    assert_nil html.at_css('.prose nav')
    assert_not_includes html.text, '{{toc}}'
  end

  test 'should render a partial without wrapping nor post-processing it' do
    html = render_html(TABLE, partial: true)

    assert_equal 'table', html.element_children.first.name
    assert_nil html.at_css('.overflow-x-auto')
  end

  {
    'NOTE' => %w[info note],
    'TIP' => %w[success note],
    'IMPORTANT' => %w[info note],
    'WARNING' => %w[warning alert],
    'CAUTION' => %w[error alert]
  }.each do |kind, (type, role)|
    test "should turn a #{kind} alert into an admonition of the site" do
      aside = render_html("> [!#{kind}]\n> Content here\n").at_css('.prose > aside.admonition')

      expected = "admonition admonition-#{type} not-prose"

      assert_equal expected, aside['class']
      assert_equal role, aside['role']
      assert aside.at_css('> svg')
      assert_equal 'Content here', aside.at_css('> div > p').text.squish
      assert_nil aside.at_css('.admonition-title')
    end
  end

  test 'should hide the icon of an admonition from screen readers' do
    aside = render_html("> [!NOTE]\n> Content here\n").at_css('aside.admonition')

    assert_equal 'true', aside.at_css('> svg')['aria-hidden']
  end

  private

  def render_html(markdown, partial: false)
    Nokogiri::HTML::DocumentFragment.parse(Markdown::Renderer.call(markdown, partial: partial))
  end
end
