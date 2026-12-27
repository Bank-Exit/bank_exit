require 'digest'
require 'json'
require 'schnorr'

module Nostr
  class Signer
    attr_reader :private_key, :public_key

    def initialize(private_key:)
      @private_key = private_key
      @public_key = Key.get_public_key(private_key)
    end

    def sign(event)
      raise ArgumentError, 'Event is not signable' unless event.signable?
      raise ArgumentError, 'Proof of work is not supported' if event.pow
      raise ArgumentError, 'Delegation is not supported' if event.delegation

      event.pubkey = public_key if event.pubkey.blank?
      raise ArgumentError, "Pubkey doesn't match the private key" unless event.pubkey == public_key

      event.id = Digest::SHA256.hexdigest(JSON.generate(event.serialize))
      event.sig = Schnorr.sign([event.id].pack('H*'), [private_key].pack('H*')).encode.unpack1('H*')
      event
    end
  end
end
