require 'test_helper'

class NostrSignerTest < ActiveSupport::TestCase
  PRIVATE_KEY = '0000000000000000000000000000000000000000000000000000000000000003'.freeze
  PUBLIC_KEY = 'f9308a019258c31049344f85f89d5229b531c845836f99b08601f113bce036f9'.freeze
  EVENT_ID = '0000000000000000000000000000000000000000000000000000000000000000'.freeze
  SIGNATURE = 'e907831f80848d1069a5371b402410364bdf1c5f8307b0084c55f1ce2dca8215' \
              '25f66a4a85ea8b71e482a74f382d2ce5ebeee8fdb2172f477df4900d310536c0'.freeze

  test 'should derive the public key and produce the official BIP-340 signature' do
    signer = Nostr::Signer.new(private_key: PRIVATE_KEY)
    event = Nostr::Event.new(kind: 1, created_at: 0, tags: [], content: '')

    assert_equal PUBLIC_KEY, signer.public_key

    digest = ->(_original, _value) { EVENT_ID }
    stub_method(Digest::SHA256, :hexdigest, digest) { signer.sign(event) }

    assert_equal PUBLIC_KEY, event.pubkey
    assert_equal EVENT_ID, event.id
    assert_equal SIGNATURE, event.sig
  end

  test 'should serialize the event according to NIP-01' do
    event = Nostr::Event.new(
      kind: 30_023,
      pubkey: 'abc',
      created_at: 123,
      tags: [%w[t Bitcoin]],
      content: 'hello'
    )

    assert_equal [0, 'abc', 123, 30_023, [%w[t Bitcoin]], 'hello'], event.serialize
    assert_equal '[0,"abc",123,30023,[["t","Bitcoin"]],"hello"]', JSON.generate(event.serialize)
  end

  test 'should preserve special characters in the NIP-01 serialization' do
    content = "₿⚡🔒🟡\n\"quoted\" <strong>html</strong>"
    event = Nostr::Event.new(kind: 1, pubkey: 'abc', created_at: 123, tags: [], content: content)

    serialized = JSON.generate(event.serialize)

    assert_equal '[0,"abc",123,1,[],"₿⚡🔒🟡\n\"quoted\" <strong>html</strong>"]', serialized
    assert_equal content, JSON.parse(serialized).last
  end
end
