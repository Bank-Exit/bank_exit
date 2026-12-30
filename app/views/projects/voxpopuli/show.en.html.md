An association has to choose its next project, the owners of a building are torn between two quotes, a team wants to set the date of its next meeting. People often end up voting by show of hands, in front of everyone, or with an online poll without knowing what it records. With [Vox Populi](https://vote.libre-market.com), Bank-Exit's voting tool, you can organize an anonymous vote in which everyone takes part from their phone, without creating an account. This article covers how it works, what it guarantees and when a cardboard ballot box is still the better choice.

<p class="text-center"><%= link_to "Open Vox Populi", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## In the room or from a distance

In a meeting, the organizer projects the question on a screen. Participants scan a QR code, vote on their phone, and the results appear live. There is no app to install.

From a distance, a link is enough. Everyone votes when they can, until the vote closes. This works well for everyday matters, when bringing everyone together would be too much.

We designed it for associations, co-owned buildings, local councils, cooperatives, unions and schools, but nothing stops you from using it to pick a restaurant.

<%= image_tag @record.figure, alt: "A tablet shows the live results of a vote, next to the phones of two participants" %>

## Organizing a vote

Only the organizer needs an account. A nickname, an email address and a password are enough. They write the question, choose the voting method, then share the link or the QR code. To control who takes part, they can hand out invitation codes that only work once.

When the vote closes, Vox Populi produces a report together with its [[Hash|fingerprint]]. If someone changes the document later, the fingerprint no longer matches.

## Choosing the right way to vote

How votes are counted sometimes changes the result. Vox Populi therefore offers four methods:

- **Majority voting** is the best known: one person, one choice.
- **Approval voting** lets you tick every option that suits you. It is handy for settling on a date.
- **Majority judgment** means giving each proposal a grade.
- **Score voting** means giving points to each proposal.

The last two help to find the proposal that suits the most people when opinions are divided.

In every case, blank votes are counted separately.

## How anonymity is protected

An online vote has to resolve a contradiction: checking that you are entitled to vote, without knowing how you voted. Vox Populi uses blind signatures to do this. Imagine an envelope lined with carbon paper: it is stamped without being opened, and the stamp prints through onto the ballot. The server validates your ballot in the same way, without being able to link it to you. The technique follows a public standard, [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Nor do we record [[IP]] addresses, and the site uses no trackers.

## Open code

The [source code](https://gitlab.com/bank_exit/vox-populi) is public, under the free AGPL-3.0 licence. An organization that does not want to depend on anyone can [[Self-hosting|install Vox Populi on its own server]].

The service is free and funded by donations in cryptocurrency. The number of places available is limited, however.

## What to know before using it

Vox Populi is still a test version. In a vote open to anyone with the link, nothing yet guarantees that a person votes only once. If this matters to you, use the invitation codes. A public register of ballots, which would let anyone recount the votes, is planned but not available yet.

> [!WARNING]
> For a crucial decision, we ourselves recommend a physical ballot box and a count by hand.

## Going further

The best way to start is with a vote where nothing is at stake, such as where to have the next meal. You will soon see whether the tool suits your group, and your feedback will help us while the project is being tested.

## Useful links

- [Vox Populi](https://vote.libre-market.com)
- [The project's principles](https://vote.libre-market.com/principes)
- [Who is it for?](https://vote.libre-market.com/pour-qui)
- [Support the project](https://vote.libre-market.com/soutenir)
- [Source code](https://gitlab.com/bank_exit/vox-populi)
