module Markdown
  # Removes the indentation of the HTML lines of a Markdown document, such as
  # the output of ERB tags, so that Commonmarker does not render them as
  # indented code blocks. The lines of fenced code blocks are kept as is.
  module Indentation
    FENCE = /^\s*(`{3,}|~{3,})/
    HTML_TAG = /^\s*</

    def self.normalize(markdown)
      fence = nil

      markdown.to_s.lines.map do |line|
        if fence
          fence = nil if closing_fence?(line, fence)
          line
        elsif (match = line.match(FENCE))
          fence = match[1]
          line
        else
          unindent_html(line)
        end
      end.join
    end

    # A closing fence uses the same character as the opening one, at least
    # as many times, and nothing else.
    def self.closing_fence?(line, fence)
      marker = line.strip

      marker.start_with?(fence) && marker.delete(fence[0]).empty?
    end

    def self.unindent_html(line)
      line.match?(HTML_TAG) ? line.sub(/^ {2,}/, '') : line
    end

    private_class_method :closing_fence?, :unindent_html
  end
end
