import 'package:go_router/go_router.dart';

import 'package:priota/features/profile/connect_screen.dart';
import 'package:priota/features/profile/profile_screen.dart';

/// The `profile` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `profile` area; lib/app/router.dart includes this list.
final List<RouteBase> profileRoutes = [
  GoRoute(
    path: '/profil/:id',
    builder: (c, s) => ProfileScreen(
      // Profiles are addressed by id; anything else is "not found".
      userId: int.tryParse(s.pathParameters['id'] ?? ''),
      query: s.uri.queryParameters,
    ),
  ),
  GoRoute(
    path: '/forbind/:uid',
    builder: (c, s) => ConnectScreen(uid: s.pathParameters['uid'] ?? ''),
  ),
];
