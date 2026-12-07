# Requests from the groups/feed area

Changes in files this area may not edit, and things other areas should know.

## Shared files

1. **`lib/ui/net_image.dart` — `UserAvatar` crashes on a null `name`.**
   `(name ?? '?').trim().isEmpty ? '?' : name!.trim()[0]` evaluates `name!`
   when `name` is null. Fix:
   `final n = name?.trim() ?? ''; final initial = n.isEmpty ? '?' : n[0].toUpperCase();`
   Until then the groups pages pass `name ?? ''` (or "Anonym").
2. **`lib/core/api/upload.dart` — uploads cannot be tested.** `uploadBytes`
   sends with `req.send()` (the global `http` client), not the `ApiClient`'s
   client, so a `MockClient` never sees it. Sending through the same
   `http.Client` would let areas test document, emoji and cover uploads.
3. **Move the Danish places dataset to core.**
   `lib/features/groups/locations_data.dart` + `locations.dart`
   (`lookupLocation`, `locationLabel`, `searchLocations`) are upstream's
   `lib/locations.ts`; events, profile and settings need them too. Suggest
   `lib/core/locations/`.
4. **`lib/core/api/models.dart` — `Group`:** worth parsing in core what every
   area reads: `hiddenTabs`, `ancestors`, `isFollowing`, `isFavourite`
   (`viewerMembership.isFavourite`), `viewerMembership.isInherited`,
   `subGroupCount`, `documentCount`, `customEmojis*`, `joinRequirement`,
   `pendingCounts`, `applicationQuestions`, `descriptionHtml`. The groups area
   reads them from `raw` (`GroupX` in `lib/features/groups/models.dart`).
   `Group.privacyLabel` is inline Danish: use `CGroupMessages.privacy(level)`.
5. **`lib/app/nav.dart` — `openGroup`** could pass the `Group` as `extra` when
   the caller has one; the group pages accept `extra: Group` to draw at once
   (`routes.dart` reads it).
6. **A QR package** (e.g. `qr_flutter`) for `/grupper/[slug]/inviter`'s QR
   dialog, and **`share_plus`** for "Del" (the web uses the system share
   sheet; Priota copies the link).

## Other areas

- **Posts:** `/grupper/:slug/skriv` should read `state.extra` as
  `{'text': String}` and prefill the composer (the Nyheder tab's "Del i en
  gruppe" hands over the article's address this way; the web uses the
  localStorage draft `theta:draft:post:{slug}`). `showPostActions` goes where
  `TODO(integration): showPostActions` stands in `lib/features/feed/feed_screen.dart`
  and `lib/features/groups/group_screen.dart`.
- **Events:** the group's events tab pushes `/begivenheder/<id>` and
  `/begivenheder/opret?gruppe=<groupId>`. For a place, `/kort/naal` returns
  `{'point': {'lat','lng'}|null, 'address': String?, 'token': String?}` via
  `context.push<Map<String, Object?>>(...)`.
- **Group admin:** the header's "Administration" pushes `/grupper/<slug>/admin`;
  members' "Se alle anmodninger" pushes `/grupper/<slug>/admin/anmodninger`;
  the welcome card's settings link is `/grupper/<slug>/admin/indstillinger`.
- **Reports/info:** the feed's feedback card pushes `/feedback`.
- **Settings:** `/grupper/opret`'s verification wall and the profile nudge
  push `/indstillinger/verificering`.
- **i18n:** called with these types — `feed.emptyHint(RichSpan Function(String))`
  and `cGroup.noDescriptionYet(RichSpan Function(String))` should return
  `RichMsg`; `cAdmin.requested(RichSpan)` and `cAdmin.viaEventSignup(RichSpan)`
  likewise; `tips.tips()` should return `List<String>`;
  `suspension.suspendedUntil(String)` / `suspendedUntilShort(String)` take a
  formatted date; `cSubGroupTree.alsoLeaves(List<String>)`.
