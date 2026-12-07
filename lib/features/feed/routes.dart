import 'package:go_router/go_router.dart';

import 'package:priota/features/feed/feed_screen.dart';

/// The `feed` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `feed` area; lib/app/router.dart includes this list.
/// (`/feed` itself is the shell's tab: `FeedScreen`. `/` redirects to it in
/// the router, as the web's front page does.)
final List<RouteBase> feedRoutes = [
  // The news experiment's tab; without the experiment it goes to /feed.
  GoRoute(
    path: '/feed/nyheder',
    builder: (context, state) => const FeedScreen(news: true),
  ),
];
