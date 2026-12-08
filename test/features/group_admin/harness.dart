// Fixtures and a fake Theta for the group administration tests. Bodies are
// shaped like .upstream/theta/backend/openapi.json.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_theme.dart';

const avatar = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> user(int id, String name, {bool bot = false}) => {
  'id': id,
  'name': name,
  'avatar': avatar,
  'isBot': bot,
};

final meJson = {
  ...user(1, 'Test Testesen'),
  'email': 'test@example.org',
  'badges': {
    'unreadNotificationCount': 0,
    'unreadConversationCount': 0,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true, 'administerSite': false},
  'locale': 'da',
};

Map<String, dynamic> envelope(
  Object? data, {
  Map<String, dynamic>? page,
  Map<String, dynamic>? meta,
}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test', ...?meta},
};

Map<String, dynamic> page({String? next}) => {
  'nextCursor': next,
  'prevCursor': null,
  'hasMore': next != null,
  'limit': 20,
};

Map<String, dynamic> groupCan({
  bool moderate = true,
  bool administer = true,
  bool createSubGroup = true,
  bool move = true,
}) => {
  'readContent': true,
  'createPost': true,
  'comment': true,
  'react': true,
  'join': false,
  'leave': true,
  'withdraw': false,
  'uploadDocument': true,
  'invite': true,
  'moderate': moderate,
  'administer': administer,
  'createSubGroup': createSubGroup,
  'move': move,
};

Map<String, dynamic> groupJson({
  int id = 7,
  String slug = 'naboer',
  String name = 'Naboerne',
  Map<String, dynamic>? can,
  int depth = 1,
  int subGroupCount = 0,
  String privacyLevel = 'public_group',
  String? audience,
  Map<String, dynamic>? pendingCounts,
  List<Map<String, dynamic>> ancestors = const [],
  Map<String, dynamic> extra = const {},
}) => {
  'id': id,
  'slug': slug,
  'name': name,
  'description': 'Om naboerne',
  'descriptionHtml': '<p>Om naboerne</p>',
  'descriptionBlocks': null,
  'sidebarCards': [
    {
      'kind': 'text',
      'title': 'Links',
      'body': 'Se her',
      'bodyHtml': '',
      'bodyBlocks': [],
    },
    {
      'kind': 'subgroups',
      'title': 'Undergrupper',
      'body': '',
      'bodyHtml': '',
      'bodyBlocks': [],
    },
  ],
  'privacyLevel': privacyLevel,
  'welcomeGreeting': null,
  'requiresApproval': false,
  'applicationQuestions': <String>[],
  'memberCount': 12,
  'memberCountBasis': 'live',
  'coverImageUrl': null,
  'coverThumbUrl': null,
  'coverThumbUrl2x': null,
  'coverSquareUrl': null,
  'coverSquareUrl2x': null,
  'baseLocation': 'postnummer:8000',
  'point': null,
  'parentGroup': null,
  'ancestors': ancestors,
  'depth': depth,
  'audience': audience,
  'subGroupCount': subGroupCount,
  'moderationMode': 'flag_mode',
  'allowAnonymousPosts': false,
  'allowPublicPosts': false,
  'sharePostsInChat': true,
  'shareEventsInChat': false,
  'customEmojisEnabled': true,
  'customEmojisWhoCanAdd': 'members',
  'documentsWhoCanUpload': 'members',
  'whoCanInvite': 'members',
  'documentCount': 0,
  'customEmojiCount': 0,
  'isFavourite': false,
  'unreadCount': 0,
  'hiddenTabs': ['medier'],
  'viewerMembership': {
    'status': 'active',
    'role': 'admin',
    'isInherited': false,
  },
  'can': can ?? groupCan(),
  'pendingCounts':
      pendingCounts ?? {'requests': 2, 'flags': 1, 'spamReports': 0},
  'createdAt': '2026-01-01T00:00:00.000Z',
  ...extra,
};

Map<String, dynamic> membershipJson(
  int userId,
  String name, {
  String role = 'member',
  String status = 'active',
  Map<String, dynamic>? can,
  Map<String, dynamic>? answers,
  String? bannedUntil,
  bool bot = false,
}) => {
  'id': userId + 100,
  'groupId': 7,
  'user': user(userId, name, bot: bot),
  'role': role,
  'status': status,
  'isInherited': false,
  'inheritedFrom': null,
  'joinedAt': '2026-02-01T00:00:00.000Z',
  'createdAt': '2026-02-01T00:00:00.000Z',
  'applicationAnswers': answers,
  'banReason': null,
  'bannedUntil': bannedUntil,
  'suspendedUntil': null,
  'suspensionReason': null,
  'notifyOnFlags': true,
  'isFavourite': false,
  'viaEvent': null,
  'joinedVia': null,
  'can':
      can ??
      {
        'approve': status == 'pending',
        'reject': status == 'pending',
        'ban': true,
        'suspend': status == 'active',
        'liftSuspension': false,
        'expel': status == 'active',
        'changeRole': status == 'active' && !bot,
        'readApplicationAnswers': true,
      },
};

http.Response json(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response apiError(String code, int status, [String message = 'Fejl']) =>
    json({
      'error': {'code': code, 'message': message},
    }, status);

typedef Handler = http.Response Function(http.Request req);

/// A fake Theta: handlers by `METHOD /path` (without `/api/v1`, without
/// the query); anything else answers 404 `notFound`. [log] has every
/// request.
class FakeTheta {
  FakeTheta(this.handlers);

  final Map<String, Handler> handlers;
  final log = <http.Request>[];

  late final client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    final h = handlers['${req.method} $path'];
    if (h == null) return apiError('notFound', 404, 'Ikke fundet');
    return h(req);
  });

  ApiClient api() => ApiClient(httpClient: client)..token = 'tok';

  Iterable<http.Request> calls(String method, String path) => log.where(
    (r) => r.method == method && r.url.path.replaceFirst('/api/v1', '') == path,
  );

  Map<String, dynamic> lastBody(String method, String path) =>
      jsonDecode(calls(method, path).last.body) as Map<String, dynamic>;
}

/// [child] in a Danish MaterialApp with an [AppScope] whose API is [fake].
Future<void> pumpAdmin(
  WidgetTester tester,
  FakeTheta fake,
  Widget child, {
  Size size = const Size(1000, 1400),
  Skin? skin,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthController(api: fake.api())..me = Me.fromJson(meJson);
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: MaterialApp(
        theme: skin == null
            ? null
            : skinTheme(skin, brightness: Brightness.light),
        darkTheme: skin == null
            ? null
            : skinTheme(skin, brightness: Brightness.dark),
        themeMode: skin == null
            ? ThemeMode.system
            : skin.fixedBrightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        locale: const Locale('da'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
