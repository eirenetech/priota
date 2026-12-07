import 'package:go_router/go_router.dart';

import 'package:priota/features/search/search_screen.dart';

/// The `search` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `search` area; lib/app/router.dart includes this list.
final List<RouteBase> searchRoutes = [
  GoRoute(
    path: '/soeg',
    builder: (c, s) => SearchScreen(query: s.uri.queryParameters),
  ),
];
