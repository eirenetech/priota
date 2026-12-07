import 'package:go_router/go_router.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/conversation_screen.dart';

/// The `messages` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `messages` area; lib/app/router.dart includes this list.
final List<RouteBase> messagesRoutes = [
  // List '/beskeder/ny', '/beskeder/send' … BEFORE '/beskeder/:id'.
  GoRoute(
    path: '/beskeder/:id',
    builder: (context, state) => ConversationScreen(
      conversationId: int.parse(state.pathParameters['id']!),
      initial: state.extra is Conversation ? state.extra as Conversation : null,
    ),
  ),
];
