class ProfessionalDecorator < ApplicationDecorator
  # Returns the initials of a name, using only letters and numbers.
  #
  # - Non-alphanumeric characters (e.g., punctuation, symbols) are removed before processing.
  #   Letters and numbers of every script are kept, accented ones included.
  # - If the name has only one word, returns the first two alphanumeric characters, uppercased.
  # - If the name has multiple words, returns the first alphanumeric character from the first and last words.
  # - If the name has no letter nor number, returns its first two characters.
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
  # @example Empty name
  #   user.name = ""
  #   user.initials # => ""
  def initials
    words = name.split.map { |word| word.gsub(/[^[:alnum:]]/, '') }
    words = words.compact_blank

    case words.size
    when 0
      name.strip.first(2)
    when 1
      words.first.first(2).upcase
    else
      first_letters = words.first.first + words.last.first
      first_letters.upcase
    end
  end
end
