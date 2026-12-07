import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';

/// Signs in with a session another flow started: a one-time code, a sign-up
/// code, an activation, a redeemed password reset, an event sign-up or a
/// launch-page confirm. [data] is the response's `data`, shaped as
/// `POST /sessions` answers (`AuthenticatedSession`: `{token, user, …}`).
///
/// WORKAROUND (docs/dev/requests/account.md): `AuthController` on this
/// branch has no public "adopt this token". This does what its `login` does
/// after `POST /sessions`, from outside: the token goes to the same secure
/// storage key, then the public fields, then `refreshMe` (the one public
/// method that notifies while signed in). Once `AuthController.adoptSession`
/// (main, e6d1618) is merged, the body becomes `auth.adoptSession(data)`.
Future<void> adoptSession(AuthController auth, Json data) async {
  final token = data['token'];
  final user = data['user'];
  if (token is! String || token.isEmpty || user is! Json) {
    throw ApiException(0, 'noToken', '');
  }
  try {
    await _storage.write(key: _tokenKey, value: token);
    auth.tokenNotSaved = false;
  } catch (_) {
    auth.tokenNotSaved = true;
  }
  auth.api.token = token;
  auth.me = Me.fromJson(user);
  auth.notice = null;
  auth.status = AuthStatus.loggedIn;
  // Re-reads /me and notifies: the router and the badges hear the session.
  await auth.refreshMe();
}

/// Signs in with a bare token (`SessionCredentials`, as `POST /registrations`
/// answers it): reads `GET /me` with it, then [adoptSession].
Future<void> adoptToken(AuthController auth, String token) async {
  final before = auth.api.token;
  auth.api.token = token;
  try {
    final res = await auth.api.get('/me');
    if (res.data is! Json) throw ApiException(0, 'noToken', '');
    await adoptSession(auth, {'token': token, 'user': res.data});
  } catch (_) {
    if (auth.status != AuthStatus.loggedIn) auth.api.token = before;
    rethrow;
  }
}

/// `AuthController._tokenKey` and its storage options, as
/// lib/core/auth/auth_controller.dart writes them.
const _tokenKey = 'theta_session_token';
const _storage = FlutterSecureStorage(
  mOptions: MacOsOptions(usesDataProtectionKeychain: false),
);

/// Only a path on this site may be where a sign-in lands; anything else is
/// the feed (upstream `app/login/redirect.ts`, `safeRedirect`).
String safeRedirect(String? redirect) {
  if (redirect == null || !redirect.startsWith('/')) return '/feed';
  final cleaned = redirect.replaceAll(RegExp(r'[\t\n\r]'), '');
  if (cleaned.startsWith('//') || cleaned.startsWith(r'/\')) return '/feed';
  final uri = Uri.tryParse(cleaned);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return '/feed';
  return cleaned;
}

/// Where a sign-in on this page goes on to: the router's `?next=`, or the
/// web's `?redirect=` (a link copied from the website).
String nextOf(GoRouterState state) {
  final q = state.uri.queryParameters;
  return safeRedirect(q['next'] ?? q['redirect']);
}

/// The raw `?next=`/`?redirect=`, or null when the page was opened plainly.
String? rawNextOf(GoRouterState state) {
  final q = state.uri.queryParameters;
  final raw = q['next'] ?? q['redirect'];
  return raw == null ? null : safeRedirect(raw);
}

/// "Log ind, og kom tilbage hertil" (upstream `lib/loginHref.ts`): the
/// sign-in on its own, with a way back to [redirectTo].
String loginHref(String redirectTo) => Uri(
  path: '/login/log-ind',
  queryParameters: {'next': redirectTo},
).toString();

/// "Opret konto" from a page: an invitation's own sign-up, or the open one
/// (upstream `signUpHref`).
String signUpHref(String pathname) {
  final link = RegExp(r'^/invitationer/link/([^/]+)/?$').firstMatch(pathname);
  if (link != null) return '/login/opret-konto?link=${link.group(1)}';
  final chat = RegExp(
    r'^/invitationer/samtale/([^/]+)/?$',
  ).firstMatch(pathname);
  if (chat != null) return '/login/opret-konto?samtale=${chat.group(1)}';
  final invite = RegExp(
    r'^/invitationer/(?!personlig/|messenger/|link/?$|samtale/?$)([^/]+)/?$',
  ).firstMatch(pathname);
  if (invite != null) return '/login/opret-konto?invite=${invite.group(1)}';
  return '/login/opret-konto';
}

/// Goes to [to] replacing the history (a signed-in page must not go back to
/// a form), if the screen is still there.
void goAfterSignIn(BuildContext context, String to) {
  if (!context.mounted) return;
  GoRouter.of(context).go(to);
}
