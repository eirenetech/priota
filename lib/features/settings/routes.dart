import 'package:go_router/go_router.dart';

import 'package:priota/features/settings/account_screen.dart';
import 'package:priota/features/settings/appearance_screen.dart';
import 'package:priota/features/settings/connected_apps_screen.dart';
import 'package:priota/features/settings/email_preferences_screen.dart';
import 'package:priota/features/settings/experimental_screen.dart';
import 'package:priota/features/settings/notification_settings_screen.dart';
import 'package:priota/features/settings/privacy_screen.dart';
import 'package:priota/features/settings/settings_index_screen.dart';
import 'package:priota/features/settings/updates_screen.dart';
import 'package:priota/features/settings/verification_screen.dart';

/// The `settings` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `settings` area; lib/app/router.dart includes this list.
final List<RouteBase> settingsRoutes = [
  GoRoute(
    path: '/indstillinger',
    builder: (c, s) => const SettingsIndexScreen(),
  ),
  GoRoute(
    path: '/indstillinger/konto',
    builder: (c, s) => const AccountScreen(),
  ),
  GoRoute(
    path: '/indstillinger/udseende',
    builder: (c, s) => const AppearanceScreen(),
  ),
  GoRoute(
    path: '/indstillinger/notifikationer',
    builder: (c, s) => const NotificationSettingsScreen(),
  ),
  GoRoute(
    path: '/indstillinger/privatliv',
    builder: (c, s) => const PrivacyScreen(),
  ),
  GoRoute(
    path: '/indstillinger/forbundne-apps',
    builder: (c, s) => const ConnectedAppsScreen(),
  ),
  GoRoute(
    path: '/indstillinger/verificering',
    builder: (c, s) => VerificationSettingsScreen(query: s.uri.queryParameters),
  ),
  GoRoute(
    path: '/indstillinger/eksperimentelt',
    builder: (c, s) => const ExperimentalScreen(),
  ),
  // Priota's own: its update check.
  GoRoute(
    path: '/indstillinger/opdateringer',
    builder: (c, s) => const UpdatesScreen(),
  ),
  // Public: the link in every e-mail, signed in or not.
  GoRoute(
    path: '/email-indstillinger/:token',
    builder: (c, s) =>
        EmailPreferencesScreen(token: s.pathParameters['token'] ?? ''),
  ),
];
