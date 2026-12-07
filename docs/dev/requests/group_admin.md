# Requests from the group administration area

Changes to files this area may not edit. Each is worked around inside
`lib/features/group_admin/` for now.

## Core models (`lib/core/api/models.dart`)

- `Group`: parse `depth`, `subGroupCount`, `audience`, `ancestors`,
  `pendingCounts`, `hiddenTabs`, `moderationMode`, `whoCanInvite`,
  `allowAnonymousPosts`, `allowPublicPosts`, `sharePostsInChat`,
  `shareEventsInChat`, `customEmojisEnabled`, `customEmojisWhoCanAdd`,
  `documentsWhoCanUpload`, `applicationQuestions`, `sidebarCards`,
  `baseLocation`, `point`, and `viewerMembership.isInherited`.
  Workaround: the `GroupAdminFields` extension reads them from `raw`.
- A `Membership` model (the members list is used by groups and admin alike).
  Workaround: `Membership` in `group_admin/models.dart`.

## API client (`lib/core/api/api_client.dart`)

- A way to GET a non-JSON body with the session (e.g. `getBytes(path)`), for
  `GET /groups/{ref}/members/export` (CSV). Workaround:
  `exportMembersCsv` builds its own request from `uri()` and `imageHeaders`.

## Texts (`lib/l10n/theta/`, i18n agents)

- Import `next-app/experiments/messenger-import/messages.ts` as a module
  (`MessengerImportMessages`). Workaround: the strings the Messenger page
  uses are copied into `lib/l10n/app/group_admin.dart` (`messenger*`), with
  Theta's AGPL notice. Move them when the module exists.

## Shared widgets (`lib/ui/`)

- `Badge` (tones), `Segmented`/choice row, a settings switch row: in
  `group_admin/admin_frame.dart` as `AdminBadge`, `ChoiceRow`, `SwitchRow`.
- A widget that shows a function message whether it returns `String` or
  `RichMsg` (`MsgText`), and a `TimeAgo` helper using `CTimeMessages`
  (`timeAgo`): other areas will need both.
- `PlaceField` (area/address search + pin) for group settings and group
  creation; `RichTextInput` for the description; `QrDialog` for invite links.
  Not available, so settings has a pin-only map and a plain description
  field, and invitations has no QR.
- `PagedListView` and `DesktopRefreshButton` have inline Danish texts
  ("Her er ingenting endnu.", "Prøv igen", "Opdatér").

## Groups area

- The "Administrér" button on the group page should push
  `/grupper/<slug>/admin` for viewers with `can.moderate`; its badge can be
  `adminWaitingFor(group)` from `group_admin/overview_screen.dart`.
