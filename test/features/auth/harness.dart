// A fake Theta and a small app around one of the account area's pages,
// shared by the auth, onboarding and invitations tests.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/features/auth/routes.dart';
import 'package:priota/features/invitations/routes.dart';
import 'package:priota/features/onboarding/routes.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const avatar = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> meJson({
  Map<String, dynamic>? verification,
  bool canInvite = true,
}) => {
  'id': 1,
  'name': 'Test Testesen',
  'avatar': avatar,
  'isBot': false,
  'firstName': 'Test',
  'lastName': 'Testesen',
  'email': 'test@example.org',
  'hasPassword': true,
  'badges': {
    'unreadNotificationCount': 0,
    'unreadConversationCount': 0,
    'unreadMessageCount': 0,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true, 'administerSite': false, 'invite': canInvite},
  'locale': 'da',
  'verification':
      verification ??
      {
        'isVerified': true,
        'method': 'mitid',
        'requiredFrom': null,
        'enforced': false,
      },
};

Map<String, dynamic> sessionJson({String token = 'tok-new', Object? me}) => {
  'sessionId': 9,
  'token': token,
  'expiresAt': '2027-01-01T00:00:00.000Z',
  'user': me ?? meJson(),
};

Map<String, dynamic> envelope(Object? data) => {
  'data': data,
  'meta': {'requestId': 'test'},
};

Map<String, dynamic> problem(String code, [String message = 'Nej']) => {
  'error': {'code': code, 'message': message, 'fields': null},
};

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(body == null ? '' : jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// What a fake endpoint answers: a body and a status.
typedef Reply = (Object? body, int status);

/// A fake Theta: `"METHOD /path"` → handler. `GET /me` answers the signed-in
/// user unless a route says otherwise; anything else unknown is a 404.
class FakeTheta {
  FakeTheta(this.routes);

  final Map<String, Reply Function(http.Request req)> routes;
  final List<http.Request> log = [];

  late final client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    final handler = routes['${req.method} $path'];
    if (handler != null) {
      final (body, status) = handler(req);
      return jsonResponse(body, status);
    }
    if (req.method == 'GET' && path == '/me') {
      return jsonResponse(envelope(meJson()));
    }
    return jsonResponse(problem('notFound'), 404);
  });

  /// The JSON body of the last request to [method] [path].
  Map<String, dynamic> bodyOf(String method, String path) {
    final req = log.lastWhere(
      (r) =>
          r.method == method && r.url.path.replaceFirst('/api/v1', '') == path,
    );
    return jsonDecode(req.body) as Map<String, dynamic>;
  }

  bool called(String method, String path) => log.any(
    (r) => r.method == method && r.url.path.replaceFirst('/api/v1', '') == path,
  );
}

/// A data reply.
Reply ok(Object? data, [int status = 200]) => (envelope(data), status);

/// An error reply (`{error: {code, message}}`).
Reply refuse(String code, int status, [String message = 'Nej']) =>
    (problem(code, message), status);

void setUpAccountTests() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'priota_locale': 'da'});
    FlutterSecureStorage.setMockInitialValues({});
  });
}

/// An AuthController on [theta]; signed in as `meJson()` when [signedIn].
Future<AuthController> makeAuth(
  FakeTheta theta, {
  bool signedIn = false,
}) async {
  if (signedIn) {
    FlutterSecureStorage.setMockInitialValues({'theta_session_token': 'tok'});
  }
  final auth = AuthController(api: ApiClient(httpClient: theta.client));
  await auth.bootstrap();
  return auth;
}

/// Pumps the app at [location] with the account area's routes; any other
/// page is a stand-in that says its address ("STUB /feed").
Future<GoRouter> pumpAt(
  WidgetTester tester,
  AuthController auth,
  String location, {
  Size size = const Size(1000, 1400),
  Skin? skin,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final locale = LocaleController(auth);
  await locale.load();
  final router = GoRouter(
    initialLocation: location,
    routes: [...authRoutes, ...onboardingRoutes, ...invitationsRoutes],
    errorBuilder: (context, state) => Scaffold(body: Text('STUB ${state.uri}')),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: LocaleScope(
        controller: locale,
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
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Where the router is now.
String locationOf(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

/// A field of a request's JSON body.
String fieldOf(http.Request req, String key) =>
    '${(jsonDecode(req.body) as Map)[key]}';

/// `PublicInvite`, as `GET /invites/token/{token}` answers it.
Map<String, dynamic> inviteJson({bool existing = false, bool member = false}) =>
    {
      'groupName': 'Naboerne',
      'groupSlug': 'naboer',
      'groupDescriptionHtml': '<p>Vi bor her.</p>',
      'groupCoverImageUrl': null,
      'inviter': {'name': 'Bo', 'avatar': avatar},
      'email': 'ane@example.org',
      'isExistingUser': existing,
      'createdAt': '2026-12-01T10:00:00.000Z',
      'declinedAt': null,
      'alreadyMember': member,
      'alsoJoins': [],
    };
