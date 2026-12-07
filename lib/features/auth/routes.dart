import 'package:go_router/go_router.dart';

import 'package:priota/features/auth/event_signup_screen.dart';
import 'package:priota/features/auth/login_screen.dart';
import 'package:priota/features/auth/password_screens.dart';
import 'package:priota/features/auth/session.dart';
import 'package:priota/features/auth/signup_screen.dart';

/// Paths a signed-out person may open (everything else redirects to /login).
/// Prefixes: '/login' covers '/login/kode' etc.
///
/// The account area's public pages: `/login/…`, `/u/password-reset/…`,
/// `/u/activate-account/…`, `/tilmelding/…`, `/adgang/…`, `/invitationer/…`
/// (all five kinds) and `/opret-faellesskab` (with `/bekraeft/…`).
/// `/velkommen`, `/verificer`, `/inviter` are for a signed-in member only.
const publicPathPrefixes = <String>[
  '/login',
  '/u/',
  '/tilmelding',
  '/adgang',
  '/invitationer',
  '/opret-faellesskab',
  '/email-indstillinger',
  '/om',
  '/privatlivspolitik',
  '/vilkaar-for-brug',
  '/tilgaengelighed',
  '/boernesikkerhed',
  '/hent-appen',
  // An event page and its sign-up work signed out (anonymous sign-up).
  '/begivenheder/',
];

/// The query string to carry on a redirect (`/login/kode?next=…`).
String _withQuery(String path, GoRouterState state) =>
    state.uri.hasQuery ? '$path?${state.uri.query}' : path;

/// The `auth` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `auth` area; lib/app/router.dart includes this list.
final List<RouteBase> authRoutes = [
  GoRoute(
    path: '/login',
    builder: (context, state) => LoginScreen(next: rawNextOf(state)),
  ),
  GoRoute(
    path: '/login/log-ind',
    builder: (context, state) =>
        LoginScreen(next: rawNextOf(state), fromPage: true),
  ),
  // The code login is /login's own "Tjek din mail" step now (OSO-1056).
  GoRoute(
    path: '/login/kode',
    redirect: (context, state) => _withQuery('/login', state),
  ),
  // Login links are retired: the page that says so.
  GoRoute(
    path: '/login/link/:token',
    redirect: (context, state) =>
        '/adgang/${Uri.encodeComponent(state.pathParameters['token']!)}',
  ),
  GoRoute(
    path: '/login/forgot-password',
    builder: (context, state) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: '/login/opret-konto',
    builder: (context, state) {
      final q = state.uri.queryParameters;
      return SignupScreen(
        invite: q['invite'],
        link: q['link'],
        samtale: q['samtale'],
      );
    },
  ),
  GoRoute(
    path: '/login/opret-konto/:token',
    builder: (context, state) => FinishSignupScreen(
      token: state.pathParameters['token']!,
      next: rawNextOf(state),
    ),
  ),
  GoRoute(
    path: '/u/password-reset/:token',
    builder: (context, state) =>
        PasswordResetScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/u/activate-account/:token',
    builder: (context, state) =>
        ActivateAccountScreen(token: state.pathParameters['token']!),
  ),
  GoRoute(
    path: '/tilmelding/:token',
    builder: (context, state) {
      final id = state.uri.queryParameters['begivenhed'];
      return EventSignupConfirmScreen(
        token: state.pathParameters['token']!,
        eventId: id != null && RegExp(r'^\d+$').hasMatch(id)
            ? int.parse(id)
            : null,
      );
    },
  ),
  GoRoute(
    path: '/adgang/:token',
    builder: (context, state) => const OldLoginLinkScreen(),
  ),
];
