module JSONHelper
  def json_highlight(json)
    sanitize(JSONHighlighter.new(json).colorize)
  end
end
