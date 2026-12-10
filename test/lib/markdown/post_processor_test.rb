require 'test_helper'

class MarkdownPostProcessorTest < ActiveSupport::TestCase
  test 'should open the external links in a new tab' do
    link = process_link('https://getsession.org/android')

    assert_equal '_blank', link['target']
    assert_equal 'noopener noreferrer', link['rel']
  end

  test 'should open the internal links in the same tab' do
    [
      '/en/tutorials/session-messaging',
      '#installer-session',
      "http://#{Rails.application.routes.default_url_options[:host]}/en/maps",
      'mailto:contact@example.test'
    ].each do |href|
      link = process_link(href)

      assert_nil link['target'], href
      assert_nil link['rel'], href
    end
  end

  test 'should keep a link with an invalid URL in the same tab' do
    assert_nil process_link('https://exa mple.com')['target']
  end

  test 'should nest the headings in the table of contents' do
    html = Markdown::Renderer.call("{{toc}}\n\n## One\n\n### Two\n\n## Three\n")
    nav = Nokogiri::HTML::DocumentFragment.parse(html).at_css('nav.table-of-contents')

    assert_equal I18n.t('table_of_contents'), nav['aria-label']
    assert_equal %w[#one #three], nav.css('.menu > li > ul > li > a').pluck('href')
    assert_equal %w[#two], nav.css('.menu > li > ul > li > ul > li > a').pluck('href')
    assert_equal(%w[One Two Three], nav.css('a').map { it.text.squish })
  end

  MERMAID_DIAGRAM = "flowchart LR\n    A --> B".freeze

  {
    'the installed Commonmarker' => Commonmarker.to_html("```mermaid\n#{MERMAID_DIAGRAM}\n```\n",
                                                         options: Markdown::Options::VALUE),
    'Commonmarker 3' => "<pre><code class=\"language-mermaid\">#{MERMAID_DIAGRAM}\n</code></pre>"
  }.each do |renderer, input|
    test "should wrap a mermaid diagram rendered by #{renderer} in a mermaid container" do
      html = process(input)
      container = Nokogiri::HTML::DocumentFragment.parse(html).at_css('.mermaid-container')

      assert_equal 'mermaid', container['data-controller']
      assert_equal MERMAID_DIAGRAM, container.at_css('[data-mermaid-target="diagram"]').text
      assert container.at_css('[data-mermaid-target="loader"]')
      assert_not_includes html, '<pre'
    end
  end

  test 'should keep a code block in another language' do
    html = process("<pre><code class=\"language-ruby\">puts 'Hello'\n</code></pre>")

    assert_includes html, '<pre><code class="language-ruby">'
  end

  private

  def process(html)
    Markdown::PostProcessor.call(Nokogiri::HTML::DocumentFragment.parse(html)).to_html
  end

  def process_link(href)
    fragment = Nokogiri::HTML::DocumentFragment.parse(%(<p><a href="#{href}">Link</a></p>))

    Markdown::PostProcessor.call(fragment).at_css('a')
  end
end
