import 'package:go_router/go_router.dart';

import 'package:priota/features/auth/session.dart';
import 'package:priota/features/onboarding/launch_create_screen.dart';
import 'package:priota/features/onboarding/welcome_screen.dart';

/// The `onboarding` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `onboarding` area; lib/app/router.dart includes this list.
///
/// `/opret-faellesskab` (and its confirm link) is public; `/velkommen` and
/// `/verificer` are a member's.
final List<RouteBase> onboardingRoutes = [
  GoRoute(
    path: '/velkommen',
    builder: (context, state) => const WelcomeScreen(),
  ),
  GoRoute(
    path: '/verificer',
    builder: (context, state) => VerifyScreen(
      returnTo: safeRedirect(state.uri.queryParameters['return']),
    ),
  ),
  GoRoute(
    path: '/opret-faellesskab',
    builder: (context, state) => const LaunchCreateScreen(),
  ),
  GoRoute(
    path: '/opret-faellesskab/bekraeft/:token',
    builder: (context, state) =>
        GroupCreationConfirmScreen(token: state.pathParameters['token']!),
  ),
];
