import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/posts/edit_post_screen.dart';
import 'package:priota/features/posts/post_screen.dart';
import 'package:priota/features/posts/write_post_screen.dart';

/// A post id from a path segment: digits only, as Theta's `parsePostId`
/// (`7e2` is not post 700).
int? parsePostId(String? segment) {
  if (segment == null || !RegExp(r'^[1-9]\d{0,15}$').hasMatch(segment)) {
    return null;
  }
  return int.tryParse(segment);
}

/// `#kommentar-9` or `#kommentar-9,7,4`.
Set<int> commentIdsFromFragment(String fragment) {
  final m = RegExp(r'^kommentar-(\d+(?:,\d+)*)$').firstMatch(fragment);
  if (m == null) return const {};
  return m.group(1)!.split(',').map(int.parse).toSet();
}

GoRoute _postRoute(String path) => GoRoute(
  path: path,
  builder: (context, state) => PostScreen(
    key: state.pageKey,
    postId: parsePostId(state.pathParameters['id']),
    slug: state.pathParameters['slug'],
    initial: state.extra is PostCard ? state.extra as PostCard : null,
    focusComposer: state.uri.queryParameters['fokus'] == '1',
    highlightIds: commentIdsFromFragment(state.uri.fragment),
  ),
);

/// The `posts` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `posts` area; lib/app/router.dart includes this list.
final List<RouteBase> postsRoutes = [
  GoRoute(
    path: '/grupper/:slug/skriv',
    builder: (context, state) {
      final del = state.uri.queryParameters['del'];
      // A news item shared into a group comes as `extra: {'text': url}`.
      final extra = state.extra;
      final text = extra is Map ? extra['text'] as String? : null;
      return WritePostScreen(
        slug: state.pathParameters['slug']!,
        sharePath: del != null && RegExp(r'^/opslag/\d+$').hasMatch(del)
            ? del
            : (text != null && RegExp(r'^https?://').hasMatch(text)
                  ? text
                  : null),
      );
    },
  ),
  GoRoute(
    path: '/grupper/:slug/opslag/:id/rediger',
    builder: (context, state) => EditPostScreen(
      slug: state.pathParameters['slug']!,
      postId: parsePostId(state.pathParameters['id']),
    ),
  ),
  _postRoute('/grupper/:slug/opslag/:id'),
  _postRoute('/opslag/:id'),
];
