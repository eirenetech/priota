import 'package:go_router/go_router.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/posts/post_screen.dart';

/// The `posts` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `posts` area; lib/app/router.dart includes this list.
final List<RouteBase> postsRoutes = [
  GoRoute(
    path: '/opslag/:id',
    builder: (context, state) => PostScreen(
      postId: int.parse(state.pathParameters['id']!),
      initial: state.extra is PostCard ? state.extra as PostCard : null,
    ),
  ),
  GoRoute(
    path: '/grupper/:slug/opslag/:id',
    builder: (context, state) => PostScreen(
      postId: int.parse(state.pathParameters['id']!),
      initial: state.extra is PostCard ? state.extra as PostCard : null,
    ),
  ),
];
