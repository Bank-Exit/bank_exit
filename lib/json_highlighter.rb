# Pretty-prints a JSON value as HTML, with a CSS class by kind of value.
# Every key and string is escaped: the result is safe HTML.
#
#   JSONHighlighter.new({ 'name' => 'Alice' }).colorize
#   # => "{\n  <span class='json-key'>\"name\"</span>…\n}"
class JSONHighlighter
  INDENT = '  '.freeze
  COMMA = "<span class='json-punct'>,</span>".freeze

  # @param json [String, Hash, Array] a JSON string or a parsed JSON value
  def initialize(json)
    @json = json.is_a?(String) ? JSON.parse(json) : json
  end

  # @return [String] the highlighted JSON, one line per value
  def colorize
    self.class.lines(@json).join("\n")
  end

  # Highlighted lines of a JSON value.
  #
  # @param value [Object] a parsed JSON value
  # @param indent [Integer] indentation level of the value
  # @param key [String, nil] key of the value in its parent hash
  # @param comma [Boolean] whether a comma follows the value
  # @param lines [Array<String>] lines to append to
  # @return [Array<String>]
  def self.lines(value, indent: 0, key: nil, comma: false, lines: [])
    head = "#{INDENT * indent}#{key_html(key) if key}"
    tail = comma ? COMMA : ''

    case value
    when Hash then container_lines(value.to_a, '{', '}', head, tail, indent, lines)
    when Array then container_lines(value.map { [nil, it] }, '[', ']', head, tail, indent, lines)
    else lines << "#{head}#{value_html(value)}#{tail}"
    end
  end

  # @param key [String]
  # @return [String] the highlighted key, followed by its colon
  def self.key_html(key)
    "<span class='json-key'>\"#{ERB::Util.html_escape(key)}\"</span><span class='json-punct'>: </span>"
  end

  # @param value [Object] a JSON primitive
  # @return [String]
  def self.value_html(value)
    case value
    when String then string_html(value)
    when true, false then "<span class='json-boolean'>#{value}</span>"
    when nil then "<span class='json-null'>null</span>"
    when Numeric then "<span class='json-number'>#{value}</span>"
    else "<span class='json-string'>#{ERB::Util.html_escape(value.to_s)}</span>"
    end
  end

  # Strings holding a number, a date, a boolean or null are colored as such.
  def self.string_html(string)
    css_class = if string.match?(/\A-?\d+(\.\d+)?\z/) then 'json-number'
                elsif string.match?(/\A\d{4}-\d{2}-\d{2}(\z|T\d{2}:\d{2})/i) then 'json-date'
                elsif %w[true false yes no].include?(string.downcase) then 'json-boolean'
                elsif string == 'null' then 'json-null'
                else 'json-string'
                end

    "<span class='#{css_class}'>\"#{ERB::Util.html_escape(string)}\"</span>"
  end

  # @param entries [Array<Array>] key (nil in an array) and value pairs
  def self.container_lines(entries, opening, closing, head, tail, indent, lines)
    return lines << "#{head}#{opening}#{closing}#{tail}" if entries.empty?

    lines << "#{head}#{opening}"
    entries.each_with_index do |(key, value), index|
      lines(value, indent: indent + 1, key: key, comma: index < entries.size - 1, lines: lines)
    end
    lines << "#{INDENT * indent}#{closing}#{tail}"
  end

  private_class_method :string_html, :container_lines
end
