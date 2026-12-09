# Structural diff of two parsed JSON values, highlighted by
# {JSONHighlighter}. Both values are walked side by side: a changed value
# is shown as a removed line and an added line, without shifting the
# lines around it as a line diff would.
#
#   JSONDiff.new({ 'name' => 'Old' }, { 'name' => 'New' }).to_html
#
# Hashes are compared key by key, arrays of the same size index by index;
# any other change replaces the whole value.
class JSONDiff
  Line = Data.define(:status, :html)

  SYMBOLS = { unchanged: ' ', removed: '-', added: '+' }.freeze

  # Value of a key missing on one side.
  MISSING = Object.new.freeze

  # @param before [Object] the previous parsed JSON value
  # @param after [Object] the new parsed JSON value
  def initialize(before, after)
    @before = before
    @after = after
  end

  # @return [Array<Line>] highlighted lines, tagged :unchanged, :removed or :added
  def lines
    @lines ||= [].tap do |lines|
      @output = lines
      diff(@before, @after, indent: 0, key: nil, before_comma: false, after_comma: false)
    end
  end

  # Markup of the Diffy gem, styled by the `.json-diff` CSS class.
  # The keys and values are escaped, but the result is not marked as
  # safe: sanitize it, e.g. with {AutoLinker}.
  #
  # @return [String]
  def to_html
    items = lines.map do |line|
      content = "<span class=\"symbol\">#{SYMBOLS.fetch(line.status)}</span>#{line.html}"

      case line.status
      when :removed then "<li class=\"del\"><del>#{content}</del></li>"
      when :added then "<li class=\"ins\"><ins>#{content}</ins></li>"
      else "<li class=\"unchanged\"><span>#{content}</span></li>"
      end
    end

    "<div class=\"diff\"><ul>\n#{items.join("\n")}\n</ul></div>"
  end

  private

  def diff(before, after, indent:, key:, before_comma:, after_comma:)
    if before == after
      emit(:unchanged, after, indent: indent, key: key, comma: after_comma)
    elsif before.is_a?(Hash) && after.is_a?(Hash)
      diff_entries(hash_entries(before, after), ['{', '}'], indent: indent, key: key, comma: after_comma)
    elsif before.is_a?(Array) && after.is_a?(Array) && before.size == after.size
      diff_entries(array_entries(before, after), ['[', ']'], indent: indent, key: key, comma: after_comma)
    else
      emit(:removed, before, indent: indent, key: key, comma: before_comma)
      emit(:added, after, indent: indent, key: key, comma: after_comma)
    end
  end

  # @param entries [Array<Array>] key, before value, after value, before comma, after comma
  # @param brackets [Array<String>] opening and closing brackets
  def diff_entries(entries, brackets, indent:, key:, comma:)
    opening, closing = brackets
    padding = JSONHighlighter::INDENT * indent

    @output << Line.new(:unchanged, "#{padding}#{JSONHighlighter.key_html(key) if key}#{opening}")

    entries.each do |entry_key, before, after, before_comma, after_comma|
      options = { indent: indent + 1, key: entry_key }

      if before.equal?(MISSING)
        emit(:added, after, **options, comma: after_comma)
      elsif after.equal?(MISSING)
        emit(:removed, before, **options, comma: before_comma)
      else
        diff(before, after, **options, before_comma: before_comma, after_comma: after_comma)
      end
    end

    @output << Line.new(:unchanged, "#{padding}#{closing}#{JSONHighlighter::COMMA if comma}")
  end

  # Keys in the order of the new hash, then the removed ones.
  def hash_entries(before, after)
    last_before_key = before.keys.last
    last_after_key = after.keys.last

    (after.keys | before.keys).map do |key|
      [
        key,
        before.fetch(key, MISSING),
        after.fetch(key, MISSING),
        key != last_before_key,
        key != last_after_key
      ]
    end
  end

  def array_entries(before, after)
    last_index = after.size - 1

    before.zip(after).each_with_index.map do |(before_item, after_item), index|
      [nil, before_item, after_item, index < last_index, index < last_index]
    end
  end

  def emit(status, value, indent:, key:, comma:)
    JSONHighlighter.lines(value, indent: indent, key: key, comma: comma).each do |html|
      @output << Line.new(status, html)
    end
  end
end
