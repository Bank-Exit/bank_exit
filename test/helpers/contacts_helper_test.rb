require 'test_helper'

class ContactsHelperTest < ActionView::TestCase
  { phone: 'Phone', email: 'Email', website: 'Website' }.each do |mode, title|
    test "should wrap the :#{mode} icon in its title" do
      icon = view.social_contact_icon(mode, title: title)

      assert_includes icon, %(<span title="#{title}">)
      assert_includes icon, '<svg'
    end

    test "should give the :#{mode} icon without title" do
      assert_includes view.social_contact_icon(mode, title: nil), '<svg'
    end
  end

  %i[
    session signal matrix jabber telegram facebook instagram twitter youtube
    odysee tiktok linkedin substack nostr simplex crowdbunker
  ].each do |mode|
    test "should give the :#{mode} icon as a monochrome SVG" do
      icon = view.social_contact_icon(mode, title: nil)

      assert_includes icon, '<svg'
      assert_includes icon, 'fill="currentColor"'
      assert_includes icon, '</svg>'
    end
  end

  %i[tripadvisor francelibretv].each do |mode|
    test "should give the :#{mode} icon as an SVG" do
      icon = view.social_contact_icon(mode, title: nil)

      assert_includes icon, '<svg'
      assert_includes icon, '</svg>'
    end
  end
end
