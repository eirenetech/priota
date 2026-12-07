# Requests from the settings area for shared (read-only) files

## 1. `lib/main.dart`: apply the account's appearance

`/indstillinger/udseende` writes `theme`, `textSize`, `boldText` and
`highContrast` to the account with `PATCH /me`, then re-reads `/me`, but
nothing applies them yet. In `_PriotaAppState.build`, read
`widget.auth.me` (it already rebuilds on auth changes):

- `themeMode`: `light` → `ThemeMode.light`, `dark` → `ThemeMode.dark`,
  `system` or null → `ThemeMode.system`.
- `textSize`: wrap the router child in a
  `MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(f)))`, with
  `small` 0.875, `normal` 1.0, `large` 1.125 and `larger` 1.25. Multiply
  the device's own scale rather than replacing it.
- `boldText`: `MediaQuery.copyWith(boldText: true)` when set, or when the
  device already asks for it.
- `highContrast`: when set, or when `MediaQuery.highContrastOf` is true, use
  a high-contrast `ColorScheme` (`ColorScheme.highContrastLight` /
  `highContrastDark`, or the design phase's tokens) as `highContrastTheme`
  and `highContrastDarkTheme`, plus `MediaQuery.copyWith(highContrast: true)`.

Signed out, keep the device defaults. Upstream's web also remembers the look
per device (`lib/appearance.ts`) for before sign-in; a later step could keep
it in `SharedPreferences`.

## 2. `lib/app/nav.dart`: profile menu entries

`ProfileButton`'s sheet only has "Log ud". Please add these above it:

- "Profil": `UserAvatar` / `CSiteHeaderMessages` label, pushes
  `/profil/${me.id}`.
- "Indstillinger": `CSettingsSidebarMessages.settings`, `Icons.settings`,
  pushes `/indstillinger`.
- "Giv feedback": `FeedbackMessages.title`, pushes `/feedback`. Without it,
  `/feedback` can only be reached by URL, because Theta's bulb button has no
  counterpart here.
- "Om Theta": `AboutMessages.heading`, pushes `/om`.

Also take the hard-coded `'Profil'` tooltip and `'Log ud'` from
`CSiteHeaderMessages` / `CommonMessages.signOut`.

The search page `/soeg` is also not linked from anywhere. A search icon in
the tab app bars (or the rail) that pushes `/soeg` would expose it.

## 3. `lib/core/api/api_client.dart`: `ApiException.fields`

Upstream reads `error.fields[].{path,message}` on `validationFailed`:

- the wrong current password in the password, e-mail and delete dialogs;
- search retrying without comments on older servers.

Please parse `error.fields` into
`List<({List<String> path, String message})> fields` on `ApiException`. Until
then, those dialogs show the module's generic "check your password/code" text.

## 4. `lib/core/api/upload.dart`: testable uploads

`uploadBytes` sends through `req.send()`, not the `ApiClient`'s
`http.Client`, so a `MockClient` cannot answer it. As a result, avatar and
feedback image uploads are untested. Please send it through the same client,
for example by exposing a `send(BaseRequest)` on `ApiClient`.

## 5. `lib/core/util/format.dart`: locale-aware relative time

`relativeTime` is Danish only. The decision page and the notifications tab
use their own `cTime`-based helper, but a shared, locale-aware version would
serve every area.

## 6. Browser hand-off for MitID, provider sign-ins and OIDC consent

MitID (`/verificer`), the verification providers
(`/me/verifications/{slug}/start`) and the OIDC consent page (`/forbind/:uid`)
open theta.dk in the browser. That only works if the person is also signed
in there, because the app's bearer token does not carry over.

A shared way to hand the native session to the browser would fix this, for
example a one-time login link minted by the API, or a WebView that gets the
session cookie. It may need agreement with Os & Data.

## 7. Shared data: Danish locations and an image cropper

- Upstream's `lib/data/locations.json` and `locationLabel`, for the profile's
  location: shown on the profile and picked when editing it.
- Optional: an image cropper in `lib/ui/` for avatar and cover uploads.
