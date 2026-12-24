module ContactsHelper
  # Contact modes displayed with a Lucide icon instead of an SVG logo.
  LUCIDE_CONTACT_ICONS = {
    phone: 'phone',
    email: 'mail',
    website: 'link'
  }.freeze

  def social_contact_icon(mode, klass: '', title: nil)
    icon_klass = "inline-flex w-5 #{klass}"
    image_klass = "inline-flex w-6 rounded-lg #{klass}"
    i18n_scope = 'activerecord.attributes.contact_way.roles'
    label = title.presence || t(mode.to_sym, scope: i18n_scope)

    case mode.to_sym
    when *LUCIDE_CONTACT_ICONS.keys
      icon = lucide_icon(LUCIDE_CONTACT_ICONS[mode.to_sym], class: icon_klass)
      title ? tag.span(icon, title: title) : icon
    when :session, :signal, :matrix, :jabber, :telegram, :facebook, :instagram, :twitter, :youtube, :odysee,
         :tiktok, :linkedin, :substack, :tripadvisor, :simplex, :crowdbunker, :francelibretv, :nostr, :linktree
      inline_svg_tag "contacts/#{mode}.svg", class: image_klass, title: label, alt: label
    end
  end

  def modal_title(contact)
    safe_join([social_contact_icon(contact.identifier, klass: 'w-12'), contact.title], ' ')
  end
end
