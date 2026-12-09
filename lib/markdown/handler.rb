require 'markdown/renderer'

module Markdown
  class Handler
    class << self
      def call(template, source)
        erb_handler = ActionView::Template.registered_template_handler(:erb)
        erb_source = erb_handler.call(UnannotatedTemplate.new(template), source)

        <<~RUBY
          markdown = begin
            #{erb_source}
          end

          Markdown::Renderer.call(markdown, partial: #{partial?(template)}).html_safe
        RUBY
      end

      private

      def partial?(template)
        File.basename(template.virtual_path.to_s).start_with?('_')
      end
    end

    # The ERB handler surrounds the `:html` templates with comments naming
    # their file when `annotate_rendered_view_with_filenames` is enabled,
    # which would end up in the Markdown. Hiding the format of the template
    # skips them without changing this global setting while compiling.
    class UnannotatedTemplate < SimpleDelegator
      def format = nil
    end

    private_constant :UnannotatedTemplate
  end
end
