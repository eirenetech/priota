// Test helpers shared by the settings area's tests (settings, profile,
// search, notifications, reports, info).

import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_theme.dart';

http.Response jsonResponse(Object? body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Map<String, dynamic> envelope(Object? data, {Map<String, dynamic>? page}) => {
  'data': data,
  'page': ?page,
  'meta': {'requestId': 'test'},
};

Map<String, dynamic> pageInfo({String? next, bool hasMore = false}) => {
  'nextCursor': next,
  'prevCursor': null,
  'hasMore': hasMore,
  'limit': 30,
};

http.Response ok(Object? data, {Map<String, dynamic>? page}) =>
    jsonResponse(envelope(data, page: page));

http.Response apiError(String code, String message, [int status = 422]) =>
    jsonResponse({
      'error': {'code': code, 'message': message},
    }, status);

const avatarJson = {'small': '', 'medium': '', 'large': ''};

Map<String, dynamic> userJson(int id, String name) => {
  'id': id,
  'name': name,
  'avatar': avatarJson,
  'isBot': false,
};

Map<String, dynamic> meJson({Map<String, dynamic> extra = const {}}) => {
  ...userJson(1, 'Test Testesen'),
  'firstName': 'Test',
  'lastName': 'Testesen',
  'email': 'test@example.org',
  'hasPassword': true,
  'badges': {
    'unreadNotificationCount': 3,
    'unreadConversationCount': 1,
    'unreadMessageCount': 2,
    'hasUnseenDmActivity': false,
  },
  'can': {'createGroup': true, 'administerSite': false, 'invite': true},
  'locale': 'da',
  'theme': 'system',
  'textSize': 'normal',
  'boldText': false,
  'highContrast': false,
  ...extra,
};

/// A fake Theta. [handler] answers a request (path without `/api/v1`) or
/// returns null for the default: `/me` gives [meJson], everything else 404.
/// Every request is added to [log].
class FakeTheta {
  FakeTheta(this.handler, {Map<String, dynamic>? me}) : me = me ?? meJson();

  final FutureOr<http.Response?> Function(http.Request req, String path)
  handler;
  final Map<String, dynamic> me;
  final log = <http.Request>[];

  late final client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    final res = await handler(req, path);
    if (res != null) return res;
    if (path == '/me' && req.method == 'GET') return ok(me);
    return apiError('notFound', 'Ikke fundet', 404);
  });

  ApiClient api() => ApiClient(httpClient: client)..token = 'tok';

  AuthController auth({bool signedIn = true}) {
    final a = AuthController(api: api());
    if (signedIn) {
      a.me = Me.fromJson(me);
      a.status = AuthStatus.loggedIn;
    } else {
      a.api.token = null;
      a.status = AuthStatus.loggedOut;
    }
    return a;
  }

  /// The last request to [path] (and [method], when given).
  http.Request last(String path, [String? method]) => log.lastWhere(
    (r) =>
        r.url.path.replaceFirst('/api/v1', '') == path &&
        (method == null || r.method == method),
  );

  /// Requests to [path] with [method].
  Iterable<http.Request> calls(String path, [String? method]) => log.where(
    (r) =>
        r.url.path.replaceFirst('/api/v1', '') == path &&
        (method == null || r.method == method),
  );

  static Map<String, dynamic> body(http.Request r) =>
      jsonDecode(r.body) as Map<String, dynamic>;
}

void setUpHarness() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });
}

/// Pumps [routes] in a router starting at [location], with the app's scopes.
/// Unknown pushes land on a page that shows their path (`pushed:/path`).
Future<AuthController> pumpRoutes(
  WidgetTester tester,
  FakeTheta theta, {
  required List<RouteBase> routes,
  required String location,
  bool signedIn = true,
  AppLocale locale = AppLocale.da,
  Size size = const Size(1000, 900),
  Skin? skin,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = theta.auth(signedIn: signedIn);
  final localeController = LocaleController(auth)..locale = locale;
  final router = GoRouter(
    initialLocation: location,
    routes: routes,
    errorBuilder: (c, s) => Scaffold(body: Text('pushed:${s.uri}')),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: LocaleScope(
        controller: localeController,
        child: ListenableBuilder(
          listenable: localeController,
          builder: (context, _) => MaterialApp.router(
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
            locale: localeController.locale.locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: localizationsDelegates,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

/// Pumps one [child] screen (no router: pushes fail).
Future<AuthController> pumpScreen(
  WidgetTester tester,
  FakeTheta theta,
  Widget child, {
  bool signedIn = true,
  AppLocale locale = AppLocale.da,
  Size size = const Size(1000, 900),
  Skin? skin,
}) => pumpRoutes(
  tester,
  theta,
  routes: [GoRoute(path: '/test', builder: (c, s) => child)],
  location: '/test',
  signedIn: signedIn,
  locale: locale,
  size: size,
  skin: skin,
);
