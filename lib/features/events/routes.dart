import 'package:go_router/go_router.dart';

import 'package:priota/core/api/models.dart';
import 'package:priota/features/events/event_detail_screen.dart';
import 'package:priota/features/events/event_discussion.dart';
import 'package:priota/features/events/event_form_screen.dart';
import 'package:priota/features/events/event_post_screen.dart';
import 'package:priota/features/events/event_signup_screen.dart';
import 'package:priota/features/events/events_screen.dart';
import 'package:priota/features/events/models.dart';

int _id(GoRouterState s, String name) =>
    int.tryParse(s.pathParameters[name] ?? '') ?? 0;

/// The `events` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `events` area; lib/app/router.dart includes this list.
/// Fixed segments come before `:id`.
final List<RouteBase> eventsRoutes = [
  GoRoute(
    path: '/begivenheder',
    // The old way to the composer, `?opret=1`, leads to its page.
    redirect: (context, state) {
      final q = state.uri.queryParameters;
      if (q['opret'] != '1') return null;
      final rest = {...q}..remove('opret');
      return Uri(
        path: '/begivenheder/opret',
        queryParameters: rest.isEmpty ? null : rest,
      ).toString();
    },
    builder: (context, state) => const EventsScreen(),
  ),
  GoRoute(
    path: '/begivenheder/opret',
    builder: (context, state) => EventFormScreen(
      defaultGroupId: int.tryParse(state.uri.queryParameters['gruppe'] ?? ''),
    ),
  ),
  GoRoute(
    path: '/begivenheder/:id',
    builder: (context, state) => EventDetailScreen(
      eventId: _id(state, 'id'),
      initial: state.extra is ThetaEvent ? state.extra as ThetaEvent : null,
      query: state.uri.queryParameters,
    ),
  ),
  GoRoute(
    path: '/begivenheder/:id/diskussion',
    builder: (context, state) =>
        EventDiscussionScreen(eventId: _id(state, 'id')),
  ),
  GoRoute(
    path: '/begivenheder/:id/tilmeld',
    builder: (context, state) => EventSignupScreen(eventId: _id(state, 'id')),
  ),
  GoRoute(
    path: '/begivenheder/:id/opslag/:postId',
    builder: (context, state) => EventPostScreen(
      eventId: _id(state, 'id'),
      postId: _id(state, 'postId'),
      initial: state.extra is PostCard ? state.extra as PostCard : null,
    ),
  ),
];
