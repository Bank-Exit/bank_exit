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

      processor = PostProcessor.new(Nokogiri::HTML::DocumentFragment.parse(html))
      prose = %(<div class="prose max-w-none">#{processor.call.to_html}</div>)

      with_table_of_contents(prose, processor.table_of_contents)
    end

    # Puts the table of contents in a column beside the content, in which it
    # stays visible while the content scrolls (see `components/markdown.css`),
    # and marks the section being read (see `table_of_contents_controller.js`).
    def self.with_table_of_contents(prose, table_of_contents)
      return prose unless table_of_contents

      toc = table_of_contents.to_html
      sidebar = %(<aside class="toc-sidebar" data-table-of-contents-target="sidebar">#{toc}</aside>)

      %(<div class="toc-layout" data-controller="table-of-contents">#{sidebar}#{prose}</div>)
    end
    private_class_method :with_table_of_contents
  end
end
