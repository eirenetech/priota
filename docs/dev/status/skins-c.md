# Skins, area C: messages and the other screens

Branch `worktree-agent-a35f1813e7aa79d40`. Messages, notifications, events,
profile, search, settings (not Udseende or `skin_*`), group admin, sign-in
and sign-up, onboarding, invitations, reports and info pages in the glass
(Futuristisk, Nordlys) and paper (Tegneserie, Blommeklip) skins. Klassisk
looks and behaves as before: every change is behind `context.skin`, and all
the earlier tests pass unchanged (679 before, 769 now).

## Shared helpers (area C only)

`lib/features/settings/panels.dart`. The name avoids `skin_*`, which belongs
to the agent working on Udseende. In Klassisk each helper returns what the
page had before.

| Helper | What |
|---|---|
| `isStudio(context)` | a glass or paper skin |
| `barTitle(context, title)` | an app bar title in Klassisk, none in the skins, which use `SkinPageHeading` in the body |
| `pagePadding` / `listPadding` | the readable column, with room for panels in the skins |
| `PanelItem` | a list row as its own panel with a gap (SKINS.md rule 4); `selected` puts it on the tint |
| `PanelGroup` | rows or a form in one panel |
| `PanelCard` | a drop-in for a plain `Card(margin:, clipBehavior:, child:)` |
| `ClassicDivider` | a divider in Klassisk only |

These could move to `lib/ui/` later (see the requests below).

## Pages

| Area | Status | In the skins |
|---|---|---|
| `/beskeder` inbox | ✅ | No app bar. `SkinPageHeading("Beskeder")` carries the actions (new message, refresh, profile). Below 720 px: filters, then each row as a panel |
| two panes (≥ 720 px) | ✅ | Inbox panel on the left (one panel, selected row on the tint, name in the accent). The conversation in a panel on the right, or "Vælg en samtale for at læse den" |
| `/beskeder/:id` | ✅ | ≥ 720 px in a skin: the same two-pane screen with that conversation selected. A tap in the inbox pushes `/beskeder/<id>` from the tab, or *replaces* it when a conversation is already open. One page key (`beskeder-two-pane`) keeps the inbox in place. `router.state.uri` follows the selection. Below 720 px: the conversation is pushed, as before |
| conversation | ✅ | Bubbles: paper cut-outs without a fold (mine on the yellow tint, others on surface) or glass (mine on the violet accent tint, others translucent, asymmetric corners). System and call lines are quiet chips. The composer sits on its own panel (one column) or under a line in the right pane, with a filled round send button and the theme's field |
| request | ✅ | The opening message is a panel; the answer buttons are themed |
| new conversation, conversation info | ✅ | Heading; the info rows in one panel |
| `/beskeder/send`, group chats | ⏭️ | Theme only (no heading or panels yet) |
| `/notifikationer` | ✅ | No app bar. Heading "Notifikationer" (Theta's word, not the prototype's "Aktivitet") with the actions. Each row is a panel; unread rows sit on the tint |
| `/begivenheder` | ✅ | Heading. One column of panels: `SkinDateChip`, title, when, where, who is coming, badges, and the cover as a thumbnail (not below 520 px). The calendar sits in a panel |
| `/begivenheder/:id` | ✅ | `SkinHero` with the skin's illustration (date, title, time · place), then the cards as panels. The cover shows only when the event has one. The other event pages (form, signup) are ⏭️ theme only |
| settings | ✅ | `SettingsScaffold`: no title in the app bar. The page's `SkinPageHeading` comes from `SettingsList`. `SettingsCard` is a panel. From 840 px the menu is a panel on the left. `/indstillinger` on a narrow window: the heading over the menu panel. The e-mail preferences page has a heading and a panel |
| group admin | ✅ | `AdminGroupPage`: the title and group name become the heading once the page is allowed (`AdminHeading`, used by `AdminListView` and the settings page). `AdminCard` and the plain cards are panels. The moderation card keeps its own colour (Card theme) |
| login, sign-up, password, activation, onboarding, invitation landing pages | ✅ | `AuthPage`: `PriotaBrand` (with subtitle) over the step in a panel on the desk; a heavier `AuthHeading`. The login page drops its own "Priota" title in the skins |
| `/inviter` | ✅ | Heading, panels |
| profile | ✅ | No title in the app bar; the profile card and boxes are panels |
| search | ✅ | Heading; each hit is a panel |
| reports (`TaskPage`, decision) and info (`InfoPage`, get the app) | ✅ | Heading; the task, boxes and cards are panels |

Also fixed: the account page's "Skift profilbillede" row overflowed at
400 px with wide fonts (Klassisk too). The button is now `Flexible`.

## Tests

New tests under `test/features/`:

- `messages/skins_test.dart`: 1280 px two panes (selecting rows, the
  address, the inbox kept, a request on the right), a link straight to
  `/beskeder/5`, 740 px, and 400 px (pushed); Klassisk at 1280 still pushes.
- `notifications/skins_test.dart`, `events/skins_test.dart`,
  `settings/skins_test.dart`, `settings/skins_pages_test.dart` (profile,
  search, `/om`), `auth/skins_test.dart` (login and sign-up).
- The group admin smoke test now also runs in Futuristisk and Tegneserie.

Each runs in Futuristisk and Tegneserie at 400 and 1280 px with no
exceptions or overflow. The test harnesses (settings, events, auth, group
admin) take an optional `skin:`.

I also checked screenshots with the real fonts (inbox and conversation,
notifications, events, settings, login) in all three skins at both widths.
Those screenshots are not in git.

## Left to do

- `/beskeder/send`, group chat pages, the event form and signup pages,
  report form internals, onboarding's own cards: themed only, without
  headings or panels.
- The two panes sit on a page pushed over the tabs (`/beskeder/:id` is a
  top-level route). Until the studio shell also wraps top-level routes, the
  side menu is hidden while a conversation is open. See the request below.
- Group admin pages whose body is not `AdminListView` (only settings has
  been changed) get no heading in the skins.
- Some plain `Card`s with extra arguments (colour, elevation) are left to the
  Card theme.

## Requests (shared files)

1. **`lib/app/router.dart` / studio shell (area A):** `/beskeder/:id` is a
   top-level route, so the two-pane view covers the tabs and the side menu.
   Wrap the top-level routes in the studio shell too (as the prototype shows
   the side menu on every page). The alternative is a `ShellRoute` for
   `/beskeder` and `/beskeder/:id` inside the messages branch. That route
   would only be used in the skins, because Klassisk must keep pushing over
   the tabs.
2. **`lib/ui/`:** the helpers in `lib/features/settings/panels.dart`
   (`PanelItem`, `PanelGroup`, `PanelCard`, `barTitle`, `pagePadding`) would
   be useful to every area. Move them to `lib/ui/skin_page.dart` if the
   coordinator agrees.
3. No new texts were needed (`lib/l10n/app/skins_screens.dart` was not
   created). The two-pane placeholder uses Theta's `dms.pickConversation`.
