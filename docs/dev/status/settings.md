# Status: settings, profiles, search, notifications, reports, info

Owned folders: `lib/features/{settings,profile,search,notifications,reports,info}/`,
`test/features/<same>/`, `lib/l10n/app/settings.dart`.

Everything is tested only against `MockClient` fixtures shaped from
`.upstream/theta/backend/openapi.json`. Nothing has been run against a real Theta server,
MitID, a provider sign-in, a real upload or a real download.
`flutter test test/features/{settings,profile,search,notifications,reports,info}`
passes (128 tests), and `dart analyze lib test` is clean.

Function messages that the i18n agents have not ported yet still render as
`⟨module.key: args⟩`. Examples: `settingsAccount.nameHint`,
`cDelete.postsAndMessages`, `notifications.quoted`, `cTime.*`,
`notificationMenu.*`, `cSearch.*`, `settingsNotifications.inAppFor`/`hourOption`,
`decisions.*`. They are called with upstream's argument types.

Messages that upstream returns as JSX are shown with `MsgText`
(`lib/features/reports/widgets.dart`). It draws a `String` today and a
`RichMsg` once the port changes the return type. A link argument is passed as
`(String text) => RichSpan.link(text, href)`.

## Settings

| Page | | Notes |
|---|---|---|
| `/indstillinger` | ✅ | **Narrow window:** the menu on its own (upstream `SettingsMobileNav`). **Wide window (≥ 840 px):** Konto with the menu beside it, as the web redirects to `/konto`. "Eksperimentelt" appears only when `me.experiments` is non-empty. "Forbundne apps" appears only when `GET /me/connected-apps` is not a 404. |
| `/indstillinger/konto` | ✅ | **Profile details:** user id, name (with `nameHint` linking to `/profil/<id>`) and e-mail. **Picture:** "Skift profilbillede" uploads with `AvatarUploadScope`, then sends `PATCH /me {avatarUploadId}`. **E-mail change:** password, or a code to the current address for an account with no password, then the code sent to the new address. **Password change or choose:** the current password or an account code; at least 10 characters; the two entries must match. **Delete account:** `GET /me/deletion-preview` first. It is refused for the only admin of a group or the last site admin. Otherwise it asks for the password or a code, sends `DELETE /me`, then signs out locally. **Active logins:** `GET /sessions`; "Log ud" on every session except this one sends `DELETE /sessions/{id}`. Upstream's web has no such list, so its texts are Priota's own. |
| `/indstillinger/udseende` | ✅ | **Theme, text size, bold text, high contrast:** each is written with `PATCH /me`. A failed write is put back and the card shows "Noget gik galt". A field the server's `/me` lacks is not sent, as upstream. **Language:** `LocaleScope.of(context).setLocale`. **Sample card:** shown. **Not yet:** Priota does not apply theme, size, bold or contrast to its own look (requests file, item 1). |
| `/indstillinger/notifikationer` | ✅ | **Grid:** 9 categories × push / e-mail / in-app; messages have no in-app switch, as upstream. Each switch sends a single-field `PATCH`. **Other cards:** "Slå alle emails fra", Theta news, quiet hours, daily digest. **Groups with their own settings:** list, then a dialog with all of upstream's rules (`notification_settings_models.dart`), saved with `PUT /me/notification-preferences/groups/{ref}` and removed with `DELETE …/groups/{ref}`. **Push devices:** `GET`/`DELETE /me/push-subscriptions`. Upstream has no such list, so its texts are Priota's own. Priota has no push of its own, so the page always shows `pushInactiveNote`. |
| `/indstillinger/privatliv` | ✅ | **"Hvem kan skrive til dig":** `PATCH /me {dmSharedGroupsOnly}`. **Blocked people:** `GET /me/blocks`, unblock with `DELETE /me/blocks/{id}`; the list is Priota's own, as upstream has none. **Data export:** the export row with order, pending, ready and failed states, and the 409. The download streams `GET /me/data-exports/{id}/download` with the bearer token into Downloads, because the browser has no session. The intro's privacy link is still an unported function message. |
| `/indstillinger/forbundne-apps` | ✅ | `GET /me/connected-apps`, showing access chips and the grant date. "Fjern adgang" asks first, then sends `DELETE /me/connected-apps/{slug}`. A 404 shows the empty state. |
| `/indstillinger/verificering` | 🟡 | **Works:** status from `GET /me/verification` (MitID, verified by Theta, or not verified); removing MitID; joins held until verified, each with "Fortryd"; verified memberships (`/verification-providers`, `/me/verifications`, remove); the return notices; the why and what-we-keep cards. **Missing:** MitID and the provider sign-ins open theta.dk in the browser, which works only if the person is also signed in there. The meeting request ("Verificering uden MitID") is only a link to the web. |
| `/indstillinger/eksperimentelt` | ✅ | Cards for granted `news` and `calls`, each sending `PUT /me/experiments/{feature}` and then re-reading `/me`. Channel mode is left out, as in Theta's native app. The calls card's texts are in `SettingsAppMessages` because the i18n import does not read `experiments/calls/messages.ts`. |
| `/email-indstillinger/:token` | ✅ | Public, with no session needed; it has its own Scaffold. **Rows:** the 11 rows, each sending `PATCH /email-preferences/{token}`; the news row can only be turned off. **Bulk:** `POST …/unsubscribe`. **States:** a 404 shows "link invalid" with "Log ind"; other errors offer a retry. |

## Notifications

| Page | | Notes |
|---|---|---|
| `/notifikationer` (tab) | ✅ | **List:** the server's own text, paged by cursor; "Alle / Ulæste" uses `unreadOnly`. "Marker alle som læst" shows only while something is unread. **Opening:** tapping a row marks it read when `can.markRead` allows, then opens `openHref(n.href)`, falling back to `openPost`. **Row menu ⋯:** read or unread, delete, and "Vis mig mindre som dette", which uses `GET`/`PATCH /notifications/{id}/mute-options` and sends only what changed. Each action covers the row's `groupedIds`. **Pictures:** follow upstream. |

## People and search

| Page | | Notes |
|---|---|---|
| `/profil/:id` | 🟡 | **Shown:** cover, avatar, name, MitID or Theta badge, verification badges, bio, links, and shared groups with their roles. **Send message:** uses `GET /users/{id}/messaging`, then opens `/beskeder/<id>` or pushes `/beskeder/ny?til-id=<id>`. **Block and unblock:** in the ⋯ menu, using `can.block`/`unblock` and `/me/blocks`. **Own profile:** editing name, bio and links (`?rediger=1`), picture and cover upload, `?welcome=1`, and the MitID notices. **Missing:** location (upstream maps it with a local `locations.json` we lack), image cropping, and the "MitID ask" box. |
| `/forbind/:uid` | 🟡 | Upstream's consent step reads browser cookies at `/oidc/interaction/{uid}`, which a bearer token cannot reach. The page is a short native intro plus "Åbn i browseren". |
| `/soeg` | 🟡 | **Search:** `GET /search` with post, group, event, person and comment results, plus chips. `?q=`, `?type=` and `?gruppe=` work. The search waits 300 ms after typing, then shows hits in bold and "Vis flere". **Missing:** the URL does not follow typing. Upstream's retry without comments on older servers needs `ApiException.fields` (requests file, item 3). |

## Reports and decisions

| Page | | Notes |
|---|---|---|
| `/anmeld` | 🟡 | **Addresses:** all four upstream forms work: `?opslag=`/`?kommentar=` [`&gruppe=`], `?gruppe=`, `?samtale=&person=&bloker=1`, and a bad link. **Routes:** a group rules flag or an illegal-content report (6 categories), each with the 409 receipt, plus a group report and the person report flow. **Missing:** upstream's in-page "Anmeldt ✓" memory (the server's 409 still covers it) and the shared-group chips. |
| `/afgoerelser/:id` | ✅ | Built from `GET /notifications/{id}`: heading, reason, rule, notes, the removed excerpt, and the link into the thread or the "gone" line. |
| `/feedback` | 🟡 | **Works:** text plus images (upload scope `feedback`), the optional technical-info line, the server's error codes, a confirmation before discarding text, and the thank-you screen. **Missing:** voice mode (no recording package) and pasting images. Uploads are untested because `uploadBytes` uses its own HTTP client. |

## Info pages (all public, work signed out)

| Page | | How |
|---|---|---|
| `/om` | ✅ | Native from `AboutMessages`/`AboutFaqMessages`, with versions from `GET /meta`. The "Web" version row is left out. |
| `/om/anbefalet` | 🟡 | Native (`RecommendedMessages` plus weights from `/meta`). The typeset formula is replaced by its explanation and a link to the web page. |
| `/om/brugervejledning` | 🟡 | Native (`UserGuideMessages`, 7 guides, web/app switch, screenshots from app.theta.dk). The highlight rings on the screenshots are missing. |
| `/om/nyheder` | ✅ | Short native intro, then `openLink('https://app.theta.dk/om/nyheder')`. The changelog is read from server files upstream. |
| `/privatlivspolitik` | ✅ | Short native intro, then a web link. The legal text is written into the page upstream, not into a message module. |
| `/vilkaar-for-brug` | ✅ | Short native intro, then a web link (same reason). |
| `/tilgaengelighed` | ✅ | Short native intro, then a web link (same reason). |
| `/boernesikkerhed` | ✅ | Short native intro, then a web link (same reason). |
| `/hent-appen` | ✅ | Native (`GetTheAppMessages`), with the install options ordered by device. |

## For later agents

- **Shared frame:** the settings pages share `settings_frame.dart`: `SettingsScaffold`, `SettingsMenu`, `SettingsList`, `SettingsCard`, `SettingsAlert`.
- **Test harness:** `test/features/settings/harness.dart`, which the area's tests share. It provides `FakeTheta`, `pumpRoutes` and `pumpScreen`. An unknown push renders `pushed:<path>`.
- **Area helpers:** `lib/features/reports/widgets.dart` (`MsgText`, `TaskPage`) and `lib/features/info/widgets.dart` (`InfoPage`, `WebOnlyInfoPage`, `FaqText`) are helpers inside this area.
