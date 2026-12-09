require 'commonmarker'
require 'markdown/options'
require 'markdown/indentation'
require 'markdown/post_processor'

module Markdown
  class Handler
    class << self
      def call(template, source)
        erb_handler = ActionView::Template.registered_template_handler(:erb)

        previous =
          ActionView::Base.annotate_rendered_view_with_filenames

        begin
          ActionView::Base.annotate_rendered_view_with_filenames = false

          erb_source = erb_handler.call(template, source)

          <<~RUBY
            markdown = begin
              #{erb_source}
            end

            markdown = Markdown::Indentation.normalize(markdown)

            html = Commonmarker.to_html(
              markdown,
              options: Markdown::Options::VALUE
            )

            #{partial?(template) ? PARTIAL_OUTPUT : VIEW_OUTPUT}
          RUBY
        ensure
          ActionView::Base.annotate_rendered_view_with_filenames = previous
        end
      end

      private

      # A partial is rendered inside a Markdown view, which post-processes
      # and wraps its HTML with the rest of the page.
      def partial?(template)
        File.basename(template.virtual_path.to_s).start_with?('_')
      end
    end

    PARTIAL_OUTPUT = <<~RUBY.freeze
      html.html_safe
    RUBY

    VIEW_OUTPUT = <<~RUBY.freeze
      fragment = Nokogiri::HTML::DocumentFragment.parse(html)

      Markdown::PostProcessor.call(fragment)

      content_tag(
        :div,
        fragment.to_html.html_safe,
        class: "prose max-w-none"
      )
    RUBY

    private_constant :PARTIAL_OUTPUT, :VIEW_OUTPUT
  end
end
