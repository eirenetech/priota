# Requests from the account area (sign-in, sign-up, onboarding, invitations)

Changes the account area needs in files it may not edit. Each has a
workaround in the area today; none blocks a page.

## 1. `AuthController.adoptSession(Json data)` (lib/core/auth/auth_controller.dart)

**Needed for:** every sign-in that is not `POST /sessions`: the one-time code
(`POST /login-codes/redeem`), the open sign-up code
(`POST /signup-requests/redeem-code`), activation
(`POST /registrations/activate`), a redeemed password reset, an event
sign-up confirm (`POST /event-signups/redeem`) and the launch page's code and
confirm link (`POST /group-creation-requests/redeem[-code]`). All answer the
`AuthenticatedSession` shape `{sessionId, token, expiresAt, user, …}`.

**Exactly this** (main already has it, commit e6d1618, which this branch
predates):

```dart
/// `POST /sessions` with e-mail (or username) and password.
Future<void> login(String login, String password) async {
  final res = await api.post('/sessions', body: {'login': login, 'password': password});
  await adoptSession(res.data as Json);
}

/// Signs in with a session another flow already started. [data] is the
/// response's `data`: `{token, user, …}` as `POST /sessions` returns it.
Future<void> adoptSession(Json data) async {
  final token = data['token'] as String?;
  final user = data['user'];
  if (token == null || user is! Json) {
    throw ApiException(0, 'noToken', 'Serveren sendte ikke et login-token tilbage.');
  }
  try {
    await _storage.write(key: _tokenKey, value: token);
    tokenNotSaved = false;
  } catch (_) {
    tokenNotSaved = true;
  }
  api.token = token;
  me = Me.fromJson(user);
  notice = null;
  status = AuthStatus.loggedIn;
  notifyListeners();
}
```

**Workaround now:** `adoptSession(auth, data)` in
`lib/features/auth/session.dart` does the same from outside: writes the token
under `theta_session_token` with the controller's storage options, sets the
public fields, and calls `refreshMe()` (the only public method that notifies
while signed in). Its limits: it writes to a fresh `FlutterSecureStorage`,
not to a storage injected into the controller; and if the `GET /me` inside
`refreshMe` fails, listeners are not notified (each page then navigates
itself). **After the merge, replace the body with `await auth.adoptSession(data);`**
(one line; the callers stay).

`adoptToken(auth, token)` beside it covers `POST /registrations`, whose
`session` is `SessionCredentials` (no `user`): it reads `GET /me` with the
token first.

## 2. `ApiException.fields` (lib/core/api/api_client.dart)

`validationFailed` answers carry `error.fields: [{path, code, message}]`
(spec `ErrorDetail`). Upstream shows the first field's message under its own
field (sign-up: `firstName`, `lastName`, `email`, `password`; the password
pages: the password rule). `ApiException` keeps only `code` and `message`.

**Wanted:** `final List<({String path, String message})> fields;` parsed from
`error.fields` (empty when absent), and likewise `error.takeover`
(`{maskedEmail, token}`, for MitID's `cprAlreadyBound`) if the MitID flow
ever runs in the app.

**Workaround now:** the server's top-level `message`, said under the form.

## 3. `?next=` and `?redirect=` (lib/app/router.dart)

The router sends a signed-out reader to `/login?next=…`; upstream's links
(and links copied from the website) say `?redirect=…`. The login pages read
both. The router's own "signed in on /login → go to next" reads only `next`,
and checks `startsWith('/')` only; upstream's `safeRedirect` also refuses
`//host`, `/\host` and tab/newline tricks (`safeRedirect` in
`lib/features/auth/session.dart` is a port). **Wanted:** the router to use
that function and to read `redirect` as well. Harmless today: GoRouter cannot
navigate off-site.

## 4. The language question: an "asked" without an answer (lib/core/locale_controller.dart)

Upstream's ✕ on the language card means "not now in this browser": Danish,
but no answer for the account. `LocaleController` has only `setLocale`, which
marks the device answered and (signed in) writes `PATCH /me {locale}`. So ✕
here only hides the card for this run of the app. **Wanted (optional):**
`Future<void> dismissQuestion()` that stores "asked" without an answer, so
the card stays away on the next start too.

## 5. Text in core that the account area shows

- `AuthController._sessionEnded` sets `notice = 'Du er blevet logget ud. Log
  ind igen.'` (Danish, inline); the login page shows it. Wanted: a code (or
  a bool) instead, so the page can say it in the reader's language.
- `ApiClient` network errors (`'Kunne ikke få forbindelse til Theta.'`) are
  inline Danish; the account pages show `AuthMessages.somethingWentWrong`
  for `network` instead.

## 6. A shared "MitID" entry (for the groups, messages and settings areas)

`/verificer?return=<path>` is the app's MitID page (it opens Theta's website
in the browser and re-reads `GET /me/verification` when the person comes
back). Other areas that meet `joinHeld` or `identityVerificationRequired`
can push it: `verifyHref(returnTo)` and `MitidButton(returnTo:)` in
`lib/features/onboarding/verification_widgets.dart`. If a shared widget is
preferred, those two belong in `lib/ui/`.
