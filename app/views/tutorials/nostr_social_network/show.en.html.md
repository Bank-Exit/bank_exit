[[Nostr]] is an open protocol on which decentralized social networks are built. Your posts are not stored by a company but broadcast to [[Relay|relays]], servers that anyone can run: if one of them deletes them, they remain available on the others. Your account, for its part, is just a pair of cryptographic keys that you alone control. This tutorial walks you through your first steps with **Snort**, a Nostr client that runs directly in the browser.

<%= video_embed(
url: "https://youtube.com/embed/yHMxIHuUu1w",
title: "Tuto NOSTR - decentralised, incensurable twitter!",
created_at: "2024-08-17"
) %>

{{toc}}

## Create your account on Snort

Go to [snort.social](https://snort.social) and click **Sign Up**. Signing up takes a few screens, and the steps are very similar on most other Nostr clients.

![Snort homepage](<%= image_path("tutorials/nostr-social-network/1_home.jpg") %>)

Start by choosing a username, then an avatar.

![Create account](<%= image_path("tutorials/nostr-social-network/2_create_account.jpg") %>)

![Choose picture](<%= image_path("tutorials/nostr-social-network/3_choose_picture.jpg") %>)

Snort then suggests selecting your interests and a few accounts to follow, so that your feed is not empty when you arrive.

![Select interests](<%= image_path("tutorials/nostr-social-network/4_select_interests.jpg") %>)

![Follow friends](<%= image_path("tutorials/nostr-social-network/5_follow_friends.jpg") %>)

Finally, you can hide some types of content from your feed, such as adult content or politics. All these choices can be changed later.

## An identity that belongs to you

You may have noticed: Snort asked for neither an email address nor a phone number. On Nostr, your identity comes down to two keys generated when you sign up. The public key, called [[npub]] after its first letters, is your identifier: it lets others find you and check that your posts really come from you. The private key, called [[nsec]], signs those posts and must stay secret.

This identity does not depend on Snort. You can import your private key into another Nostr app at any time and find your profile and follows there.

![Clean feed](<%= image_path("tutorials/nostr-social-network/6_clean_feed.jpg") %>)

## Explore your feed and follow profiles

Here is your news feed. To find people or topics, use **Search** in the menu, then click **Follow** on the profiles that interest you: their posts will now appear in your feed.

![Search content](<%= image_path("tutorials/nostr-social-network/7_search_content.jpg") %>)

![Follow profiles](<%= image_path("tutorials/nostr-social-network/8_follow_profiles.jpg") %>)

## Back up your private key

Before going any further, back up your private key: it is the only way to recover your account if you change devices or clear your browser. In the settings, click **Export keys** and write down the key shown, or the recovery phrase if Snort offers one.

![Export keys](<%= image_path("tutorials/nostr-social-network/9_export_keys.jpg") %>)

![Export keys confirmation](<%= image_path("tutorials/nostr-social-network/10_export_keys.jpg") %>)

> [!CAUTION]
> Nobody can reset a lost private key: without it, your account, contacts and messages are gone. Conversely, anyone who knows it can post in your name. Keep it offline and never share it.

## Edit your profile

You can complete your profile at any time by changing your picture, banner or description.

![Edit profile](<%= image_path("tutorials/nostr-social-network/11_edit_your_profile.jpg") %>)

## Publish your first note

On Nostr, a post is called a note. Click the **New note** button in the bottom-left corner, write your message in the window that opens, then confirm.

![Publish message](<%= image_path("tutorials/nostr-social-network/12_publish_message.jpg") %>)

![Publish message confirmation](<%= image_path("tutorials/nostr-social-network/13_publish_message.jpg") %>)

Your note is immediately broadcast to the relays Snort is connected to, and visible from any Nostr client.

![Message broadcasted](<%= image_path("tutorials/nostr-social-network/14_message_broadcasted.jpg") %>)

> [!NOTE]
> Assume that anything you publish on Nostr may stay online forever. A deletion request exists, but nothing forces relays to honor it, and a note can be copied to relays you do not know. This is what makes Nostr so resistant to censorship: keep it in mind before posting.

## Going further

To understand in detail how keys, relays and events work, read the article [Discover Nostr](<%= blog_path("nostr-protocol") %>). You can then try other clients with the same identity, such as Amethyst on Android, Damus on iPhone or Primal on the web and mobile.

## Useful links

- [Snort](https://snort.social)
- [Official Nostr website](https://nostr.com/)
