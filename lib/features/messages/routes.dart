import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/app/nav.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/conversation_info_screen.dart';
import 'package:priota/features/messages/conversation_screen.dart';
import 'package:priota/features/messages/conversations_screen.dart';
import 'package:priota/features/messages/group_chat_screens.dart';
import 'package:priota/features/messages/models.dart';
import 'package:priota/features/messages/new_conversation_screen.dart';
import 'package:priota/features/messages/send_screen.dart';
import 'package:priota/l10n/theta/dms.dart';
import 'package:priota/ui/states.dart';

int? _id(String? raw) =>
    raw != null && RegExp(r'^\d+$').hasMatch(raw) ? int.tryParse(raw) : null;

/// The `messages` area's pages, at the web's paths (see docs/plan/sideoversigt.md).
/// Owned by the `messages` area; lib/app/router.dart includes this list.
/// `/beskeder` itself is the shell's tab (ConversationsScreen).
final List<RouteBase> messagesRoutes = [
  // Fixed segments BEFORE '/beskeder/:id'.
  GoRoute(
    path: '/beskeder/ny',
    builder: (context, state) => NewConversationScreen(
      key: ValueKey(state.uri.query),
      query: state.uri.queryParameters,
    ),
  ),
  GoRoute(
    path: '/beskeder/send',
    builder: (context, state) => SendScreen(query: state.uri.queryParameters),
  ),
  GoRoute(
    path: '/beskeder/om/:id',
    builder: (context, state) =>
        ConversationInfoScreen(conversationId: _id(state.pathParameters['id'])),
  ),
  GoRoute(
    path: '/beskeder/:id',
    pageBuilder: (context, state) {
      final id = _id(state.pathParameters['id']);
      final afterSend = switch (state.extra) {
        ConversationAfterSend sent when sent.conversation.id == id => sent,
        _ => null,
      };
      final initial =
          afterSend?.conversation ??
          (state.extra is Conversation ? state.extra as Conversation : null);
      final find = _id(state.uri.queryParameters['besked']);
      if (id != null && messagesTwoPane(context)) {
        // Two panes (studio skins, wide): the inbox with this conversation
        // on the right. One page key for every conversation, so choosing
        // another row (which replaces the route) keeps the inbox as it is.
        return MaterialPage(
          key: const ValueKey('beskeder-two-pane'),
          child: ConversationsScreen(
            selectedId: id,
            selectedInitial: initial,
            afterSend: afterSend,
            findMessageId: find,
          ),
        );
      }
      return MaterialPage(
        key: state.pageKey,
        child: id == null
            ? Scaffold(
                appBar: AppBar(leading: routeBackButton(context, '/beskeder')),
                body: EmptyView(text: DmsMessages.of(context).notFound),
              )
            : ConversationScreen(
                key: ValueKey('$id:${state.uri.queryParameters['besked']}'),
                conversationId: id,
                initial: initial,
                afterSend: afterSend,
                findMessageId: find,
              ),
      );
    },
  ),
  GoRoute(
    path: '/gruppe-kanal',
    builder: (context, state) => const GroupChatsScreen(),
  ),
  GoRoute(
    path: '/gruppe-kanal/:slug',
    builder: (context, state) =>
        GroupChatScreen(slug: state.pathParameters['slug']!),
  ),
];
