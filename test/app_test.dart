import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/features/settings/appearance_screen.dart';
import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/l10n/theta/c_site_header.dart';
import 'package:priota/main.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/messages/harness.dart' as messages;
import 'fixtures.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// A fake Theta for the signed-in navigation flows.
MockClient fakeTheta(List<http.Request> log, {String? notificationHref}) =>
    MockClient((req) async {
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
      if (notificationHref != null) {
        const group = {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'};
        switch (path) {
          case '/notifications':
            return jsonResponse(
              envelope([
                {
                  'id': 1,
                  'text': 'Der er nyt i Naboerne',
                  'createdAt': '2026-12-01T10:00:00.000Z',
                  'href': notificationHref,
                  'group': group,
                  'can': {'markRead': true},
                },
              ]),
            );
          case '/notifications/read':
            return jsonResponse(envelope({'okCount': 1}));
          case '/groups/naboer':
            return jsonResponse(
              envelope({
                ...group,
                'viewerMembership': {'status': 'active', 'role': 'member'},
              }),
            );
          case '/groups/naboer/chat':
            return jsonResponse(envelope({'conversationId': 5}));
          case '/conversations/5':
            return jsonResponse(
              envelope(
                messages.conversationJson(5, isGroup: true, group: group),
              ),
            );
          case '/conversations/5/messages':
            return jsonResponse(
              envelope([messages.messageJson(10, text: 'Velkommen i chatten')]),
            );
          case '/conversations/5/read':
            return jsonResponse(envelope({'unreadCount': 0}));
          case '/posts/42':
            return jsonResponse(envelope(postJson(42)));
        }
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

  Future<void> pumpApp(
    WidgetTester tester,
    AuthController auth, {
    SkinController? skins,
  }) async {
    final locale = LocaleController(auth);
    await locale.load();
    await tester.pumpWidget(
      PriotaApp(auth: auth, locale: locale, skins: skins),
    );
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

  for (final (width, skin, href, content) in [
    (1200.0, Skins.classic, '/beskeder/5?besked=10', 'Velkommen i chatten'),
    (400.0, Skins.classic, '/gruppe-kanal/naboer', 'Velkommen i chatten'),
    (1200.0, Skins.futuristic, '/beskeder/5?besked=10', 'Velkommen i chatten'),
    (
      400.0,
      Skins.classic,
      '/grupper/naboer/opslag/42',
      'Fællesspisning fredag',
    ),
  ]) {
    testWidgets(
      'notification Back works at ${width.toInt()} px in ${skin.id} for $href',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues({
          'theta_session_token': 'tok',
        });
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final log = <http.Request>[];
        final auth = AuthController(
          api: ApiClient(httpClient: fakeTheta(log, notificationHref: href)),
        );
        final skins = SkinController();
        await skins.select(skin);
        await pumpApp(tester, auth, skins: skins);
        await auth.bootstrap();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Notifikationer'));
        await tester.pumpAndSettle();
        final notification = find.text('Der er nyt i Naboerne');
        await tester.tap(notification);
        await tester.pumpAndSettle();

        expect(find.text(content), findsOneWidget);
        expect(
          log.any((req) => req.url.path.endsWith('/notifications/read')),
          isTrue,
        );
        final hasClassicRail = width >= 720 && skin.isClassic;
        if (hasClassicRail) expect(find.byType(NavigationRail), findsOneWidget);
        final back = find.byType(BackButton);
        expect(back, findsOneWidget);

        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(notification, findsOneWidget);

        if (hasClassicRail) {
          await tester.tap(notification);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationRail),
              matching: find.byIcon(Icons.home_outlined),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Fællesspisning fredag'), findsOneWidget);
          expect(find.text(content), findsNothing);
        }

        await tester.pumpWidget(const SizedBox());
        skins.dispose();
      },
    );
  }

  for (final (width, skin) in [
    (1200.0, Skins.classic),
    (1200.0, Skins.futuristic),
    (400.0, Skins.classic),
  ]) {
    testWidgets('the Notifications menu refreshes at $width px in ${skin.id}', (
      tester,
    ) async {
      FlutterSecureStorage.setMockInitialValues({'theta_session_token': 'tok'});
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final requests = <http.Request>[];
      final theta = fakeTheta([], notificationHref: '/opslag/42');
      final client = MockClient((request) async {
        if (!request.url.path.endsWith('/notifications')) {
          final forwarded = http.Request(request.method, request.url)
            ..headers.addAll(request.headers)
            ..bodyBytes = request.bodyBytes;
          return http.Response.fromStream(await theta.send(forwarded));
        }
        requests.add(request);
        if (requests.length == 2) {
          return jsonResponse({
            'error': {'code': 'unavailable', 'message': 'Midlertidig fejl'},
          }, 503);
        }
        return jsonResponse(
          envelope([
            {
              'id': 1,
              'text': 'Notifikation fra indlæsning ${requests.length}',
              'href': '/opslag/42',
            },
          ]),
        );
      });
      final auth = AuthController(api: ApiClient(httpClient: client));
      final skins = SkinController();
      await skins.select(skin);
      await pumpApp(tester, auth, skins: skins);
      await auth.bootstrap();
      await tester.pumpAndSettle();

      Finder menu(String label) => find.descendant(
        of: skin.isClassic
            ? (width > 720
                  ? find.byType(NavigationRail)
                  : find.byType(NavigationBar))
            : find.byType(InkWell),
        matching: find.text(label),
      );

      final notifications = menu('Notifikationer');
      await tester.tap(notifications);
      await tester.pumpAndSettle();
      expect(requests, hasLength(1));
      expect(find.text('Notifikation fra indlæsning 1'), findsOneWidget);

      await tester.tap(
        skin.isClassic
            ? notifications
            : find.byTooltip(CSiteHeaderMessages.da.notificationsUnread(3)),
      );
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(find.text('Midlertidig fejl'), findsOneWidget);
      await tester.tap(find.text('Prøv igen'));
      await tester.pumpAndSettle();
      expect(requests, hasLength(3));
      expect(find.text('Notifikation fra indlæsning 1'), findsNothing);
      expect(find.text('Notifikation fra indlæsning 3'), findsOneWidget);

      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      await tester.tap(menu('Feed'));
      await tester.pumpAndSettle();
      await tester.tap(notifications);
      await tester.pumpAndSettle();
      expect(requests, hasLength(5));
      expect(requests.last.url.queryParameters['unreadOnly'], 'true');
      expect(requests.last.url.queryParameters['cursor'], isNull);

      if (width > 720) {
        await tester.tap(find.text('Notifikation fra indlæsning 5'));
        await tester.pumpAndSettle();
        await tester.tap(notifications);
        await tester.pumpAndSettle();
        expect(requests, hasLength(6));
        expect(find.text('Notifikation fra indlæsning 6'), findsOneWidget);
      }

      await tester.pumpWidget(const SizedBox());
      skins.dispose();
    });
  }

  // A page opened over the tabs is the first in the detail shell's own
  // navigator; it still gets a back arrow, also after a skin change.
  for (final (width, from, to, systemBack) in [
    (400.0, Skins.classic, Skins.futuristic, false),
    (400.0, Skins.futuristic, Skins.classic, false),
    (1200.0, Skins.classic, Skins.futuristic, false),
    (400.0, Skins.futuristic, Skins.classic, true),
  ]) {
    testWidgets(
      'Udseende has Back at ${width.toInt()} px, ${from.id} → ${to.id}'
      '${systemBack ? ' (system back)' : ''}',
      (tester) async {
        FlutterSecureStorage.setMockInitialValues({
          'theta_session_token': 'tok',
        });
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final auth = AuthController(api: ApiClient(httpClient: fakeTheta([])));
        final skins = SkinController();
        await skins.select(from);
        await pumpApp(tester, auth, skins: skins);
        await auth.bootstrap();
        await tester.pumpAndSettle();
        GoRouter router() =>
            GoRouter.of(tester.element(find.byType(Scaffold).first));
        expect(router().state.uri, Uri.parse('/feed'));

        // As the account menu's "Udseende" does.
        router().push('/indstillinger/udseende');
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceScreen), findsOneWidget);
        expect(find.byType(BackButton), findsOneWidget);

        await skins.select(to);
        await tester.pumpAndSettle();
        expect(find.byType(BackButton), findsOneWidget);

        if (systemBack) {
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byType(BackButton));
        }
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceScreen), findsNothing);
        expect(router().state.uri, Uri.parse('/feed'));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        skins.dispose();
      },
    );
  }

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
