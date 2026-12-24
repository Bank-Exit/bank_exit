module CryptoPatterns
  # The second form is the one of the Taproot (`bc1p`) and of the long SegWit
  # (`bc1q`) addresses, always 62 characters long.
  BITCOIN_ADDRESS_REGEX   = /\A((bc1(?!p)|1|3)[a-zA-HJ-NP-Z0-9]{25,39}|bc1[pq][ac-hj-np-z02-9]{58})\z/
  LIGHTNING_INVOICE_REGEX = /\Alnbc[0-9a-zA-Z]{10,}\z/
  MONERO_ADDRESS_REGEX    = /\A(4[1-9A-HJ-NP-Za-km-z]{94}|4[1-9A-HJ-NP-Za-km-z]{105}|8[1-9A-HJ-NP-Za-km-z]{94})\z/
  JUNE_KEY_REGEX          = /\A[A-Za-z0-9]{42,55}\z/

  # First characters of the addresses, shown to help filling them. The June keys
  # have none.
  PREFIXES = {
    bitcoin: %w[bc1q bc1p 1 3],
    monero: %w[4 8],
    lightning: %w[lnbc]
  }.freeze

  # Shortened examples, not valid by themselves.
  EXAMPLES = {
    bitcoin: 'bc1qw508d6qejxt…',
    monero: '48dHfnvZ1NYJNTF…',
    june: '6kUoMgMZzptzKq5…',
    lightning: 'lnbc1pvjluezsp5…'
  }.freeze

  def self.detect_type(value)
    case value
    when BITCOIN_ADDRESS_REGEX
      :bitcoin
    when LIGHTNING_INVOICE_REGEX
      :lightning
    when MONERO_ADDRESS_REGEX
      :monero
    when JUNE_KEY_REGEX
      :june
    end
  end
end
