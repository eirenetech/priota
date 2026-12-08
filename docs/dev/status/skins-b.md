# Skins B: feed, posts and groups in glass and paper

Area B of docs/plan/temaer.md. Everything skin-specific is behind
`context.skin`; Klassisk renders and requests exactly what it did (the
existing tests pass unchanged, and the new tests check that Klassisk shows no
panels, no studio pieces and makes no new API calls).

## Built

### Shared (lib/ui/)

| Piece | What |
|---|---|
| `lib/ui/skin_parts.dart` (new) | `SkinListItem` (a list row: divider in Klassisk, its own panel with a gap in skins), `SkinCard` (Card / panel), `SkinSectionTitle` ("Fra dine grupper" + control; nothing in Klassisk), `SkinSortButton` (sort menu on a control surface), `SkinActionButton` (the prototype's glass/paper action button), `SkinPhotoFrame` (pictures: rounded in glass, taped paper mat in paper), `skinChipStyle`, `skinSectionStyle`, `skinMutedStyle`, `skinListInset` |
| `PagedListView(skinPanels: true)` | opt-in: in glass/paper each item on its own `SkinPanel` with a gap and no dividers; default off, Klassisk ignores it. For other areas (notifications, conversations…) |
| `PostCardView` | skins: 43 px avatar, the group in bold over "author · time", section-style title, a divider over the reaction row, the "…" menu in the byline row |
| `ReactionBar` chips, `AttachmentsView` images | chips in the skin's fill/line/accent (square on paper); images in `SkinPhotoFrame` |
| `UserAvatar` | an ink ring in paper skins |

### Feed (`/feed`)

- `SkinPageHeading` with Theta's feed title (`FeedMessages.title`, "Feed")
  and "Nyt opslag" (asks which of the reader's postable groups, then opens
  `/grupper/<slug>/skriv`; an icon button under 365 px). The app bar keeps
  its buttons but no title; the sort moves beside "Fra dine grupper".
- Featured event: the next upcoming event (`GET /events?limit=4` via
  `fetchUpcomingEvents` in `feed_api.dart`, parsed as the groups area's
  `GroupEventItem`), label, title, date, "Se begivenhed" → `/begivenheder/<id>`;
  tape in paper. Only when there is an upcoming event.
- Posts, welcome card, profile nudge, error/empty cards and news cards on
  panels with gaps, no dividers. The new-posts pill, polling, news tab and
  welcome logic are unchanged.
- From 1180 px window width (and ≥ 900 px for the feed): the right column
  with "På kalenderen" (the next events after the featured one, `SkinDateChip`,
  "Alle begivenheder" → `/begivenheder`), "Fællesskaber at udforske"
  (`GET /groups?sort=recommended`, groups the reader is not in, glyph tile and
  member count, "Find grupper" → `/grupper`), then the tip and feedback
  cards (Theta's FeedAside) as panels. Klassisk keeps its 1100 px aside.

### Posts

- Post page: the post and the comment thread each on a panel; the comment
  box on a panel over the desk (Klassisk: the elevated bar); section-style
  title and comments heading; reaction chips in the skin.
- Write and edit post: the composer/editor on a panel.
- Dialogs and sheets follow the skin's theme (lib/theme/skin_theme.dart).

### Groups

- `/grupper` (explore): page heading; the cards become panel rows like the
  prototype's group list (`GroupGlyph` tile, name, members · privacy,
  description, member chip), one column, two from 1000 px.
- `/grupper/mine`: page heading with "Udforsk grupper"; each group a panel
  with a glyph tile and member count; also while reordering.
- Group page: cover, name, meta, buttons and faces on one panel, the tabs
  under it (current tab lit, not greyed), no divider; "Opret opslag", the
  invite card, the welcome card and `SectionCard` (sidebar, Om) as panels;
  posts on panels; the sort as `SkinSortButton`.

### Texts

`lib/l10n/app/skins_feed.dart` (`SkinsFeedMessages`): Fremhævet begivenhed,
Se begivenhed, Fra dine grupper, På kalenderen, Alle begivenheder,
Fællesskaber at udforske, Find grupper, Nyt opslag, the group question. Theta
has none of these words. Everything else uses Theta's texts.

### Tests

- `test/ui/skin_harness.dart`: `pumpSkinned` (skin theme + desk).
- `test/ui/skin_parts_test.dart`: `PagedListView.skinPanels` in three skins,
  `SkinListItem`, `SkinCard`, `SkinPhotoFrame`, the paper avatar ring,
  `SkinSortButton`.
- `test/features/feed/feed_skins_test.dart`: the feed in Klassisk,
  Futuristisk and Tegneserie at 400 and 1280 px without exceptions or
  overflow; studio pieces only in skins; right column only at 1280; no
  featured card without events; sort and "Se begivenhed"; "Nyt opslag".
- `test/features/posts/post_skins_test.dart`: post page in the three skins
  at both widths, post/comments/composer panels.
- `test/features/groups/group_skins_test.dart`: explore, my groups and the
  group page in the three skins at both widths.

## Left

- **SkinHero overflows at phone width** (fixed 230 px height; a two-line
  title or a wrapped date pushes the button out, also with larger text).
  The feed therefore uses its own `FeedFeaturedEvent`, a port of the
  prototype's `_FeaturedEvent` with a minimum height; it falls back to
  `SkinHero` only in high contrast. Fixing `SkinHero` (a `minHeight` instead
  of a fixed `SizedBox` height) would let the feed use it again.
- The prototype's "Mine grupper / Udforsk" chips, pin filter and "Senest
  åbnet" sort on one groups page: Priota keeps Theta's two pages
  (`/grupper` and `/grupper/mine`) and their controls, restyled.
- Group sub-pages other than Opslag (members, documents, media, events,
  subgroups, emojis) get panels where they use `SectionCard`, but their lists
  still have Klassisk dividers; they can switch to `SkinListItem` /
  `PagedListView(skinPanels: true)`.
- The prototype's per-group icons (tree, hammer, fork) have no source in
  Theta; `GroupGlyph` shows the group's square picture or its initials.
- On phones the explore page's controls do not scroll with the list (as in
  Klassisk), so the heading costs some height.
- Avatars in the paper skin keep Theta's photos (the prototype shows
  initials on coloured circles).
- Not checked by hand in the running app (studio shell from area A not in
  this branch); checked with widget tests and rendered screenshots at 400
  and 1280 px.
