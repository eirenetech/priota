// Fixtures for the posts area: JSON shaped like .upstream/theta/backend/openapi.json, and a
// fake Theta that answers by "METHOD /path" and records every request.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/posts/routes.dart';
import 'package:priota/l10n/l10n.dart';

const avatar = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> user(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatar,
  'isBot': false,
};

final meJson = {
  ...user(1, 'Test Testesen'),
  'email': 'test@example.org',
  'badges': {
    'unreadNotificationCount': 0,
    'unreadConversationCount': 0,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true},
  'locale': 'da',
};

const page0 = {
  'nextCursor': null,
  'prevCursor': null,
  'hasMore': false,
  'limit': 50,
};

Map<String, dynamic> envelope(Object? data, {Map<String, dynamic>? page}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test'},
};

Map<String, dynamic> pollJson({List<String> myVotes = const []}) => {
  'id': 5,
  'name': 'Hvornår?',
  'type': 'single',
  'status': 'open',
  'closeAt': null,
  'results': 'always',
  'chartType': 'bar',
  'votersVisible': false,
  'min': null,
  'max': null,
  'voterCount': myVotes.isEmpty ? 3 : 4,
  'options': [
    {'digest': 'a1', 'html': 'Fredag', 'voteCount': 2, 'voters': []},
    {
      'digest': 'b2',
      'html': 'Lørdag',
      'voteCount': myVotes.isEmpty ? 1 : 2,
      'voters': [],
    },
  ],
  'myVotes': myVotes,
  'can': {'vote': true},
};

Map<String, dynamic> postJson(
  int id, {
  Map<String, bool> can = const {
    'comment': true,
    'react': true,
    'edit': true,
    'delete': true,
    'pin': true,
    'flag': false,
  },
  List<Map<String, dynamic>> polls = const [],
  List<Map<String, dynamic>> attachments = const [],
  Map<String, dynamic>? appCard,
  String? bodyMarkdown,
}) => {
  'id': id,
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'author': user(2, 'Anna Andersen'),
  'authorAffiliation': null,
  'isAnonymous': false,
  'anonymousAuthorRef': null,
  'title': 'Fællesspisning fredag',
  'bodyHtml': '<p>Hej <a class="mention" data-user-id="3" href="/profil/3">@Bo Berg</a></p>',
  'bodyFormat': 1,
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': 'Hej alle sammen'},
      ],
    },
  ],
  'bodyMarkdown': ?bodyMarkdown,
  'excerpt': 'Hej alle sammen',
  'dismissedLinkPreviewUrl': null,
  'attachments': attachments,
  'polls': polls,
  'appCard': appCard,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'publishedAt': '2026-12-01T10:00:00.000Z',
  'editedAt': null,
  'replyCount': 2,
  'topLevelCommentCount': 1,
  'reactions': {
    'counts': [
      {'emoji': '👍', 'count': 2, 'url': null, 'mine': false},
    ],
    'mine': null,
  },
  'comments': [],
  'isPinned': false,
  'isPublic': false,
  'isHidden': false,
  'notificationsMuted': false,
  'unreadCommentCount': 0,
  'can': can,
  'permalink': '/grupper/naboer/opslag/$id',
};

Map<String, dynamic> commentJson(
  int id, {
  int? parentId,
  int depth = 0,
  int replyCount = 0,
  String text = 'En kommentar',
  Map<String, bool> can = const {'react': true, 'reply': true, 'edit': true},
}) => {
  'id': id,
  'parentId': parentId,
  'depth': depth,
  'author': user(3, 'Bo Berg'),
  'authorAffiliation': null,
  'isAnonymous': false,
  'anonymousAuthorRef': null,
  'bodyHtml': '<p>$text</p>',
  'bodyFormat': 1,
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': text},
      ],
    },
  ],
  'dismissedLinkPreviewUrl': null,
  'attachments': [],
  'createdAt': '2026-12-01T11:00:00.000Z',
  'publishedAt': '2026-12-01T11:00:00.000Z',
  'editedAt': null,
  'reactions': {'counts': [], 'mine': null},
  'replyCount': replyCount,
  'isHidden': false,
  'state': 'comment',
  'can': can,
};

Map<String, dynamic> groupJson({
  Map<String, bool> can = const {
    'readContent': true,
    'createPost': true,
    'moderate': false,
  },
  bool allowAnonymousPosts = false,
}) => {
  'id': 7,
  'slug': 'naboer',
  'name': 'Naboerne',
  'privacyLevel': 'private_group',
  'memberCount': 12,
  'allowAnonymousPosts': allowAnonymousPosts,
  'can': can,
};

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(body == null ? '' : jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response errorResponse(int status, String code, [String message = '']) =>
    jsonResponse({
      'error': {'code': code, 'message': message},
    }, status);

typedef Handler = http.Response Function(http.Request req);

/// A fake Theta. [routes] maps "METHOD /path" (without `/api/v1`) to a
/// response; anything else is an empty list.
class FakeTheta {
  FakeTheta(this.routes);

  final Map<String, Handler> routes;
  final List<http.Request> log = [];

  late final MockClient client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    final h = routes['${req.method} $path'];
    if (h != null) return h(req);
    return jsonResponse(envelope([], page: page0));
  });

  ApiClient api() => ApiClient(httpClient: client)..token = 'tok';

  Iterable<http.Request> calls(String method, String path) => log.where(
    (r) => r.method == method && r.url.path.replaceFirst('/api/v1', '') == path,
  );

  Map<String, dynamic> lastBody(String method, String path) =>
      jsonDecode(calls(method, path).last.body) as Map<String, dynamic>;
}

AuthController signedIn(FakeTheta fake) {
  FlutterSecureStorage.setMockInitialValues({});
  return AuthController(api: fake.api())
    ..me = Me.fromJson(meJson)
    ..status = AuthStatus.loggedIn;
}

/// The posts routes in an app, at [location], with stand-ins for the
/// other areas' pages.
Widget postsApp(AuthController auth, String location) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...postsRoutes,
      GoRoute(
        path: '/grupper/:slug',
        builder: (c, s) =>
            Scaffold(body: Text('group ${s.pathParameters['slug']}')),
      ),
      GoRoute(
        path: '/profil/:id',
        builder: (c, s) => const Scaffold(body: Text('profile')),
      ),
    ],
  );
  return AppScope(
    auth: auth,
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('da'),
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
    ),
  );
}
