# Status: group administration (`group_admin`)

Ported from `next-app/app/grupper/[slug]/admin/**` (upstream @ b9a0257e) and
the components those pages use. Every page loads the group by the slug in its
URL (`AdminGroupPage` in `admin_frame.dart`), checks the capability the page
demands (`can.moderate` or `can.administer`, as upstream's routes do), and
shows a plain "no access" with a button back to the group when the viewer
may not be there. Upstream redirects to the group instead.

Tested only against `MockClient` with spec-shaped JSON
(`test/features/group_admin/`: API calls, a widget test per page at 1200
and 400 px, interaction tests for the overview, requests, members,
moderation, settings and tabs). Nothing was tried against a real server.

| Page | Status | Notes |
|---|---|---|
| `/grupper/:slug/admin` (overview) | ✅ | The four sections filtered by `can.*`, Massepost only for a top-level group with sub-groups, Undergrupper only where sub-groups are possible, Bot/Messenger only when `GET …/bot` / `GET …/messenger-import` succeed (asked only of administrators). Waiting counts from `pendingCounts`. `adminWaitingFor(group)` is exported for the groups area's "Administrér" badge. |
| `/admin/anmodninger` | ✅ | `AdminQueue`: approve, reject, ban (with a confirm, which upstream lacks), "approve all" one by one with 404/409 counted as already answered, application answers, the event the request came through. |
| `/admin/bot` | ✅ | Create/edit name and persona, on/off switch, tools, recent attempts with transcripts (`BotTranscript`). A group outside the experiment (404) gets "no access". |
| `/admin/faner` | ✅ | `hiddenTabs` switches (Undergrupper only where sub-groups are possible), group emoji on/off and who may add. Saved as flipped (`SettingSaves`, upstream `useSettingSaves`). |
| `/admin/gruppechat` | ✅ | Chat on (confirm) / off (fresh message count, then type the group's name when it has messages), share posts/events in chat. |
| `/admin/indstillinger` | 🟡 | Done: name, description, info cards (text kind, reorder, list cards kept in place: `withListCards`), cover upload (`RawUploadScope({'type': 'cover', 'id': groupId})`) and removal, privacy with warning, sub-group who-choice with `audienceChangeRemovesMembers` → `audience-preview` → named list → `confirmRemovals`, requires approval, anonymous/public posts, who may upload documents, rules editor (`/groups/{ref}/rules`: add, edit, reorder, delete with confirm), application questions (max 5), move standalone / under another group with `move-preview`, delete group (type the name). Missing: the description is a plain multi-line field, not `RichTextInput`; the place field has no area/address search (only the saved area is shown, a pin can be set on an OpenStreetMap map, or the place removed); no cover crop (`squareAt`); no unsaved-changes guard/bar. |
| `/admin/invitationer` | 🟡 | Open link (create + copy, copy, delete with confirm, join count, also-joins), invite by name (`GET /users?sharedGroupsOnly=true`) or e-mail with `Idempotency-Key`, pending invitations (resend, copy link, delete with confirm), who may invite (non-public, non-members-only groups). Missing: the QR code dialog. |
| `/admin/massepost` | ✅ | Title/message, filter by minimum members and postcode prefixes over the whole tree (`?ancestor=`), `Idempotency-Key` per message, progress polled with `?ifChanged=` until `pollAfterMs` stops, history with "follow". |
| `/admin/medlemmer` | ✅ | Sections (active / waiting / removed), search (also `?search=` from the spam page), role picker (server errors such as `lastAdmin` shown as the server words them), badges, bots, suspend / expel / ban / lift with reason and `removal-preview`. CSV export downloads with the session token and saves through the system save dialog (a browser would not be signed in). |
| `/admin/messenger` | 🟡 | Done: gating (experiment off → "not switched on"; non-admin → "only admins"), create/open the group chat, a running import, a done import (summary, names, undo with confirm), a failed import (discard). Not ported: the import wizard (choosing a Facebook/Messenger export, parsing it in the client, matching authors to members, uploading in portions, committing) and re-linking names after import. It is ~1 100 lines of parsing and upload logic in upstream's `experiments/messenger-import/`; the page links to the web page for it. Its texts are Theta's, but the import does not cover `experiments/`, so they sit in `lib/l10n/app/group_admin.dart` for now. |
| `/admin/moderering` | ✅ | Moderation mode (administrators switch it, with confirm; moderators read it), own "notify on reports" (hidden with an explanation for an inherited admin without a row), the flag queue by status tab (`?fane=` honoured), each flag with reporter, rule, reason, reported content or saved copy, "show in context", review line; verdicts keep / hide / delete (delete confirms) with an optional cited rule and note; `conflict` → "already handled". The group's word list (add, remove; `conflict` → "already listed") is on this page, as upstream has it. Content bodies are shown as plain text (HTML stripped); attachments are not previewed. |
| `/admin/spam` | ✅ | Upstream's "spam" page is the **reported direct messages** queue (`/groups/{ref}/dm-reports`, `DmReportQueue`), not the banned words (those are on Moderering). Status tabs, messages with picture descriptions, mark handled / dismiss with a note, "see member" → Medlemmer with `?search=`. A site admin may open it (`me.can.administerSite`), as upstream allows. |
| `/admin/statistik` | 🟡 | Intro, the four numbers, members-over-time and activity charts (a plain painter, not recharts), the sub-group table. Missing: the sub-group map (`GroupExploreMap`, `GroupCount unplaced`). `notFound` sends the viewer back to the group, as upstream. |
| `/admin/undergrupper` | ✅ | Sub-groups newest first, create one with the who-choice (`WHO_PAIRS`) and an `Idempotency-Key`. A bottom-level group without sub-groups goes to the overview, as upstream. Moving a group is on Indstillinger (`MoveSection`), where upstream has it. |

## For later agents

- `admin_frame.dart` has the shared pieces: `AdminGroupPage`, `MsgText`
  (renders a function message whether it returns `String` or `RichMsg`),
  `timeAgo` (upstream `TimeAgo` with `CTimeMessages`), `memberCountLabel`,
  `formatCount`, `PagedItems`, `ChoiceRow`, `SwitchRow`, `AdminBadge`.
- Function messages are called with upstream's argument types; a JSX argument
  is passed as a `RichSpan` (`timeAgoSpan`, `RichSpan.link`, `RichSpan.bold`).
  Until the i18n ports land many lines render `⟨module.key: …⟩`.
- The group fields the core `Group` model lacks are read from `raw` through
  the `GroupAdminFields` extension in `models.dart`.
