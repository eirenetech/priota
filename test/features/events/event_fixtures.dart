// Response bodies for the events tests, shaped like .upstream/theta/backend/openapi.json.
// Avatar and cover URLs are empty or null so widget tests never touch the
// network.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/features/events/routes.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_theme.dart';

const avatar = {'small': null, 'medium': null, 'large': null};

Map<String, dynamic> user(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatar,
  'isBot': false,
};

final meJson = {
  ...user(1, 'Test Testesen'),
  'firstName': 'Test',
  'lastName': 'Testesen',
  'email': 'test@example.org',
  'hasPassword': true,
  'badges': {
    'unreadNotificationCount': 0,
    'unreadConversationCount': 0,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true},
  'locale': 'da',
  'verification': {
    'isVerified': true,
    'method': 'mitid',
    'requiredFrom': null,
    'enforced': false,
  },
};

Map<String, dynamic> envelope(Object? data, {Map<String, dynamic>? page}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test'},
};

Map<String, dynamic> pageOf({String? next}) => {
  'nextCursor': next,
  'prevCursor': null,
  'hasMore': next != null,
  'limit': 20,
};

const allCan = {
  'edit': false,
  'delete': false,
  'manageEditors': false,
  'rsvp': true,
  'rsvpGoing': true,
  'comment': true,
  'commentWithAttachment': true,
  'readDiscussion': true,
  'requestAttendance': false,
  'manageAttendance': false,
  'removeAttendees': false,
};

Map<String, dynamic> eventJson(
  int id, {
  String title = 'Fællesspisning',
  String startsAt = '2027-03-05T17:00:00.000Z',
  String? endsAt = '2027-03-05T20:00:00.000Z',
  String? myRsvp,
  int going = 2,
  int interested = 1,
  int? capacity,
  bool inviteOnly = false,
  bool openSignup = false,
  bool groupless = false,
  bool isPubliclyVisible = false,
  Map<String, dynamic>? myAttendanceRequest,
  Map<String, bool> can = const {},
  Map<String, dynamic>? series,
  List<Map<String, dynamic>> faq = const [],
  Map<String, dynamic>? point,
}) => {
  'id': id,
  'title': title,
  'description': 'Vi spiser sammen.',
  'descriptionHtml': '<p>Vi spiser sammen.</p>',
  'descriptionBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': 'Vi spiser sammen.'},
      ],
    },
  ],
  'faq': faq,
  'location': 'Folkets Hus',
  'locationUrl': null,
  'point': point,
  'address': point == null ? null : 'Folkets Hus, 8000 Aarhus C',
  'startsAt': startsAt,
  'endsAt': endsAt,
  'isPrivate': false,
  'isPubliclyVisible': isPubliclyVisible,
  'isPublic': false,
  'openSignup': openSignup,
  'inviteOnly': inviteOnly,
  'requestQuestion': null,
  'myAttendanceRequest': myAttendanceRequest,
  'pendingRequestCount': null,
  'signupGroup': null,
  'capacity': capacity,
  'coverUploadId': null,
  'coverUrl': null,
  'coverSquareUrl': null,
  'coverSquareUrl2x': null,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'createdBy': user(2, 'Anna Andersen'),
  'editors': [],
  'hostGroup': null,
  'muted': false,
  'groups': groupless
      ? []
      : [
          {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
        ],
  'discussionGroupId': groupless ? null : 7,
  'rsvpSummary': {
    'goingCount': going,
    'interestedCount': interested,
    'notGoingCount': 0,
  },
  'myRsvp': myRsvp,
  'goingAvatars': [user(2, 'Anna Andersen')],
  'commentCount': 0,
  'postCount': 0,
  'series': series,
  'groupless': groupless,
  'listed': false,
  'viewerRemoved': false,
  'can': {...allCan, ...can},
};

Map<String, dynamic> groupJson(int id, String name, {String role = 'admin'}) =>
    {
      'id': id,
      'slug': 'g$id',
      'name': name,
      'privacyLevel': 'public_group',
      'memberCount': 12,
      'allowPublicPosts': true,
      'point': null,
      'viewerMembership': {'status': 'active', 'role': role},
      'can': {'join': false},
    };

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(body == null ? '' : jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response errorResponse(int status, String code, [String message = '']) =>
    jsonResponse({
      'error': {'code': code, 'message': message.isEmpty ? code : message},
    }, status);

typedef Handler = http.Response Function(http.Request req);

/// A fake Theta: `'GET /events/9'` → handler. Unknown calls answer an empty
/// page, and every request is logged.
class FakeTheta {
  FakeTheta(this.routes);

  final Map<String, Handler> routes;
  final log = <http.Request>[];

  late final client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    final h = routes['${req.method} $path'];
    if (h != null) return h(req);
    return jsonResponse(envelope([], page: pageOf()));
  });

  List<http.Request> calls(String method, String path) => [
    for (final r in log)
      if (r.method == method && r.url.path.replaceFirst('/api/v1', '') == path)
        r,
  ];

  ApiClient api() => ApiClient(httpClient: client)..token = 'tok';
}

/// A signed-in (or not) app with only the events routes, at [location].
Widget eventsApp(
  FakeTheta fake,
  String location, {
  bool signedIn = true,
  Skin? skin,
}) {
  final auth = AuthController(api: fake.api());
  if (signedIn) {
    auth.me = Me.fromJson(meJson);
    auth.status = AuthStatus.loggedIn;
  } else {
    auth.api.token = null;
    auth.status = AuthStatus.loggedOut;
  }
  final router = GoRouter(
    initialLocation: location,
    routes: [
      ...eventsRoutes,
      GoRoute(
        path: '/login',
        builder: (c, s) => const Scaffold(body: Text('LOGIN')),
      ),
      GoRoute(
        path: '/grupper/:slug',
        builder: (c, s) => const Scaffold(body: Text('GROUP')),
      ),
      GoRoute(
        path: '/profil/:id',
        builder: (c, s) => const Scaffold(body: Text('PROFILE')),
      ),
    ],
  );
  return AppScope(
    auth: auth,
    child: MaterialApp.router(
      routerConfig: router,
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
    ),
  );
}
