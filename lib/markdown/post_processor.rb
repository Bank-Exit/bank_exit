require 'nokogiri'

module Markdown
  class PostProcessor
    ANCHOR_ATTRIBUTES_TO_REMOVE = %w[
      aria-label
      data-heading-content
      target
      rel
    ].freeze

    # `[[KYC]]`, or `[[Seed|phrase de récupération]]` to show another text.
    # The `|` must be escaped (`\|`) in a table cell.
    GLOSSARY_TERM = /\[\[([^\[\]|]+)(?:\|([^\[\]]+))?\]\]/

    # Elements whose text is shown as written, or which cannot hold a button.
    GLOSSARY_TERM_EXCLUDED_ANCESTORS = 'a, code, pre, h1, h2, h3, h4, h5, h6'.freeze

    # Elements whose text is code.
    BOUND_PUNCTUATION_EXCLUDED_ANCESTORS = 'code, pre, script, style'.freeze

    # GitHub alert kind of `> [!KIND]` to the type of the admonition
    # rendered by `application/_admonition`.
    ADMONITION_TYPES = {
      'note' => 'info',
      'tip' => 'success',
      'important' => 'info',
      'warning' => 'warning',
      'caution' => 'error'
    }.freeze

    # Table of contents asked by `{{toc}}`, removed from the fragment to be
    # shown beside it. Nil until {#call}, or without `{{toc}}`.
    #
    # @return [Nokogiri::XML::Node, nil]
    attr_reader :table_of_contents

    def self.call(fragment)
      new(fragment).call
    end

    def initialize(fragment)
      @fragment = fragment
      @glossary_terms_count = 0
    end

    def call
      glossary_terms
      bound_punctuation
      external_links
      admonitions
      mermaid
      tables
      extract_table_of_contents
      headings

      @fragment
    end

    private

    attr_reader :fragment

    # Turns the marked terms of the glossary into a button whose tooltip, a
    # daisyUI dropdown opened on hover or focus, loads their definition the
    # first time it is shown (lazy Turbo Frame). A term missing from the
    # glossary of the locale keeps its text only.
    def glossary_terms
      glossary_term_texts.each do |text|
        nodes = glossary_term_nodes(text.content)
        text.replace(Nokogiri::XML::NodeSet.new(fragment.document, nodes))
      end
    end

    # See `Typography`. Before `#mermaid`, whose diagrams are still code.
    def bound_punctuation
      fragment.traverse do |node|
        next unless node.text?
        next if node.ancestors(BOUND_PUNCTUATION_EXCLUDED_ANCESTORS).any?

        node.content = Typography.bind_punctuation(node.content)
      end
    end

    # Collected before being replaced, not to change the traversed tree.
    def glossary_term_texts
      texts = []

      fragment.traverse do |node|
        texts << node if node.text? && GLOSSARY_TERM.match?(node.content)
      end

      texts.reject { it.ancestors(GLOSSARY_TERM_EXCLUDED_ANCESTORS).any? }
    end

    # @return [Array<Nokogiri::XML::Node>] the text around the marks, and a
    #   tooltip in place of each mark
    def glossary_term_nodes(content)
      nodes = []
      position = 0

      content.scan(GLOSSARY_TERM) do
        match = Regexp.last_match
        acronym = match[1].strip
        label = (match[2] || acronym).strip

        text = content[position...match.begin(0)]
        nodes.concat(bound_to_opening_bracket(text, glossary_term(acronym, label)))
        position = match.end(0)
      end

      nodes << text_node(content[position..])
    end

    # The tooltip is an inline block, before which the browser can break the
    # line: an opening bracket ending the text is kept with it.
    #
    # @return [Array<Nokogiri::XML::Node>]
    def bound_to_opening_bracket(text, term)
      opening_bracket = text[Typography::OPENING_BRACKET]
      return [text_node(text), term] unless opening_bracket && term.element?

      [
        text_node(text.delete_suffix(opening_bracket)),
        node('span', { 'class' => 'glossary-term-bound' }, [text_node(opening_bracket), term])
      ]
    end

    def glossary_term(acronym, label)
      return text_node(label) unless glossary_acronyms.include?(acronym)

      @glossary_terms_count += 1
      frame = node('turbo-frame', {
                     'id' => "glossary-term-#{@glossary_terms_count}",
                     'src' => url_helpers.glossaries_term_path(acronym),
                     'loading' => 'lazy'
                   }, [node('span', { 'class' => 'loading loading-spinner loading-sm' })])

      node('span', { 'class' => 'glossary-term dropdown dropdown-hover' }, [
             node('span', { 'class' => 'glossary-term-trigger', 'role' => 'button', 'tabindex' => '0' }, text: label),
             node('span', { 'class' => 'glossary-term-definition dropdown-content not-prose' }, [frame])
           ])
    end

    def glossary_acronyms
      @glossary_acronyms ||= Glossary.load_from_yaml_file.map(&:acronym)
    end

    def external_links
      fragment.css('a[href]').each do |link|
        next unless external_url?(link['href'])

        link['target'] = '_blank'
        link['rel'] = 'noopener noreferrer'
      end
    end

    # Relative paths, anchors and absolute URLs of the website are internal.
    def external_url?(href)
      uri = URI.parse(href)

      uri.scheme.in?(%w[http https]) && uri.host&.downcase != site_host
    rescue URI::InvalidURIError
      false
    end

    def site_host
      @site_host ||= URI.parse("//#{Rails.application.routes.default_url_options[:host]}").host
    end

    # Turns the alerts of Commonmarker (`> [!WARNING]`) into the admonitions
    # of the site, like `application/_admonition`: the classes of the type,
    # its Lucide icon and its ARIA role. The English title of Commonmarker
    # is removed, the icon and the color giving the type.
    def admonitions
      fragment.css('aside.admonition').each do |aside|
        kind = aside['class'].split.find { ADMONITION_TYPES.key?(it) }
        type = ADMONITION_TYPES.fetch(kind, 'info')

        aside.at_css('.admonition-title')&.unlink

        content = node('div', { 'class' => 'min-w-0 flex-1 space-y-1' })
        aside.children.each { content.add_child(it) }

        icon = Nokogiri::XML::DocumentFragment.parse(
          helpers.lucide_icon(helpers.admonition_icon(type), 'aria-hidden': true)
        )

        aside['class'] = "#{helpers.admonition_classes(type)} not-prose"
        aside['role'] = helpers.admonition_role(type)
        aside.add_child(icon)
        aside.add_child(content)
      end
    end

    def mermaid
      mermaid_blocks.each do |pre|
        pre.replace(
          node('div', { 'class' => 'mermaid-container', 'data-controller' => 'mermaid' }, [
                 mermaid_noscript,
                 mermaid_loader,
                 node('div', { 'class' => 'mermaid js-only', 'data-mermaid-target' => 'diagram' }, text: pre.text.strip)
               ])
        )
      end
    end

    def mermaid_blocks
      fragment.css('pre > code.language-mermaid').map(&:parent)
    end

    def mermaid_noscript
      icon = Nokogiri::XML::DocumentFragment.parse(
        helpers.lucide_icon(helpers.admonition_icon('error'), 'aria-hidden': true)
      )

      node('noscript', {}, [
             node('div', { 'class' => "#{helpers.admonition_classes('error')} not-prose" }, [
                    icon,
                    node('span', text: 'JavaScript is required to load Mermaid graph')
                  ])
           ])
    end

    def mermaid_loader
      node('div', { 'class' => 'mermaid-loader js-only', 'data-mermaid-target' => 'loader', 'aria-hidden' => 'true' }, [
             node('span', { 'class' => 'loading loading-spinner loading-3xl text-primary' })
           ])
    end

    def tables
      fragment.css('table').each do |table|
        wrapper = node('div', { 'class' => 'overflow-x-auto' })

        table.replace(wrapper)
        wrapper.add_child(table)
      end
    end

    def extract_table_of_contents
      paragraph = fragment.css('p').find do |p|
        p.text.strip == '{{toc}}'
      end

      return unless paragraph

      paragraph.unlink
      @table_of_contents = build_table_of_contents
    end

    def build_table_of_contents
      label = I18n.t('table_of_contents')

      node('nav', { 'class' => 'table-of-contents not-prose', 'aria-label' => label }, [
             node('ul', { 'class' => 'menu' }, [
                    node('li', {}, [
                           node('p', { 'class' => 'menu-title' }, text: label),
                           table_of_contents_list
                         ])
                  ])
           ])
    end

    # Nests the links to the h2, h3 and h4 headings by level. Runs before
    # {#headings}, which adds the `#` of the anchors to the heading texts.
    def table_of_contents_list
      list = node('ul')
      stack = [[1, list]]
      headings = fragment.css('h2, h3, h4')

      headings.each_with_index do |heading, index|
        level = heading_level(heading)
        stack.pop while stack.last[0] >= level

        anchor = heading.at_css('> a.anchor')
        next unless anchor

        item = node('li', {}, [
                      node('a', { 'href' => anchor['href'], 'data-turbo' => 'false' }, text: heading.text.strip)
                    ])
        stack.last[1].add_child(item)

        next_heading = headings[index + 1]
        next unless next_heading && heading_level(next_heading) > level

        child_list = node('ul')
        item.add_child(child_list)
        stack << [level, child_list]
      end

      list
    end

    def heading_level(heading)
      heading.name.delete_prefix('h').to_i
    end

    def headings
      fragment.css('h2, h3, h4, h5, h6').each do |heading|
        anchor = heading.at_css('> a.anchor')
        next unless anchor

        anchor.unlink
        clean_anchor(anchor)
        anchor.content = '#'

        heading.children.first&.add_previous_sibling(anchor)
      end
    end

    def clean_anchor(anchor)
      ANCHOR_ATTRIBUTES_TO_REMOVE.each do |attribute|
        anchor.remove_attribute(attribute)
      end

      anchor['data-turbo'] = 'false'
    end

    # @return [Nokogiri::XML::Node] a new element, with its attributes and
    #   children, or its text
    def node(name, attributes = {}, children = [], text: nil)
      element = Nokogiri::XML::Node.new(name, fragment)
      attributes.each { |attribute, value| element[attribute] = value }
      element.content = text if text
      children.each { element.add_child(it) }
      element
    end

    def text_node(content)
      Nokogiri::XML::Text.new(content, fragment.document)
    end

    def helpers
      ApplicationController.helpers
    end

    def url_helpers
      Rails.application.routes.url_helpers
    end
  end
end
