// Test helpers for the groups and feed areas: a MockClient router, JSON
// shaped like .upstream/theta/backend/openapi.json, and a widget harness with AppScope.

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
import 'package:priota/l10n/l10n.dart';

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Map<String, dynamic> envelope(Object? data, {Map<String, dynamic>? page}) => {
  'data': data,
  'meta': {'requestId': 'test'},
  'page': ?page,
};

Map<String, dynamic> pageOf({String? next, bool hasMore = false}) => {
  'nextCursor': next,
  'prevCursor': null,
  'hasMore': hasMore,
  'limit': 20,
};

http.Response ok(Object? data, {Map<String, dynamic>? page}) =>
    jsonResponse(envelope(data, page: page));

http.Response list(List<Object?> items, {String? next}) => jsonResponse(
  envelope(
    items,
    page: pageOf(next: next, hasMore: next != null),
  ),
);

http.Response apiError(String code, [int status = 400, String? message]) =>
    jsonResponse({
      'error': {'code': code, 'message': message ?? code},
    }, status);

/// Path without `/api/v1`, e.g. `/groups/naboer`.
String apiPath(http.Request r) => r.url.path.replaceFirst('/api/v1', '');

typedef Handler = http.Response? Function(http.Request req, String path);

/// A fake Theta: [handler] answers what it knows; anything else is an empty
/// list (GET) or `null` data. Every request lands in [log].
MockClient fakeApi(List<http.Request> log, Handler handler) =>
    MockClient((req) async {
      log.add(req);
      final path = apiPath(req);
      final res = handler(req, path);
      if (res != null) return res;
      if (path == '/me') return ok(meJson());
      return req.method == 'GET' ? list(const []) : ok(null);
    });

const avatarJson = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> userJson(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatarJson,
  'isBot': false,
};

Map<String, dynamic> meJson({List<String> experiments = const []}) => {
  ...userJson(1, 'Test Testesen'),
  'firstName': 'Test',
  'email': 'test@example.org',
  'badges': {'unreadNotificationCount': 0, 'unreadConversationCount': 0},
  'can': {'createGroup': true},
  'locale': 'da',
  'enabledExperiments': experiments,
  'experiments': experiments,
};

Map<String, bool> groupCan({
  bool read = true,
  bool post = false,
  bool join = false,
  bool leave = false,
  bool withdraw = false,
  bool moderate = false,
  bool administer = false,
  bool invite = false,
  bool upload = false,
  bool createSubGroup = false,
}) => {
  'readContent': read,
  'createPost': post,
  'comment': post,
  'react': post,
  'join': join,
  'leave': leave,
  'withdraw': withdraw,
  'uploadDocument': upload,
  'invite': invite,
  'moderate': moderate,
  'administer': administer,
  'createSubGroup': createSubGroup,
  'move': false,
};

Map<String, dynamic> groupJson({
  int id = 7,
  String slug = 'naboer',
  String name = 'Naboerne',
  String privacy = 'public_group',
  int members = 12,
  String? status,
  String role = 'member',
  bool requiresApproval = false,
  List<String> questions = const [],
  Map<String, bool>? can,
  List<String>? hiddenTabs,
  int unread = 0,
  bool following = false,
  int documentCount = 0,
  int subGroupCount = 0,
  int customEmojiCount = 0,
  Map<String, dynamic>? joinRequirement,
  List<Map<String, dynamic>> ancestors = const [],
  String? descriptionHtml = '<p>Vi er naboer.</p>',
}) => {
  'id': id,
  'slug': slug,
  'name': name,
  'description': 'Vi er naboer.',
  'descriptionHtml': descriptionHtml,
  'descriptionBlocks': null,
  'sidebarCards': [],
  'privacyLevel': privacy,
  'welcomeGreeting': null,
  'requiresApproval': requiresApproval,
  'applicationQuestions': questions,
  'memberCount': members,
  'memberCountBasis': 'live',
  'coverImageUrl': null,
  'coverSquareUrl': null,
  'coverSquareUrl2x': null,
  'baseLocation': 'kommune:0101',
  'point': null,
  'parentGroup': null,
  'ancestors': ancestors,
  'depth': ancestors.length,
  'audience': null,
  'subGroupCount': subGroupCount,
  'moderationMode': 'flag_mode',
  'allowAnonymousPosts': false,
  'allowPublicPosts': true,
  'customEmojisEnabled': true,
  'customEmojisWhoCanAdd': 'admins_only',
  'documentsWhoCanUpload': 'members',
  'documentCount': documentCount,
  'customEmojiCount': customEmojiCount,
  'isFavourite': false,
  'isFollowing': following,
  'unreadCount': unread,
  'hiddenTabs': hiddenTabs,
  'viewerMembership': status == null
      ? null
      : {
          'status': status,
          'role': role,
          'isFavourite': false,
          'showWelcome': false,
          'suspendedUntil': null,
          'suspensionReason': null,
        },
  'can': can ?? groupCan(),
  'pendingCounts': null,
  'joinRequirement': joinRequirement,
  'createdAt': '2025-03-01T10:00:00.000Z',
};

Map<String, dynamic> postJson(int id, {String title = 'Fællesspisning'}) => {
  'id': id,
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'author': userJson(2, 'Anna Andersen'),
  'isAnonymous': false,
  'title': title,
  'bodyBlocks': null,
  'excerpt': 'Hej alle',
  'attachments': [],
  'polls': [],
  'event': null,
  'publishedAt': '2026-12-01T10:00:00.000Z',
  'createdAt': '2026-12-01T10:00:00.000Z',
  'editedAt': null,
  'replyCount': 2,
  'reactions': {'counts': []},
  'comments': [],
  'isPinned': false,
  'unreadCommentCount': 0,
  'can': {'comment': true, 'react': true},
  'permalink': '/grupper/naboer/opslag/$id',
};

Future<void> setUpTestEnv() async {
  SharedPreferences.setMockInitialValues({});
  await initializeDateFormatting('da');
  await initializeDateFormatting('en_GB');
}

/// An [AuthController] signed in as [meJson] with [client] behind its API.
AuthController signedIn(http.Client client, {Map<String, dynamic>? me}) {
  final api = ApiClient(httpClient: client)..token = 'tok';
  return AuthController(api: api)
    ..me = Me.fromJson(me ?? meJson())
    ..status = AuthStatus.loggedIn;
}

/// Pumps [child] in a MaterialApp with the app's locales and an AppScope;
/// pushed paths are recorded in [pushed] (a router whose every other path
/// shows a placeholder).
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  required http.Client client,
  Map<String, dynamic>? me,
  List<String>? pushed,
  Size size = const Size(1000, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = signedIn(client, me: me);
  final router = GoRouter(
    initialLocation: '/test',
    routes: [GoRoute(path: '/test', builder: (_, _) => child)],
    errorBuilder: (_, s) {
      pushed?.add(s.uri.toString());
      return Scaffold(body: Text('pushed:${s.uri}'));
    },
  );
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
  await tester.pump();
  await tester.pump();
}

/// Lets pending futures and post-frame callbacks run.
Future<void> settle(WidgetTester tester, [int frames = 6]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
