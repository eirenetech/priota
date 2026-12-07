import 'package:go_router/go_router.dart';

import 'package:priota/features/info/about_screen.dart';
import 'package:priota/features/info/get_the_app_screen.dart';
import 'package:priota/features/info/recommended_screen.dart';
import 'package:priota/features/info/user_guide_screen.dart';
import 'package:priota/features/info/widgets.dart';
import 'package:priota/l10n/app/settings.dart';
import 'package:priota/l10n/theta/about.dart';
import 'package:priota/l10n/theta/auth.dart';

/// The `info` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `info` area; lib/app/router.dart includes this list.
///
/// Native where upstream's text is in its message modules (`/om`,
/// `/om/anbefalet`, `/om/brugervejledning`, `/hent-appen`); a short intro and
/// the web page where it is legal or static text written into the page
/// itself (`/privatlivspolitik`, `/vilkaar-for-brug`, `/tilgaengelighed`,
/// `/boernesikkerhed`) or read from files on Theta's server (`/om/nyheder`).
final List<RouteBase> infoRoutes = [
  GoRoute(path: '/om', builder: (c, s) => const AboutScreen()),
  GoRoute(path: '/om/anbefalet', builder: (c, s) => const RecommendedScreen()),
  GoRoute(
    path: '/om/brugervejledning',
    builder: (c, s) => const UserGuideScreen(),
  ),
  GoRoute(
    path: '/om/nyheder',
    builder: (c, s) {
      final t = AboutMessages.of(c);
      return WebOnlyInfoPage(
        title: t.news,
        intro: t.newsDescription,
        path: '/om/nyheder',
      );
    },
  ),
  GoRoute(
    path: '/privatlivspolitik',
    builder: (c, s) => WebOnlyInfoPage(
      title: AuthMessages.of(c).privacyPolicy,
      intro: SettingsAppMessages.of(c).privacyIntro,
      path: '/privatlivspolitik',
    ),
  ),
  GoRoute(
    path: '/vilkaar-for-brug',
    builder: (c, s) => WebOnlyInfoPage(
      title: SettingsAppMessages.of(c).termsTitle,
      intro: SettingsAppMessages.of(c).termsIntro,
      path: '/vilkaar-for-brug',
    ),
  ),
  GoRoute(
    path: '/tilgaengelighed',
    builder: (c, s) => WebOnlyInfoPage(
      title: SettingsAppMessages.of(c).accessibilityTitle,
      intro: SettingsAppMessages.of(c).accessibilityIntro,
      path: '/tilgaengelighed',
    ),
  ),
  GoRoute(
    path: '/boernesikkerhed',
    builder: (c, s) => WebOnlyInfoPage(
      title: SettingsAppMessages.of(c).childSafetyTitle,
      intro: SettingsAppMessages.of(c).childSafetyIntro,
      path: '/boernesikkerhed',
    ),
  ),
  GoRoute(path: '/hent-appen', builder: (c, s) => const GetTheAppScreen()),
];
