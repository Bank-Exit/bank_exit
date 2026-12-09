require 'commonmarker'
require 'nokogiri'
require 'markdown/options'
require 'markdown/indentation'
require 'markdown/post_processor'

module Markdown
  # Renders the Markdown output of a template as HTML.
  module Renderer
    # A partial is rendered inside a Markdown view, which post-processes and
    # wraps its HTML with the rest of the page.
    #
    # @return [String] HTML, to mark as safe by the template
    def self.call(markdown, partial: false)
      html = Commonmarker.to_html(Indentation.normalize(markdown), options: Options::VALUE)
      return html if partial

      fragment = PostProcessor.call(Nokogiri::HTML::DocumentFragment.parse(html))

      %(<div class="prose max-w-none">#{fragment.to_html}</div>)
    end
  end
end
