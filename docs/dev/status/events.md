# Status: events (Begivenheder)

Ported from `next-app/app/begivenheder/**` and its components, against
`.upstream/theta/backend/openapi.json`. Everything is tested against mocks only
(`test/features/events/`, 45 tests); nothing has been tried against a real
Theta server.

| Web page | Status | Notes |
|---|---|---|
| `/begivenheder` | ✅ | List (Kommende/Tidligere, cursor paging with "Vis flere", two columns when wide) and calendar (the whole month, every page of `GET /events?from=&to=`, titles in the days or dots when narrow, the chosen day's list). Loading, error and empty states. Groupless and public events come from the same list. `?opret=1` redirects to `/begivenheder/opret`. |
| `/begivenheder/opret` | 🟡 | Works: type (Personlig/Gruppebegivenhed), organizer group with "Vises som", co-organizing groups (admins only), name, date/from/to/"Slutter en anden dag", series (repeat + until, with upstream's range/one-date/52-date rules), place name, link, address search (`/places/search`) and a map pin (flutter_map + OSM), cover image (uploaded at save with scope `cover`/`event_cover`), description, FAQ (add/move/remove), and under "Avanceret": public switch with upstream's publicity rules and captions, open sign-up and its group, capacity, invite-only with question and invitation list (sent after create), co-editors on an edit. Missing-field notes, end-before-start, the past-start soft gate, discard confirmation, `Idempotency-Key` per body. **Partial:** the description is a plain text field (no `RichTextInput`: no mentions, formatting toolbar or drafts); the cover has no cropper/`squareAt`/krea flow; "+ Ny gruppe" (create a group from the form) is not offered; server field errors are shown as the API's message, not under each field. |
| `/begivenheder/[id]` | 🟡 | Works: cover, date, badges, time, series line, location (link via `locationHref`), address, seats, map with "Vis rute", "Arrangeret af"; RSVP (`can.rsvp`, `can.rsvpGoing`, withdraw by re-picking, `eventAtCapacity`/`membershipRequired`/`approvalRequired` errors), "Bliv også medlem af …" (`signupGroup.offerJoin`), invite-only request/pending/declined/withdraw, "Bliv medlem for at tilmelde dig" dialog (joins a group or sends to its page when it asks questions), removed-by-organisers note, anonymous and guest (unverified) sign-up form, sign-up page box for editors, description, FAQ, groups, "Deltagere" with Deltagere/Interesserede/Anmodninger/Fjernet tabs and upstream's who-may-see rules (signed-out, `readDiscussion`, invite-only), organisers' request admin (approve/decline one or many, decline message, "Godkend alligevel"), remove attendee (invite-only decline or groupless removal) and undo, inline discussion, share (copies the link: sign-up page while open sign-up runs), add to calendar (.ics saved via `file_picker`), mute/unmute, delete with confirmation or series scope dialog, `?fane=anmodninger`, `?rediger=info|details|groups`, `?tilmelding=…&velkommen=1` banner, 404 → host groups → members-only card or "ikke fundet", mark notifications read on open. **Partial:** edits open the whole form rather than editing a card in place; no right-hand `EventOrganizerGroups` column; the "Skriv" (DM) button on a request opens the person's profile (no DM opener in the app yet); signed out, the router sends you to login (see requests). |
| `/begivenheder/[id]/diskussion` | ✅ | The posts (`GET /events/{id}/posts`, paged), reactions, a composer (text, plus files where `can.commentWithAttachment`; uploads scoped to the discussion group or `{type: event}` for a groupless event; `Idempotency-Key`), "Tilmeld dig for at deltage i snakken" / closed states. Composer has no mentions or polls (plain text). |
| `/begivenheder/[id]/opslag/[postId]` | ✅ | Reads the post through `GET /events/{id}/posts/{postId}` (404 → "Opslaget findes ikke"), then shows it with `PostScreen` (imported, not edited). See requests: `PostScreen` reloads via `GET /posts/{id}`. |
| `/begivenheder/[id]/tilmeld` | 🟡 | Event summary, then the one action: anonymous form (with "Bliv også medlem", resend, fix address, closed/full/rate-limited errors), signed-in sign-up button (going, or interested when full), invite-only request, closed/full notes, guest form for unverified accounts. **Partial:** signed out, the app's router redirects to login before the page shows (see requests); no sticky bottom bar. |

## For later agents

- `lib/features/events/widgets/rsvp_button.dart` (`EventRsvpButton`) and
  `widgets/event_card.dart` (`EventCard`) can be reused by the feed (an
  `EventFeedCard`) and by a group's Begivenheder tab: `EventsApi.events(group: slug)`.
- `EventMap.showTiles = false` keeps widget tests off the network.
- Dates use `DateFormat(…, intlTag)` in local time; upstream formats event
  times in Europe/Copenhagen. Same result for a Danish device.
- Function messages still rendering `⟨…⟩` here: `format.dateAtTime`,
  `format.count`/`attendee`/`interested`/`member`, `cEvents.monthShort`/
  `posts`/`seriesRepeats`/`moreDates`/`repeatCapped`/`mapOf`,
  `cCalendar.dayNames`/`dayNamesShort`/`more`/`dayAndMonth`,
  `events.seats`/`goingTab`/`interestedTab`/`discussionTitle`/`alsoJoinGroup`,
  `eventSignup.*`, `eventAttendance.noteCount`/`noteLimit`/`questionLabel`,
  `eventAttendanceAdmin.*`, `eventFaq.*`, `eventOrganizers.addEditor`/
  `removeEditor`, `grouplessEvents.*`, `cEventMembersOnly.titleOne`/`bodyOne`,
  `auth.privacyNote`, `lib.icsSeeEvent`, `cProfile.memberSince`,
  `cGroupHeader.privacy`, `dmsCompose.sharedGroups`, `cSignIn.toSee`.
  `cCalendar.dayNames()` is read as a list once ported (until then intl's
  weekday names are used); `cEventMembersOnly.bodyOne` and `auth.privacyNote`
  are shown as `RichMsg` once ported (they are passed `RichSpan` /
  `RichSpan Function(String)` arguments).
