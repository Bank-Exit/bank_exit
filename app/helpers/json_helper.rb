module JSONHelper
  def json_highlight(json)
    sanitize(JSONHighlighter.new(json).colorize)
  end

  # The highlighted diff is not sanitized: sanitize it once,
  # e.g. with `AutoLinker`, after any other transformation.
  def diffy_json(before_json, after_json, highlight: true)
    if highlight
      before_colored = JSONHighlighter.new(before_json).colorize
      after_colored = JSONHighlighter.new(after_json).colorize
    else
      before_colored = JSON.pretty_generate(JSON.parse(before_json))
      after_colored = JSON.pretty_generate(JSON.parse(after_json))
    end

    diff_html = Diffy::Diff.new(
      before_colored,
      after_colored,
      include_plus_and_minus_in_html: true
    ).to_s(:html)

    CGI.unescapeHTML(diff_html)
  end
end
