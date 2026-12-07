import 'package:go_router/go_router.dart';
import 'package:priota/features/groups/group_screen.dart';

/// The `groups` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `groups` area; lib/app/router.dart includes this list.
final List<RouteBase> groupsRoutes = [
  // List '/grupper/mine', '/grupper/opret' … BEFORE '/grupper/:slug'.
  GoRoute(
    path: '/grupper/:slug',
    builder: (context, state) =>
        GroupScreen(groupRef: state.pathParameters['slug']!),
  ),
];
