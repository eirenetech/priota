import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// A fake Theta: login, me, feed, and an empty list for everything else.
MockClient fakeTheta(List<http.Request> log) => MockClient((req) async {
  log.add(req);
  final path = req.url.path.replaceFirst('/api/v1', '');
  if (req.method == 'POST' && path == '/sessions') {
    final body = jsonDecode(req.body) as Map;
    if (body['password'] != 'rigtig') {
      return jsonResponse({
        'error': {'code': 'invalidCredentials', 'message': 'Forkert'},
      }, 401);
    }
    return jsonResponse(
      envelope({
        'sessionId': 1,
        'token': 'tok-123',
        'expiresAt': '2027-01-01T00:00:00.000Z',
        'user': meJson,
      }),
      201,
    );
  }
  if (path == '/me') return jsonResponse(envelope(meJson));
  if (path == '/feed') {
    return jsonResponse(
      envelope(
        [
          {'sortedAt': '2026-12-01T10:00:00.000Z', 'post': postJson(42)},
        ],
        page: {
          'nextCursor': null,
          'prevCursor': null,
          'hasMore': false,
          'limit': 20,
        },
      ),
    );
  }
  return jsonResponse(
    envelope(
      [],
      page: {
        'nextCursor': null,
        'prevCursor': null,
        'hasMore': false,
        'limit': 20,
      },
    ),
  );
});

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(WidgetTester tester, AuthController auth) async {
    final locale = LocaleController(auth);
    await locale.load();
    await tester.pumpWidget(PriotaApp(auth: auth, locale: locale));
  }

  testWidgets(
    'wrong password shows an error; right password lands on the feed',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final log = <http.Request>[];
      final auth = AuthController(api: ApiClient(httpClient: fakeTheta(log)));
      await pumpApp(tester, auth);
      await auth.bootstrap();
      await tester.pumpAndSettle();

      expect(find.text('Log ind'), findsWidgets);

      await tester.enterText(
        find.widgetWithText(TextField, 'E-mail'),
        'test@example.org',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Adgangskode'),
        'forkert',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Log ind'));
      await tester.pumpAndSettle();
      expect(find.text(AuthMessages.da.invalidCredentials), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Adgangskode'),
        'rigtig',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Log ind'));
      await tester.pumpAndSettle();

      expect(auth.status, AuthStatus.loggedIn);
      expect(find.text('Fællesspisning fredag'), findsOneWidget);
      expect(find.text('Anna Andersen'), findsOneWidget);
      // Badges from /me on the Beskeder and Notifikationer tabs.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      final feedReq = log.lastWhere((r) => r.url.path.endsWith('/feed'));
      expect(feedReq.headers['Authorization'], 'Bearer tok-123');

      // The token survives a restart.
      final again = AuthController(api: ApiClient(httpClient: fakeTheta(log)));
      await again.bootstrap();
      expect(again.status, AuthStatus.loggedIn);
      expect(again.api.token, 'tok-123');

      // Stop the badge timer before the test ends.
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('wide window: side rail instead of bottom bar, tabs keep state', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'theta_session_token': 'tok'});
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final auth = AuthController(api: ApiClient(httpClient: fakeTheta([])));
    await pumpApp(tester, auth);
    await auth.bootstrap();
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Fællesspisning fredag'), findsOneWidget);

    // Narrow the window: the tabs move to the bottom, the feed stays loaded.
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Fællesspisning fredag'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a token that cannot be saved still signs in, with a warning', (
    tester,
  ) async {
    final auth = AuthController(
      api: ApiClient(httpClient: fakeTheta([])),
      storage: const _NoKeyring(),
    );
    await pumpApp(tester, auth);
    await auth.bootstrap();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail'),
      'test@example.org',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Adgangskode'),
      'rigtig',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log ind'));
    await tester.pumpAndSettle();

    expect(auth.status, AuthStatus.loggedIn);
    expect(find.textContaining('kunne ikke gemmes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}

/// Like a Linux desktop without a running keyring.
class _NoKeyring extends FlutterSecureStorage {
  const _NoKeyring();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw Exception('no keyring');

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw Exception('no keyring');
}
