# Skins A: the studio shell and the skin picker

## Built

| What | Where | State |
|---|---|---|
| Studio shell (glass and paper skins) | `lib/app/studio/studio_shell.dart`, chosen in `HomeShell.build` | ✅ |
| Side menu ≥ 1080 px: brand with subtitle, Feed/Grupper/Beskeder/Notifikationer with unread counts (`me.badges`), the selected tab on the skin's tint, "Gruppegenveje" (favourite groups, else the first five, from `GET /groups?member=me&sort=personal`), "Alle mine grupper" → `/grupper/mine` (with the count when the first page held them all), Begivenheder at the bottom | same | ✅ |
| Compact icon rail 720–1079 px with tooltips (no group shortcuts, as in the prototype) | same | ✅ |
| Top bar: search field on `SkinControlSurface` with the ⌘K / Ctrl K hint → `/soeg`; Ctrl+K and ⌘K anywhere in the shell; the bell with the unread badge → the Notifikationer tab; the avatar → account menu | same | ✅ |
| Phones < 720 px: slim bar with the brand, search and avatar; the skin-themed bottom `NavigationBar` | same | ✅ |
| Kept from HomeShell: branches, badge timer, resume refresh, `tokenNotSaved` snackbar, the GlobalKey (tabs keep their state across breakpoints **and** across a live skin switch) | `lib/app/home_shell.dart` | ✅ |
| High contrast: bars and side menu solid, search field with a solid border | same | ✅ |
| `ProfileButton` → search + `AccountMenuButton`. Klassisk: the same bottom sheet as before. Glass/paper: a popup menu under a ringed avatar, same entries plus "Udseende" | `lib/app/nav.dart` | ✅ |
| Skin picker "Tema" above the existing appearance settings: a card per skin (illustration, or a drawn sketch for Klassisk; catalog skins with a colour stripe), name and description, check when selected, tap switches live, remove button for removable skins, high-contrast note | `lib/features/settings/skin_picker.dart`, `appearance_screen.dart` | ✅ |
| Skin catalog dialog: `fetchCatalog()` cards ("Forhåndsvis" / "Hentet"), a live preview of the skin, "Hent" (with progress and error), then "Hentet · Klar til brug." with "Brug dette tema" and "Fjern" | `lib/features/settings/skin_catalog_dialog.dart` | ✅ |
| Texts | `lib/l10n/app/studio.dart` (new); `SkinsAppMessages`, `CSiteHeaderMessages`, `FeedMessages`, `SettingsMessages`, `CommonMessages` reused | ✅ |

`StudioChrome` (`lib/app/studio/studio_chrome.dart`) is an inherited marker
around the tabs inside the studio shell; `ProfileButton` renders nothing
under it, because the shell's top bar already has search and the account
menu. **Areas B and C**: keep `const ProfileButton()` in your tab app bars;
in glass/paper skins it disappears by itself. `StudioChrome.of(context)`
tells a tab it is inside the studio shell (e.g. to drop an app bar title in
favour of `SkinPageHeading`).

## Tests

- `test/app/studio/studio_shell_test.dart`: Futuristisk and Tegneserie at
  400/900/1280 px without exceptions or overflow; favourites vs first groups;
  side menu, bell, group shortcut, "Alle mine grupper", Begivenheder, search
  field, Ctrl+K and ⌘K navigate; account menu entries; Klassisk keeps the
  `NavigationRail` shell and bottom sheet (no Ctrl+K); a live switch Klassisk
  ⇄ Futuristisk keeps the tabs' state; high contrast.
- `test/features/settings/skin_picker_test.dart`: all three built-ins at 400
  and 1280 px list five cards with the right one selected; a tap switches
  live (and is saved); Klassisk ⇄ studio choice; high-contrast note; the
  catalog previews, installs from the bundled catalog, uses and removes;
  no `SkinScope` → no card.
- `test/app/studio/studio_harness.dart`: fake Theta, the app's theme/desk
  wrapper, `CatalogBundle` (the bundled catalog served without real asset
  I/O, which would hang in a widget test).

## Left / requests

1. **Live switch between Klassisk and a glass/paper skin trips a debug
   assertion** (`Failed to interpolate TextStyles with different inherit
   values`) in every button on screen: a button's `Material` animates its
   text style from Klassisk's `labelLarge` (`inherit: false`) to the skin
   theme's `TextStyle(fontFamily: …)` (`inherit: true`). In debug the
   buttons briefly become error boxes (and the element tree can break); in
   release the switch just jumps. Fix in `lib/theme/skin_theme.dart`
   (coordinator's): build the `textStyle` of `filledButtonTheme`,
   `outlinedButtonTheme` and `textButtonTheme` from
   `base.textTheme.labelLarge!.copyWith(fontFamily: …, fontWeight: …,
   fontSize: …)` so they are `inherit: false` like Klassisk's. Until then
   the tests check that crossing works up to the choice, not the animated
   frames (comments in both test files).
2. **Two "Tema" headings** on Udseende: the skin picker
   (`SkinsAppMessages.heading`) and Theta's light/dark card
   (`SettingsMessages.themeHeading`). Suggest renaming the skin heading in
   `lib/l10n/app/skins.dart` (coordinator's), e.g. "Skin" / "Udseende i
   Priota". Also: in glass/paper skins the light/dark choice does not
   change Priota (it is still saved to the account for the web).
3. Not ported from the prototype: "Gemte opslag" in the side menu (Priota
   has no saved-posts page), pinning shortcuts from the menu (favourites are
   set on `/grupper/mine`), the feed's right column (area B).
4. The group shortcuts are read once when the full menu first shows and
   again on app resume; joining a group shows up after the next resume.
