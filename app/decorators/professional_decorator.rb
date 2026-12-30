class ProfessionalDecorator < ApplicationDecorator
  # Codepoint ranges of the characters occupying a full em once rendered
  # (East Asian Wide and Fullwidth): hangul, CJK radicals and ideographs,
  # kana, yi, compatibility ideographs and forms, fullwidth forms and signs.
  # Two of them wrap on two lines inside the avatar circle of
  # `logo_or_initials` instead of sitting side by side.
  WIDE_CODEPOINT_RANGES = [
    0x1100..0x115F,   # Hangul jamo
    0x2E80..0xA4CF,   # CJK radicals, kana, ideographs, yi
    0xAC00..0xD7A3,   # Hangul syllables
    0xF900..0xFAFF,   # CJK compatibility ideographs
    0xFE30..0xFE4F,   # CJK compatibility forms
    0xFF00..0xFF60,   # Fullwidth forms
    0xFFE0..0xFFE6,   # Fullwidth signs
    0x20000..0x2FFFD, # CJK ideographs, extensions B to F
    0x30000..0x3FFFD  # CJK ideographs, extensions G and H
  ].freeze
  private_constant :WIDE_CODEPOINT_RANGES

  # Returns the initials of a name, using only letters and numbers.
  #
  # - Non-alphanumeric characters (e.g., punctuation, symbols) are removed before processing.
  #   Letters and numbers of every script are kept, accented ones included.
  # - If the name has only one word, returns the first two alphanumeric characters, uppercased.
  # - If the name has multiple words, returns the first alphanumeric character from the first and last words.
  # - If the name has no letter nor number, returns its first two characters.
  # - Initials containing a wide character (see {WIDE_CODEPOINT_RANGES}) are
  #   reduced to their first character: two full-em characters would wrap on
  #   two lines inside the avatar circle instead of sitting side by side.
  #
  # @return [String] The initials extracted from the name.
  #
  # @example Single-word name
  #   user.name = "Alice"
  #   user.initials # => "AL"
  #
  # @example Two-word name
  #   user.name = "Alice Smith"
  #   user.initials # => "AS"
  #
  # @example Multi-word name
  #   user.name = "John Ronald Reuel Tolkien"
  #   user.initials # => "JT"
  #
  # @example Name with extra spaces
  #   user.name = "  Marie Curie  "
  #   user.initials # => "MC"
  #
  # @example Name with parentheses and question marks
  #   user.name = "Dr. John (Doe)?"
  #   user.initials # => "DD"
  #
  # @example Name with accented letters
  #   user.name = "Éclair Ça"
  #   user.initials # => "ÉÇ"
  #
  # @example Multi-word name with symbols
  #   user.name = "Mary-Kate O'Neil!"
  #   user.initials # => "MO"
  #
  # @example Name with only one letter
  #   user.name = "Q"
  #   user.initials # => "Q"
  #
  # @example Name with wide characters
  #   user.name = "居酒屋 ハイ スピリッツ"
  #   user.initials # => "居"
  #
  # @example Empty name
  #   user.name = ""
  #   user.initials # => ""
  def initials
    words = name.to_s.split.map { |word| word.gsub(/[^[:alnum:]]/, '') }
    words = words.compact_blank

    initials = case words.size
               when 0
                 name.to_s.strip.first(2)
               when 1
                 words.first.first(2).upcase
               else
                 (words.first.first + words.last.first).upcase
               end

    wide_initials?(initials) ? initials.first : initials
  end

  private

  # Whether any initial occupies a full em once rendered. Codepoints are
  # compared rather than matched with a regexp, so that a name tagged with
  # a binary encoding does not raise: its bytes never fall in these ranges.
  def wide_initials?(initials)
    initials.codepoints.any? do |codepoint|
      WIDE_CODEPOINT_RANGES.any? { |range| range.cover?(codepoint) }
    end
  end
end
