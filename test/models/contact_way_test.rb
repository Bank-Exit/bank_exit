require 'test_helper'

class ContactWayTest < ActiveSupport::TestCase
  test 'should define its roles as an enum' do
    roles = %w[
      email phone website twitter facebook instagram tiktok youtube odysee crowdbunker francelibretv
      session signal telegram substack matrix jabber linkedin tripadvisor simplex nostr
    ]

    assert_matches define_enum_for(:role).with_values(roles), ContactWay.new
  end

  test 'should require a valid email address for an email' do
    contact_way = FactoryBot.build_stubbed(:contact_way, :email)

    assert_matches allow_value('foobar@example.com').for(:value), contact_way
    assert_not_matches allow_values(nil, 'foobar', 'https://example.com').for(:value), contact_way
  end

  test 'should require a valid URL for a website' do
    contact_way = FactoryBot.build_stubbed(:contact_way, :website)

    assert_matches allow_values('https://example.com', 'http://example.com', 'example.com', 'example.com/index.html',
                                'foobar.example').for(:value), contact_way
    assert_not_matches allow_values(nil, 'foobar', 'foobar@example.com').for(:value), contact_way
  end

  test 'should accept a SimpleX identifier or link' do
    assert_matches allow_values('123456', 'https://simplex.chat/123456').for(:value),
                   FactoryBot.build_stubbed(:contact_way, :simplex)
  end

  # Roles whose value is not turned into an URL by {SocialUrlPrefixer}.
  %i[substack nostr simplex].each do |role|
    test "should accept a handle or an URL for #{role}" do
      assert_matches allow_values('foobar', 'https://example.com', 'http://example.com').for(:value),
                     FactoryBot.build(:contact_way, role)
    end

    test "should reject a script URL for #{role}" do
      assert_not_matches allow_values(
        'javascript:alert(1)', 'JavaScript:alert(1)', " \tjavascript:alert(1)",
        "java\tscript:alert(1)", "java\nscript:alert(1)",
        'data:text/html,<script>alert(1)</script>', 'vbscript:msgbox(1)'
      ).for(:value), FactoryBot.build(:contact_way, role)
    end
  end

  ['https://example.com', 'xmpp:foo@example.com', '@foobar'].each do |value|
    test "should consider #{value} as a safe link" do
      assert_predicate FactoryBot.build(:contact_way, value: value), :safe_link?
    end
  end

  test 'should not consider a javascript URL as a safe link' do
    assert_not_predicate FactoryBot.build(:contact_way, value: "\u0000 java\tscript:alert(1)"), :safe_link?
  end
end
