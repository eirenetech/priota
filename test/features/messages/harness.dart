// A fake Theta for the messages area's tests, with response bodies shaped
// like .upstream/theta/backend/openapi.json, and a way to pump a screen inside the app's
// localizations, an AppScope and a router holding this area's routes.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/messages/conversations_screen.dart';
import 'package:priota/features/messages/routes.dart';
import 'package:priota/l10n/l10n.dart';

const avatar = {'small': '', 'medium': '', 'large': ''};

Json user(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatar,
  'isBot': false,
};

final Json meJson = {
  ...user(1, 'Mia Madsen'),
  'email': 'mia@example.org',
  'badges': {
    'unreadNotificationCount': 0,
    'unreadConversationCount': 1,
    'hasUnseenDmActivity': false,
  },
  'can': <String, bool>{},
  'locale': 'da',
};

const allCan = {
  'reply': true,
  'accept': false,
  'decline': false,
  'leave': true,
  'mute': true,
  'markRead': true,
  'markUnread': true,
  'addParticipants': true,
  'inviteLink': false,
  'removeParticipants': false,
  'rename': false,
  'report': true,
  'call': false,
};

Json conversationJson(
  int id, {
  List<Json>? others,
  bool isGroup = false,
  String? name,
  bool isRequest = false,
  int unreadCount = 0,
  Json? lastMessage,
  Json? group,
  Map<String, bool>? can,
  List<Json> sharedGroups = const [],
  bool muted = false,
  String? mutedUntil,
  Json? addedBy,
  String state = 'accepted',
}) {
  final people = others ?? [user(2, 'Anna Andersen')];
  return {
    'id': id,
    'name': name,
    'avatar': avatar,
    'isGroup': isGroup,
    'isSelfConversation': false,
    'group': group,
    'createdBy': null,
    'addedBy': addedBy,
    'participants': [
      {'user': user(1, 'Mia Madsen'), 'isSelf': true},
      for (final o in people) {'user': o, 'isSelf': false},
    ],
    'participantCount': people.length + 1,
    'formerParticipants': <Json>[],
    'deletedParticipantCount': 0,
    'lastMessageAt': '2026-12-01T10:00:00.000Z',
    'lastMessage': lastMessage,
    'sharedGroups': sharedGroups,
    'senderContext': null,
    'state': isRequest ? 'pending' : state,
    'isRequest': isRequest,
    'muted': muted,
    'mutedUntil': mutedUntil,
    'postCardPush': null,
    'unreadCount': unreadCount,
    'hasUnseenActivity': false,
    'lastReadMessageId': null,
    'activeCall': null,
    'can':
        can ??
        {
          ...allCan,
          if (isRequest) ...{'accept': true, 'decline': true, 'reply': true},
          if (isGroup) 'rename': true,
        },
  };
}

Json lastMessageJson(
  String excerpt, {
  bool isMine = false,
  Json? author,
  String? attachmentKind,
  String? actionCode,
}) => {
  'id': 99,
  'excerpt': excerpt,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'author': author ?? user(2, 'Anna Andersen'),
  'isMine': isMine,
  'attachmentKind': attachmentKind,
  'actionCode': actionCode,
};

Json messageJson(
  int id, {
  String text = 'Hej',
  bool isMine = false,
  Json? author,
  String kind = 'regular',
  String? actionCode,
  String? actionText,
  Json? call,
  int? replyToMessageId,
  Json? replyTo,
  List<Json> reactions = const [],
  Map<String, bool>? can,
  String createdAt = '2026-12-01T10:00:00.000Z',
  String? editedAt,
}) => {
  'id': id,
  'conversationId': 5,
  'kind': kind,
  'post': null,
  'actionCode': actionCode,
  'call': call,
  'actionText': actionText,
  'author':
      author ?? (isMine ? user(1, 'Mia Madsen') : user(2, 'Anna Andersen')),
  'sharedBy': null,
  'importedAuthorName': null,
  'bodyHtml': kind == 'regular' ? '<p>$text</p>' : null,
  'bodyFormat': 1,
  'bodyBlocks': kind == 'regular'
      ? [
          {
            'type': 'paragraph',
            'content': [
              {'type': 'text', 'text': text},
            ],
          },
        ]
      : null,
  'bodyMarkdown': kind == 'regular' ? text : null,
  'createdAt': createdAt,
  'publishedAt': createdAt,
  'updatedAt': createdAt,
  'editedAt': editedAt,
  'replyToMessageId': replyToMessageId,
  'replyTo': replyTo,
  'reactions': reactions,
  'attachments': <Json>[],
  'isMine': isMine,
  'can':
      can ?? {'react': true, 'quote': true, 'delete': isMine, 'edit': isMine},
};

Json page({String? next, String? prev, bool hasMore = false, int limit = 50}) =>
    {
      'nextCursor': next,
      'prevCursor': prev,
      'hasMore': hasMore,
      'limit': limit,
    };

Json envelope(Object? data, {Json? page, Json meta = const {}}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test', ...meta},
};

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response errorResponse(int status, String code, String message) =>
    jsonResponse({
      'error': {'code': code, 'message': message},
    }, status);

typedef Handler = Object? Function(http.Request req);

/// Answers `"METHOD /path"` (path without `/api/v1`) from [routes]; a
/// handler returns a body for 200, or an `http.Response`. Everything asked
/// is in [log]. Unknown paths answer 404 `notFound`.
class FakeTheta {
  FakeTheta(this.routes);

  final Map<String, Handler> routes;
  final log = <http.Request>[];

  late final client = MockClient((req) async {
    log.add(req);
    final path = Uri.decodeComponent(req.url.path.replaceFirst('/api/v1', ''));
    final key = '${req.method} $path';
    final h = routes[key];
    if (h == null) {
      if (key == 'GET /me') return jsonResponse(envelope(meJson));
      if (key == 'GET /me/blocks') {
        return jsonResponse(envelope(<Json>[], page: page()));
      }
      return errorResponse(404, 'notFound', 'Findes ikke');
    }
    final out = h(req);
    if (out is http.Response) return out;
    return jsonResponse(out);
  });

  List<http.Request> calls(String method, String path) => [
    for (final r in log)
      if (r.method == method && r.url.path.replaceFirst('/api/v1', '') == path)
        r,
  ];

  Json bodyOf(http.Request r) => jsonDecode(r.body) as Json;
}

AuthController authFor(FakeTheta fake) {
  final api = ApiClient(httpClient: fake.client)..token = 'tok';
  final auth = AuthController(api: api);
  auth.me = Me.fromJson(meJson);
  auth.status = AuthStatus.loggedIn;
  return auth;
}

Future<void> setUpMessagesTests() async {
  await initializeDateFormatting('da');
  await initializeDateFormatting('en_GB');
}

void resetPrefs() => SharedPreferences.setMockInitialValues({});

/// Pumps the app's messages routes at [location].
Future<GoRouter> pumpAt(
  WidgetTester tester,
  FakeTheta fake,
  String location, {
  Size size = const Size(1000, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = authFor(fake);
  final router = GoRouter(
    initialLocation: location,
    refreshListenable: auth,
    routes: [
      GoRoute(
        path: '/beskeder',
        builder: (c, s) =>
            const ConversationsScreen(pollInterval: Duration(hours: 1)),
      ),
      ...messagesRoutes,
      for (final other in const [
        '/feed',
        '/profil/:id',
        '/grupper/:slug',
        '/grupper/:slug/medlemmer',
        '/opslag/:id',
      ])
        GoRoute(
          path: other,
          builder: (c, s) => Scaffold(body: Text('other ${s.uri}')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('da'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Disposes the screens (and with them their poll timers).
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}
