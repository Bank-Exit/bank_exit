# French typography puts a space before `:`, `;`, `!`, `?` and `»`, after `«`,
# between the thousands of a number (`5 000`) and before a unit (`5 €`, `3 %`).
# A normal space lets the browser wrap the line there, leaving the punctuation
# or a part of the number alone on the next line: it is bound by a no-break
# space instead.
module Typography
  NO_BREAK_SPACE = "\u00A0".freeze
  NARROW_NO_BREAK_SPACE = "\u202F".freeze

  BOUND_SPACES = {
    / (?=[:»])/ => NO_BREAK_SPACE,
    /(?<=«) / => NO_BREAK_SPACE,
    / (?=[;!?])/ => NARROW_NO_BREAK_SPACE,
    /(?<=\d) (?=\d{3}(?!\d))/ => NARROW_NO_BREAK_SPACE,
    /(?<=\d) (?=[€$£%])/ => NO_BREAK_SPACE
  }.freeze

  # Opening bracket ending a text, which the browser can leave alone at the end
  # of a line when an inline block, like a glossary term, follows it.
  OPENING_BRACKET = /[(\[]\z/

  # @param text [String, nil]
  # @return [String, nil] nil for a nil text
  def self.bind_punctuation(text)
    return if text.nil?

    BOUND_SPACES.reduce(text) do |result, (space, bound_space)|
      result.gsub(space, bound_space)
    end
  end
end
