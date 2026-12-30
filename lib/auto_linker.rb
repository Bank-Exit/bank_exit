# Turns the URLs and email addresses of an HTML text into links, except in
# its existing links, and sanitizes the result. Replaces the
# `rails_autolink` gem.
#
#   AutoLinker.call('See https://example.com.')
#   # => 'See <a href="https://example.com">https://example.com</a>.'
class AutoLinker
  include ActionView::Helpers::SanitizeHelper

  # Attributes kept by the sanitizer, with the ones of the links.
  SANITIZED_ATTRIBUTES = (
    ActionView::Helpers::SanitizeHelper.sanitizer_vendor.safe_list_sanitizer.allowed_attributes + %w[target rel]
  ).freeze

  URL_START = %r{https?://|www\.}i

  # A semicolon is valid in a URL, unless it separates it from another one, as
  # in the multiple values of OpenStreetMap: `https://foo.com;https://bar.com`.
  URL_PATTERN = /#{URL_START}(?:(?!;#{URL_START})[^\s<>"'])+/i
  EMAIL_PATTERN = /[\w.%+-]+@[\w-]+(?:\.[\w-]+)+/

  # Trailing punctuation, which ends the sentence rather than the URL.
  TRAILING_PUNCTUATION = /[.,;:!?)\]]\z/
  BRACKETS = { ')' => '(', ']' => '[' }.freeze

  # @param html [String]
  # @param link [Symbol] `:all`, or `:urls` to leave the email addresses
  # @param attributes [Hash] HTML attributes of the links
  # @return [ActiveSupport::SafeBuffer]
  def self.call(html, link: :all, attributes: {})
    new(html, link: link, attributes: attributes).call
  end

  def initialize(html, link: :all, attributes: {})
    @fragment = Nokogiri::HTML5.fragment(html.to_s)
    @pattern = link == :urls ? URL_PATTERN : Regexp.union(URL_PATTERN, EMAIL_PATTERN)
    @attributes = attributes.to_h { |name, value| [name.to_s, value.to_s] }
  end

  def call
    unlinked_text_nodes.each { |node| link(node) if node.text.match?(@pattern) }

    sanitize(@fragment.to_html, attributes: SANITIZED_ATTRIBUTES)
  end

  private

  # Collected before any replacement, which would disturb the traversal.
  # The links are skipped while walking down: `Node#ancestors('a')` would
  # search the whole document for each text node.
  def unlinked_text_nodes(node = @fragment, nodes = [])
    node.children.each do |child|
      if child.text?
        nodes << child
      elsif child.element? && child.name != 'a'
        unlinked_text_nodes(child, nodes)
      end
    end

    nodes
  end

  # Replaces the text node by texts and links.
  def link(node)
    text = node.text
    position = 0

    text.scan(@pattern) do
      match = Regexp.last_match
      url, punctuation = split_trailing_punctuation(match[0])

      node.add_previous_sibling(text_node(text[position...match.begin(0)]))
      node.add_previous_sibling(link_node(url))
      node.add_previous_sibling(text_node(punctuation))
      position = match.end(0)
    end

    node.replace(text_node(text[position..]))
  end

  def text_node(text)
    Nokogiri::XML::Text.new(text, @fragment.document)
  end

  def link_node(url)
    @fragment.document.create_element('a', url, @attributes.merge('href' => href(url)))
  end

  def href(url)
    case url
    when %r{\Ahttps?://}i then url
    when /\Awww\./i then "https://#{url}"
    else "mailto:#{url}"
    end
  end

  # Keeps a closing bracket of the URL, as in `wiki/Foo_(bar)`.
  def split_trailing_punctuation(url)
    punctuation = +''

    while url.match?(TRAILING_PUNCTUATION) && !balanced_closing_bracket?(url)
      punctuation.prepend(url[-1])
      url = url[0...-1]
    end

    [url, punctuation]
  end

  def balanced_closing_bracket?(url)
    opening = BRACKETS[url[-1]]

    opening.present? && url.count(opening) >= url.count(url[-1])
  end
end
