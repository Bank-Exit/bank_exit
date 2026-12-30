require 'test_helper'

class SocialUrlPrefixerTest < ActiveSupport::TestCase
  {
    'facebook' => 'https://facebook.com/osm',
    'x' => 'https://x.com/osm',
    'twitter' => 'https://x.com/osm',
    'instagram' => 'https://instagram.com/osm',
    'youtube' => 'https://youtube.com/osm',
    'tiktok' => 'https://tiktok.com/@osm',
    'telegram' => 'https://t.me/osm',
    'matrix' => 'https://matrix.to/#/osm',
    'linkedin' => 'https://linkedin.com/in/osm',
    'tripadvisor' => 'https://tripadvisor.com/Profile/osm',
    'odysee' => 'https://odysee.com/@osm',
    'crowdbunker' => 'https://crowdbunker.com/@osm',
    'francelibretv' => 'https://francelibre.tv/@osm',
    'nostr' => 'https://njump.to/osm'
  }.each do |platform, url|
    test "should build the #{platform} URL of a handle" do
      assert_equal url, SocialUrlPrefixer.call(platform, '@osm')
    end
  end

  # Platform, value => cleaned value
  [
    # Tracking parameters
    ['signal', '+33612345678?utm_campaign=test', '+33612345678'],
    ['session', 'ABCD1234KEY?utm_source=google', 'ABCD1234KEY'],
    ['matrix', 'foobar?utm_source=google', 'https://matrix.to/#/foobar'],
    ['matrix', '#room:matrix.org', 'https://matrix.to/#/#room:matrix.org'],
    ['matrix', 'matrix.to/#/@osm:matrix.org?via=matrix.org', 'https://matrix.to/#/@osm:matrix.org'],
    ['jabber', 'xmpp:osm@example.com?message', 'xmpp:osm@example.com'],
    ['unhandled', 'foobar?utm_source=google', 'foobar'],
    ['youtube', 'youtube.com/@osmfr?utm_source=foo&ref=bar', 'https://youtube.com/@osmfr'],
    # Protocol
    ['instagram', 'instagram.com/osmfr', 'https://instagram.com/osmfr'],
    ['x', 'https://x.com/osmfr', 'https://x.com/osmfr'],
    # Facebook profiles
    ['facebook', 'facebook.com/profile.php?id=42&utm_source=google', 'https://facebook.com/profile.php?id=42'],
    ['facebook', 'facebook.com/profile.php?utm_source=foo', 'https://facebook.com/profile.php'],
    # Twitter URLs
    [:twitter, 'twitter.com/osmfr?utm_source=foo', 'https://x.com/osmfr'],
    [:twitter, 'https://twitter.com/osmfr?utm_source=foo', 'https://x.com/osmfr'],
    # YouTube videos
    ['youtube', 'youtube.com/watch?v=abc123&utm_source=twitter', 'https://youtube.com/watch?v=abc123'],
    ['youtube', 'youtube.com/watch?v=abc%26utm_source%3Dfoo&utm_medium=email',
     'https://youtube.com/watch?v=abc%26utm_source%3Dfoo'],
    ['youtube', 'youtu.be/abc123?utm_campaign=foo', 'https://youtu.be/abc123']
  ].each do |platform, value, cleaned|
    test "should clean the #{platform} value #{value}" do
      assert_equal cleaned, SocialUrlPrefixer.call(platform, value)
    end
  end

  # The contacts are normalized again at each validation.
  %w[facebook x tiktok telegram matrix jabber odysee signal].each do |platform|
    test "should not change an already cleaned #{platform} value" do
      cleaned = SocialUrlPrefixer.call(platform, 'osm')

      assert_equal cleaned, SocialUrlPrefixer.call(platform, cleaned)
    end
  end

  test 'should return nil for a blank value' do
    assert_nil SocialUrlPrefixer.call('facebook', '')
  end

  test 'should recognize the URLs of the known social domains' do
    assert SocialUrlPrefixer.url_like?('facebook.com/osm')
    assert SocialUrlPrefixer.url_like?('twitter.com/osm')
    assert_not SocialUrlPrefixer.url_like?('example.com/osm')
  end

  test 'should know the prefix, other and legacy hosts of the platforms' do
    %w[facebook.com x.com youtube.com t.me linkedin.com francelibre.tv twitter.com youtu.be].each do |domain|
      assert_includes SocialUrlPrefixer.known_domains, domain
    end
  end
end
