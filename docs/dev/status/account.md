# Status: the account area (sign-in, sign-up, onboarding, invitations)

Code: `lib/features/auth/`, `lib/features/onboarding/`,
`lib/features/invitations/`, Priota-only text in `lib/l10n/app/account.dart`.
Tests: `test/features/{auth,onboarding,invitations}/` (46 tests, `MockClient`
against the spec's shapes). Requests for core changes:
[docs/dev/requests/account.md](../requests/account.md).

✅ done · 🟡 partial (what is missing) · ⏭️ skipped (why)

**Verified only against mocks.** Nothing here has been run against a real
Theta (no account on the server): the request and response shapes follow
`.upstream/theta/backend/openapi.json`, and every call has a test of its path, method, body
and parsing.

## Sign in

| Page | | Notes |
|---|---|---|
| `/login` | ✅ | E-mail and password, or "Få tilsendt engangskode" (`POST /login-codes`, 202 for every address) → "Tjek din mail" → six digits → `POST /login-codes/redeem`. A code mailed less than 14 minutes ago is shown again rather than re-sent (`codeStillGood`). `invalidCredentials` (one sentence for a wrong password and an unknown address), `rateLimited`, others → "Noget gik galt". Lands on `?next=` (the router's) or `?redirect=` (the web's), through `safeRedirect`. The session-ended notice is shown. The language switch is in the app bar; the first-start question floats over the page. 🟡 The pitch (Theta's marketing beside the form) and the auto-submit of a saved login are not ported: Priota shows its own name and the "unofficial client" line instead. |
| `/login/log-ind?next=` | ✅ | The same form, with a way back to `next`; "Ny på Theta? Opret konto" goes to the page's own sign-up (`signUpHref`: an invitation's, an open link's, a chat link's). |
| `/login/kode` | ✅ | Redirects to `/login` with its query (as upstream). |
| `/login/link/:token` | ✅ | Redirects to `/adgang/:token` (as upstream). |
| `/adgang/:token` | ✅ | "Dette link virker ikke længere": login links are retired upstream; nothing is looked up. |
| `/login/forgot-password` | ✅ | `POST /password-resets`; always "if there is an account…"; only `rateLimited` is named. |
| `/u/password-reset/:token` | ✅ | Both fields must match and be ≥ 10; `POST /password-resets/redeem` signs in (other sessions revoked by the server); `gone` → "Linket er udløbet…", `validationFailed` → the server's message (see request 2). |
| The language question | ✅ | First start (`LocaleScope.answered` false): a card over `/login`, `/login/opret-konto`, `/login/forgot-password`, the open invitation pages and `/opret-faellesskab` with Dansk / Kalaallisut / English, each in its own name; `setLocale` saves it and, at the next sign-in, `LocaleController` writes it to the account. Top of a narrow window, bottom right of a wide one, never pushing the form. ✕ hides it for this run only (request 4). |

## Sign up

| Page | | Notes |
|---|---|---|
| `/login/opret-konto` | ✅ | Open sign-up: name, address, password (≥ 10) → `POST /signup-requests` → the code → `POST /signup-requests/redeem-code` signs in → `/feed`. `?link=` joins the open link's group afterwards (`/grupper/<slug>`, or back to the link page on any refusal); `?samtale=` joins the chat (`/beskeder/<id>`). `?invite=`: the invitation is read (`GET /invites/token`), the address is its own and read-only, `POST /registrations` with `inviteToken`; `requiresActivation` → "Tjek din mail" with the MitID step (and the verification rule from `GET /meta`); a session → signed in → `/profil/<id>?welcome=1`. Signed in as somebody else: "Log ud og opret konto" / "Bliv logget ind"; as the invited address: "Se invitationen". `conflict` → "e-mail taken" under the address; invitation refusals → the server's one sentence. 🟡 A `validationFailed` is said under the form, not under its field (request 2). |
| `/login/opret-konto/:token` | ✅ | Asks `activation-status` first (spends nothing): `usable` → choose a password → `POST /registrations/activate` signs in → `?next=`; `expired` → "Send et nyt link" (`activation-resend`, carrying `next`); `spent` → sign in (or "Fortsæt" when already signed in); `gone` → sign in / sign up again. A `gone` on submit asks again which. |
| `/u/activate-account/:token` | ✅ | Activates on arrival, signs in, `/feed`; `gone` and other failures in one sentence each. |
| `/tilmelding/:token?begivenhed=` | ✅ | A button, not a redirect (mail scanners). The event's title and time from `GET /events/<id>`; `POST /event-signups/redeem` signs in; `requestPending` → "Din anmodning er sendt"; `closed` → said, with the way on; otherwise on to `redirect`. `gone` with or without an event. |

## Onboarding

| Page | | Notes |
|---|---|---|
| `/velkommen` | ✅ | `GET /me/welcome` (inviter, recommended groups), `POST /me/welcome/seen` on show, "Søg i Theta" / "Udforsk grupper" / "Videre til forsiden". Once the rule has a date and the member is unverified: MitID first, kept groups and chats named (`GET /me/verification`), "Kig dig omkring først", "Har du ikke MitID?" (the meeting request in a dialog), "Hvorfor…?" (in a dialog). 🟡 A recommended group's "Bliv medlem"/"Ansøg" opens the group page (joining, questions and approval are the groups area's) instead of joining in the row; "Hent appen" (Theta's own app) is left out. |
| `/verificer?return=` | 🟡 | MitID runs through Theta's OIDC broker, which returns only to Theta's website or to Theta's own app (`theta://`), so the in-app flow cannot finish in Priota. The page says so, opens the website's `/verificer?return=` in the browser (`openLink`), and "Jeg er færdig: tjek igen" re-reads `GET /me/verification`; verified → `refreshMe`, `POST /me/verification/complete-held`, "Fortsæt" to `return` with `?mitid=verified`. "Verificering uden MitID": Theta's video meeting, `POST /me/verification-request {reason, consent: true}`, or the request already sent. Missing: the takeover step (`cprAlreadyBound` with `takeover`) happens on the website; needs an agreement with Os & Data to do in-app (docs/plan/frontend-port.md, Risici). |
| `/opret-faellesskab` | ✅ | Signed out: name, address (one address), group name, about, visibility (secret/private/public with its help) → `POST /group-creation-requests` with an `Idempotency-Key` kept per body → the code → `redeem-code` signs in → the share view (`/grupper/<slug>/inviter`). Resend, "Ret e-mail eller oplysninger", `invalidCredentials`, `rateLimited`. Signed in: "Opretter som", the group at once → its share view, or `groupCreationHeld` → "Ét skridt mangler" (MitID, the meeting, why); one kept on an earlier visit is shown again; verified with one kept → `complete-held` → on to it. |
| `/opret-faellesskab/bekraeft/:token` | ✅ | `preview` (spends nothing) → summary → "Opret gruppen" → `redeem` signs in → `redirect`; `gone` → "Start forfra"; `groupCreationHeld` → the held step. |

## Invitations

| Page | | Notes |
|---|---|---|
| `/invitationer/:token` | ✅ | `GET /invites/token`: picture, "Du er blevet inviteret til", inviter, description, parents also joined. Guest: "Log ind på Theta" (and back here); "Ny på Theta? Opret konto" unless the invitation names an existing account. Signed in: "Accepter invitation" / "Nej tak" (one answer per invitation), "Velkommen!" with the parents joined, "Invitation afvist". `joinHeld` → kept, with MitID; unverified while required → the MitID ask first; a kept join from an earlier visit is shown as kept. `gone` → "already used", other errors → "not valid", nothing about the group. `alreadyMember` → the way in. Signed in as somebody else: the server's refusal. |
| `/invitationer/link/:token` | ✅ | `GET /invite-links/token`; a member (`GET /groups/<slug>` `viewerMembership`) is told so, not joined again; "Bliv medlem" → `join`, `joinHeld` kept, `forbidden` → "Du har ikke adgang". A guest: sign in, or the open sign-up with `?link=`. Revoked and unknown are one screen. |
| `/invitationer/personlig/:token` | ✅ | `GET /personal-invite-links/token`: who invited and what they recommend. Signed in: the groups (each opens its group, as on `/velkommen`). Signed out: "Har du allerede en konto?", the inline sign-up (no password) → `…/registrations` → "Tjek din mail" for every address. 🟡 "Hent appen" left out. |
| `/invitationer/messenger/:token` | ✅ | `GET /messenger-claims/<token>`; signed in: "Bliv medlem og få beskederne" → `POST` → the chat or the group; signed out: the inline sign-up with the name guessed from the Messenger name. A used or undone link: the way to the messages, or to sign in. (Its texts come from upstream's `experiments/messenger-import/messages.ts`, not in the import: copied into `lib/l10n/app/account.dart`.) |
| `/invitationer/samtale/:token` | ✅ | `GET /conversation-invite-links/token`: the chat's name, inviter, how many are in it. Already in it → straight to `/beskeder/<id>`. "Gå med i samtalen" → `join` → the chat; `joinHeld` → the seat is kept, with MitID; `notFound` → dead link; `validationFailed` → "Samtalen er fuld". A guest: sign in, or the open sign-up with `?samtale=`. |
| `/inviter` | ✅ | "Inviter til Theta": the three steps and "Lav et invitationslink" when `me.can.invite`; my live links (`GET /me/invite-links`) with label/groups, sign-ups and date; "Kopiér link" asks `POST /me/invite-links/{id}/link` once, copies, and shows the URL; the notify switch (`PATCH`, put back on failure); "Deaktivér" with a confirmation (`DELETE`). 🟡 No QR code (`cQr`): no QR package in pubspec. |
| `/inviter/nyt-link?grupper=` | ✅ | Name (≤ 80), the groups it recommends from `GET /groups?member=me` (≤ 20; members-only sub-groups disabled with why), notify switch → `POST /me/invite-links` → the URL (`…/link`) to copy, or "you can copy it from Inviter til Theta". "Du kan ikke lave invitationslinks" without `can.invite`. 🟡 No QR. |

## For later agents

- **Sessions from other flows** go through `adoptSession` in
  `lib/features/auth/session.dart`. When `AuthController.adoptSession`
  (main, e6d1618) is merged, make that function one line (request 1).
- **Function messages** (`AuthMessages.codeSent`, `noMail`, `privacyNote`,
  `InvitationsMessages.nowMember`, …) are called with upstream's argument
  types (a JSX node → `RichSpan`, a render callback → `RichSpan
  Function(String)`, a list of names → `List<String>`, numbers as `int`) and
  their result is shown with `msgText(...)` / `msgPlain(...)` from
  `lib/features/auth/widgets.dart`, which take `Object?`: the calls compile
  whether a port returns `String` or `RichMsg`. Until ported they show `⟨…⟩`.
- `auth.noMail((text) => …)` passes its button word to the callback; the
  page shows the sentence and a "Send igen" button with that word (fallback
  `CAccountCodeMessages.sendAgain` before the port).
- `test/app_test.dart` expects the old inline error text
  `'Forkert e-mail eller adgangskode.'`; the page now says Theta's
  `AuthMessages.invalidCredentials`, `'Login fejlede. Tjek e-mailadresse og
  adgangskode.'`. Every other label it looks for is unchanged ('Log ind',
  'E-mail', 'Adgangskode', the `FilledButton` 'Log ind').
- Clipboard writes hang in widget tests unless `SystemChannels.platform` is
  mocked (see the `/inviter` test).
