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

  test 'should load the definition of a glossary term in its tooltip' do
    term = process_glossary_terms('<p>Sans [[KYC]].</p>').at_css('p > .glossary-term')
    frame = term.at_css('.dropdown-content turbo-frame')

    assert_equal 'KYC', term.at_css('[role="button"][tabindex="0"]').text
    assert_equal '/fr/glossaries/terms/KYC', frame['src']
    assert_equal 'lazy', frame['loading']
  end

  test 'should show the text given after the pipe of a glossary term' do
    paragraph = process_glossary_terms('<p>Votre [[Seed|phrase de récupération]] reste privée.</p>').at_css('p')

    assert_equal 'phrase de récupération', paragraph.at_css('[role="button"]').text
    assert_equal 'Votre phrase de récupération reste privée.', paragraph.text.squish
  end

  test 'should give its own frame to each glossary term' do
    frames = process_glossary_terms('<p>[[KYC]] et [[P2P]], puis [[KYC]].</p>').css('turbo-frame')

    assert_equal %w[glossary-term-1 glossary-term-2 glossary-term-3], frames.pluck('id')
  end

  test 'should keep the text of a term missing from the glossary' do
    fragment = process_glossary_terms('<p>Un [[Inconnu|terme inconnu]].</p>')

    assert_nil fragment.at_css('.glossary-term')
    assert_equal 'Un terme inconnu.', fragment.text.squish
  end

  test 'should keep an opening bracket with the glossary term that follows it' do
    paragraph = process_glossary_terms('<p>Une vérification ([[KYC]]).</p>').at_css('p')
    bound = paragraph.at_css('.glossary-term-bound')

    assert_equal '(', bound.children.first.text
    assert_equal 'KYC', bound.at_css('.glossary-term [role="button"]').text
    assert_equal 'Une vérification (KYC).', paragraph.text.squish
  end

  test 'should not bind an opening bracket to a term missing from the glossary' do
    fragment = process_glossary_terms('<p>Un terme ([[Inconnu]]).</p>')

    assert_nil fragment.at_css('.glossary-term-bound')
    assert_equal 'Un terme (Inconnu).', fragment.text.squish
  end

  test 'should not mark a glossary term in code, links and headings' do
    html = '<h2>[[KYC]]</h2><p><a href="/">[[KYC]]</a> <code>[[KYC]]</code></p>'

    assert_nil process_glossary_terms(html).at_css('.glossary-term')
  end

  test 'should bind the punctuation of the text to its words, except in code' do
    fragment = Markdown::PostProcessor.call(
      Nokogiri::HTML::DocumentFragment.parse('<h2>Pourquoi ?</h2><p>Note : <code>a : b</code></p>')
    )

    assert_equal "Pourquoi\u202F?", fragment.at_css('h2').text
    assert_equal "Note\u00A0: ", fragment.at_css('p').children.first.text
    assert_equal 'a : b', fragment.at_css('code').text
  end

  private

  def process_glossary_terms(html)
    I18n.with_locale(:fr) do
      Markdown::PostProcessor.call(Nokogiri::HTML::DocumentFragment.parse(html))
    end
  end

  def process(html)
    Markdown::PostProcessor.call(Nokogiri::HTML::DocumentFragment.parse(html)).to_html
  end

  def process_link(href)
    fragment = Nokogiri::HTML::DocumentFragment.parse(%(<p><a href="#{href}">Link</a></p>))

    Markdown::PostProcessor.call(fragment).at_css('a')
  end
end
