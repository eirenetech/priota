# Requests from the events area

Changes the events area needs in files it does not own. Each is worked
around inside `lib/features/events/` for now.

## auth: `/begivenheder` is a public path

`lib/features/auth/routes.dart` `publicPathPrefixes`: add `'/begivenheder'`.
Upstream, `/begivenheder`, an event's page and above all its sign-up page
`/begivenheder/[id]/tilmeld` open without an account (OSO-785: the sign-up
page exists for people who are not on Theta). The screens already handle a
signed-out viewer (anonymous sign-up form, "Log ind for at tilmelde dig",
"Log ind for at se …"), but the router redirects to `/login` before they show.

## posts: let `PostScreen` read an event post through its event

`/begivenheder/[id]/opslag/[postId]` reads the post with
`GET /events/{id}/posts/{postId}` and then shows `PostScreen(postId:,
initial:)`, which reloads it with `GET /posts/{id}`. Upstream reads an event
post only through the event route. If `GET /posts/{id}` refuses posts in a
groupless event's discussion, `PostScreen` needs a way to take a loader
(e.g. `PostScreen(load: () => api.eventPost(eventId, postId))`). Also, the
comment composer's attachments in such a discussion would need the upload
scope `{type: 'event', id: eventId}` (lib/hooks/useGrouplessEvent.ts).

## app: a way to open a DM with a user

`lib/app/nav.dart`: an `openDirectMessage(context, userId)` (or the messages
area's equivalent route). The organisers' "Skriv" button on an attendance
request opens the person's profile until then.

## core: `Me` fields

`lib/core/api/models.dart` `Me`: `firstName`, `lastName` and
`verification` (`MeVerification`: `isVerified`, `enforced`, …). The events
area reads them from `me.raw` (the guest sign-up form, the read-only-until-
verified rule).

## core: `PostCard.event` for event cards in the feed

`FeedEvent` in `lib/core/api/models.dart` has only title, start and place.
A feed `EventFeedCard` (with RSVP) needs the whole event on the post
(`id`, `rsvpSummary`, `myRsvp`, `can`). `EventRsvpButton` and `EventCard` in
`lib/features/events/widgets/` are ready to be used by the feed area.

## core: `eventTime` name

`lib/core/util/format.dart` exports `eventTime(DateTime)` (Danish only).
The events area has its own locale-aware `eventTime(context, t)` in
`event_format.dart`; a file importing both would clash. Consider renaming
the core one or moving it to the events area.

## i18n

- `cCalendar.dayNames` / `dayNamesShort` return arrays upstream; the
  generated typedef is `String Function()`. Please type them
  `List<String> Function()` (the calendar accepts either).
- `cEventMembersOnly.bodyOne(RichSpan group)` and
  `auth.privacyNote(RichSpan Function(String) policy, RichSpan Function(String) terms)`
  return JSX upstream: the events area passes those types and shows the
  result as a `RichMsg` once ported.
