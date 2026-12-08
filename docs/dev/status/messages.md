# Status: messages (Beskeder, gruppechat)

Area owner files: `lib/features/messages/`, `test/features/messages/`,
`lib/l10n/app/messages.dart`. Ported from `next-app/app/beskeder/**`,
`components/ChatPostCard`, `lib/hooks/useConversation*.ts`,
`lib/api/messages.ts` and the native app's `mobile/src/dm/` notes.

Everything below is tested against a mock server only (`MockClient` with
bodies shaped like `.upstream/theta/backend/openapi.json`); nothing has been tried against
a real Theta login.

| Web page | Status | Notes |
|---|---|---|
| `/beskeder` | ✅ | Inbox and requests in one list (as the web). Alle / Ulæste (`?unreadOnly=`), name search (`?q=`, debounced, also read from the URL), message-text search (`GET /conversations/search`, "Søg længere tilbage"), rows with title rules, last line (Du:, group sender, attachment kind, left/rejoined/joined-via-link, missed call), unread badge/dot, muted mark, request chips; row ⋮: markér læst/ulæst, slå lyd fra (1/8/24 t/indtil), slå lyd til (…til 14.00), forlad. Blocked people (folded) with "Fjern blokering". Paging, pull to refresh, desktop refresh button, quiet 20 s refresh of the first page. 🟡 no three-pane desktop layout (list + thread + details side by side); a thread opens as a pushed page. |
| `/beskeder/[id]` | ✅ | Polling as upstream: newest page first, `?after=<anchor>` re-read with `?ifChanged=`, catch-up `?after=<last id>` while `hasMore`, one older stretch swept per tick (edits/deletions/reactions show), pace from `meta.pollAfterMs` (3 s fallback), stops when the app is hidden. Older pages `?before=<oldest>` (scroll or "Hent ældre beskeder"). `?besked=<id>` (a search hit) reads around the message, highlights it and pages newer. Bubbles: groups show sender + avatar per run, timestamps per run / 5 min, "redigeret", quotes ("Du svarede Anna" …), reactions (toggle, add, who reacted), attachments (`AttachmentsView`), post cards (`PostCardView`), system lines (left, rejoined, removed, added, renamed, joined via link), call lines (missed/unanswered/outgoing…), videos still processing (dimmed, "Sendes, når videoen er klar"). Message ⋮ / long press / right click: Reagér, Svar, Kopiér tekst, Reaktioner, Redigér (inline, Enter saves, Esc cancels), Slet (confirm), Anmeld. Composer only with `can.reply`; Enter sends (`SubmitOnEnter`), reply bar, attachments via `file_picker` + `ConversationUploadScope`, `Idempotency-Key` per send, `meta.sideEffects.conversationAccepted` re-reads the conversation. Read marker (`POST …/read`) on newest + on new reactions to mine, never on a request. Request gate: requestFrom, first message + "+N venter", sender facts (MitID/Theta-verified, member since, event) or shared-group chips, Acceptér / Afvis (confirm) / Anmeld (block preset). Header ⋮: lyd fra/til, opslagskort-push switch, navngiv, tilføj deltagere, markér ulæst, bloker/fjern blokering (1:1), anmeld (person picker in groups), forlad. `recipientReadOnly` note. Not-found / failed states. 🟡 no message drafts kept between visits, no mentions/rich editor (plain text field), only six quick emoji (no full picker), no lightbox of a message's images (opens via `AttachmentsView`), no "new messages" divider or ↓ jump button. |
| `/beskeder/ny` | ✅ | `?til-id=`, `?til-ids=`, `?opslag=` (post participants; opens their existing conversation; sends the post link after the note), `?gruppe=` (members, "Vælg alle", named after the group when all are picked). People search (`GET /users?messageableBy=me`, `includeSelf` for a note to self) with shared groups, "skriv lidt mere" when cut, error reasons. 1:1 lookup `GET /users/{id}/messaging` (existing → opens at once when prefilled; refused with `no_shared_group` / `recipient_setting`; request notice; recipientReadOnly), several `GET /conversations/with` (existing → "Gå til samtale"; left → "Deltag igen"), request notice for the newcomers. Nobody picked: "Opret og inviter" a group with a name, then the invite link. 🟡 an existing conversation is linked to, not drawn in place under "Til:" as on the web. |
| `/beskeder/send` | ✅ | "Send opslag/gruppe som besked": `?del=` only Theta's own `/opslag/N` or `/grupper/slug` (else "Linket kan ikke deles herfra."), `&blandt=` narrows to the group's members (refused when not an active member), recent people from the inbox (or the group's members), several people, lookup of the existing/left conversation (rejoin), message prefilled with the link, "Send til Anna", toast "Sendt til …". |
| `/beskeder/om/[id]` | ✅ | Face, title, names of a named group, participant count; group chat "Gruppechat for alle medlemmer af <link>" and "og N medlemmer mere — se alle"; shared groups line with links; participants with their shared groups and tenure ("Medlem i 1 år og 1 måned"), self row in groups; gone/deleted people; remove participant (`can.removeParticipants`, confirm); Tilføj deltagere dialog (people search, "Vælg alle fra <gruppe>", confirm "kan se alle tidligere beskeder" / requests / "Opret ny gruppechat i stedet", invite link); invite link: create, copy, replace (confirm), revoke (confirm), join count; revoke-only when full. Plus the native info screen's actions: mute options, opslagskort-push, rename, leave, rejoin (state `left`). 🟡 no QR code for the link (no QR package; request filed), no system share sheet. |
| `/gruppe-kanal` | 🟡 | Lists the viewer's groups; each opens its group chat. **Upstream this path is the channel-mode experiment** (`experiments/channels/`, a Slack-like stream of a group's *posts*, behind the `channels` grant); Priota uses it for the group's own chat (`GET /groups/{ref}/chat`) as briefed. The channel-mode stream itself is not ported (it is the groups/feed areas' content in another layout). |
| `/gruppe-kanal/[slug]` | 🟡 | `GET /groups/{ref}/chat` → the conversation (`ConversationScreen`); no chat: an admin (`can.create`) can turn it on (`PUT /groups/{ref}/chat`, confirm), others are told it has none; not a member / not found states. Same caveat as above. |
| Calls (`/conversations/{id}/calls`, `me/incoming-call`) | ⏭️ | Needs WebRTC. A call in the history shows its line (texts from the calls experiment, in `lib/l10n/app/messages.dart`) and "Opkald kan kun besvares på theta.dk eller i Thetas app." while one is running; a missed call is the inbox's last line. |
| ChatDock / MessagesDropdown (desktop pop-up chats, header dropdown) | ⏭️ | Shell-level (header) components; out of this area's files. |

## Texts

All UI text comes from Theta's modules: `DmsMessages`, `DmsBubbleMessages`,
`DmsComposeMessages`, `DmsMenuMessages`, `DmsReportMessages`,
`DmInviteMessages`, `StrangerDmsMessages`, `CUnreadMessages`, `CTimeMessages`,
`CAttachmentsMessages`, `CPostMessages`, `CSearchMessages`, `CProfileMessages`,
`GroupShareMessages`, `GroupsAdminMessages`, `GroupsMessages`,
`IllegalReportMessages`, `VerificationGateMessages`, `CommonMessages`.
Priota-only texts (Enter hint, Kopiér tekst, Reaktioner, call lines, group
chat empty states) are in `MessagesAppMessages` (`lib/l10n/app/messages.dart`).

Function messages are called with upstream's argument types; the JSX ones
(`mineExcerpt`, `requestFrom`, `groupChatFor`, `aboutToReport`) get a
`RichSpan` and their answer goes through `msgText`/`msgWidget`
(`participants.dart`), which accept a `String` or a `RichMsg`, so the area
compiles whichever way the i18n agents type them. Until they are ported they
render `⟨…⟩`; the widget tests match on those stand-ins with `textContaining`.

## For a later agent

- `ThreadController` (`thread_controller.dart`) is the thread's data and is
  unit-tested on its own; `ConversationScreen` only draws it.
- Core models are read through extensions in `models.dart`
  (`ConversationDetails`, `MessageDetails`) on `raw`; if core grows these
  fields, switch the extensions over.
- The v1 calls in `lib/core/api/theta_api.dart` (`conversations`,
  `messages`, `sendMessage`, …) are no longer used by this area.
- Attachment upload uses `uploadBytes`, which does not go through the
  injected HTTP client, so it is untested here; videos on a TUS host
  (`POST /uploads/video`) are not supported (see requests).
