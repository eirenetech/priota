# Status: groups, feed and the group map

✅ done · 🟡 partial (what is missing) · ⏭️ skipped (why)

Everything below is tested against `MockClient` with JSON shaped like
`.upstream/theta/backend/openapi.json` (`test/features/groups/`, `test/features/feed/`).
Nothing has been tried against a real Theta server.

## Feed

| Page | Status | Notes |
|---|---|---|
| `/` | ✅ | Upstream only redirects to `/feed`; `lib/app/router.dart` already does. |
| `/feed` | 🟡 | Sorts (newest, recent_comments), infinite scroll, "Nye opslag" pill (polls page 1 with `ifChanged`), welcome card for members of no groups, profile nudge, empty and error cards, aside (tip of the day, feedback) from 1100 px. Missing: **WelcomePosts** (the two sign-up posts and the recommended-groups post, `/me/welcome`); the aside's **"Ændringer"** chip (it reads Theta's changelog file, no API); the frozen order is simplified (only page 1 is compared); `ChannelModeRedirect` (an experiment). The post "…" menu: `TODO(integration): showPostActions`. |
| `/feed/nyheder` | ✅ | Shown only when `me.enabledExperiments` contains `news`, otherwise goes to `/feed`. Chips, list, police/news cards, "Færre fra", settings (kommuner, outlets), share in a group (pushes `/grupper/<slug>/skriv` with `extra: {'text': url}`). The news texts are Priota's copy of upstream `experiments/news/messages.ts` in `lib/l10n/app/feed.dart` (that module is not in Theta's `lib/i18n/messages`, so the import did not bring it). |

## Groups

| Page | Status | Notes |
|---|---|---|
| `/grupper` | 🟡 | Search, sorts (recommended/largest/newest/nearest), public only, count, grid, Nærmest, map view (flutter_map, OSM, our own grid clustering, place and group sheets). Missing: URL query sync (`?view`, `q`, `sort`, `at`, `place`), map-anchored popovers (bottom sheets instead), the off-screen "nearest result" arrow. A "Mine grupper" button in the app bar replaces the web's side menu. |
| `/grupper/mine` | ✅ | Server order, local search, unread badges. Also a favourite star and a reorder mode (`PUT /me/group-order`), which upstream has in its side menu (Priota has no side menu). |
| `/grupper/opret` | 🟡 | Verification wall, start choice, quick form, the 8-step wizard with the kind presets, sub-group mode (`parent_group_id`, WhoChoice), rules, questions, tabs, chat, place (area search; a pin via `/kort/naal`), cover upload; the body matches upstream's `createGroupBody`. Missing: the image cropper (`squareAt`), inline map and address search (via `/kort/naal` instead), the wizard's per-step tips and "Brug forslaget" boxes, link texts on the invite step, one history entry per step. |
| `/grupper/[slug]` | 🟡 | Header (cover, admin cover change, parent link, meta, suspension banner, faces), tabs honouring `hiddenTabs`/`readContent`, group chat tab, "Administration" → `/grupper/<slug>/admin` for `can.moderate`; join, apply with questions, `joinHeld`, withdraw, leave with leave-preview, follow/unfollow, favourite, notification settings, report, share (copies the link), invite by e-mail; posts with sort, pinned in server order, welcome card, invite-people card, "Opret opslag" → `/grupper/<slug>/skriv`; lock card for non-readers; info column beside the posts from 1100 px; visited marks. Missing: inviting by **name** (needs the DM participant picker), "Send som besked" in the share menu, the `PostJoinPrompt` (inside the post card, posts area), the verification sheet (the "verify" buttons open Theta in the browser, where the app's session is not signed in). The post "…" menu: `TODO(integration): showPostActions`. |
| `/grupper/[slug]/om` | ✅ | Info column (description with "Vis mere", info cards, rules, facts) and the admins/moderators cards. Editing info cards (admin) is the admin agent's. |
| `/grupper/[slug]/medlemmer` | ✅ | Pending requests (moderators: 3 rows, approve/reject), search, own row first, bot, roles, suspension, inherited chip, show more, total. No skeleton rows, no focus moves after approve/reject. |
| `/grupper/[slug]/medier` | ✅ | Grid, lightbox with "Gå til opslag". Videos open in the browser (no `video_player` on Linux). |
| `/grupper/[slug]/dokumenter` | 🟡 | Folders, search, upload (`DocumentUploadScope`), new/rename/delete folder, replace/rename/move/delete document, copy link, empty states. Missing: uploading a whole folder, drag and drop. |
| `/grupper/[slug]/dokumenter/[id]` | ✅ | Detail, open file (browser), copy link, wrong-slug redirect, notFound. No in-app PDF preview. |
| `/grupper/[slug]/undergrupper` | ✅ | Simple and searchable lists, grandchildren links, create form with WhoChoice. |
| `/grupper/[slug]/emojis` | ✅ | List, search, delete (admins), add by upload or reuse, shortcode availability. The bead editor (`cPerler`) is skipped. |
| `/grupper/[slug]/inviter` | 🟡 | Invite link (create, fetch url), copy link and text, tips. Missing: QR code (no QR package), native share sheet (copies instead). |
| `/grupper/[slug]/begivenheder` | 🟡 | Upcoming/past, create → `/begivenheder/opret?gruppe=<id>`, rows → `/begivenheder/<id>` (events agent). Rows are list tiles, not upstream's `EventCard`; no "more dates" line. |

## Map

| Page | Status | Notes |
|---|---|---|
| `/kort/naal` | ✅ | Upstream is a page for their app's WebView that posts to the app. In Priota it is a picker that **returns its result**: `final r = await context.push<Map<String, Object?>>('/kort/naal?lat=..&lng=..[&mode=group&token=..]')` gives `null` (back) or `{'point': {'lat','lng'}|null, 'address': String?, 'token': String?}` (`token` only in `mode=group`). Address search (`/places/search`), area suggestions and outline in group mode. |
| `/kort/punkt` | ✅ | Static map at `lat`/`lng` with a pin; tap or "Vis rute" opens OSM directions in the browser. |

## For later agents

- The Danish places dataset (`lib/features/groups/locations_data.dart`, a
  Dart map token → (type, name, lat, lon) converted from upstream
  `next-app/lib/data/locations.json`; regenerate the same way when upstream
  changes it) and `locations.dart` (`lookupLocation`, `locationLabel`, `searchLocations`)
  are useful to events, profile and settings; see the request to move them.
- Map helpers in `explore_map.dart`: `osmTileLayer()`, `osmAttribution()`,
  `MapZoomButtons`, `kDenmarkCenter`; set `debugDisableMapTiles = true` in
  tests.
- `GroupFrame` (`group_frame.dart`) is how a group tab page gets the header
  and tabs; `GroupTab` lists the tabs and `groupTabs(group)` applies the
  visibility rules.
- Function messages are called with upstream's argument types; until the i18n
  agents port them they render `⟨…⟩`. JSX-returning ones (`feed.emptyHint`,
  `cGroup.noDescriptionYet`, `cAdmin.requested`, `cAdmin.viaEventSignup`) are
  passed `RichSpan`/`RichSpan Function(String)` and shown through
  `messageText`, which renders a `String` or a `RichMsg`.
