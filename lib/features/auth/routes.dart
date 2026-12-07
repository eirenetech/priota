import 'package:go_router/go_router.dart';
import 'package:priota/features/auth/login_screen.dart';

/// Paths a signed-out person may open (everything else redirects to /login).
/// Prefixes: '/login' covers '/login/kode' etc.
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
];

/// The `auth` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `auth` area; lib/app/router.dart includes this list.
final List<RouteBase> authRoutes = [
  GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
];
