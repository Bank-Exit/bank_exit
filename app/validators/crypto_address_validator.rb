# The address must be one of the `coin` of the record: a payment sent to the
# address of another coin would be lost.
class CryptoAddressValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if CryptoPatterns.detect_type(value) == record.coin&.to_sym

    record.errors.add(attribute, options[:message] || :invalid_crypto_address)
  end
end
